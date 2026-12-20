"""Per-language source metrics across every subfolder.

Scans git-tracked source files (skipping anything matched by a .gitignore)
whose extension maps to a programming language, and aggregates per language.
Program density is operator and operand occurrences per nonblank line.
Tokenization is language-aware but does not parse syntax trees, so constructs
may be classified imperfectly. SLOC is a project-specific count of nonblank
lines after ignoring standalone ``begin``, ``end``, ``let``, ``in``, and
``try`` tokens, plus ``{}[](),;.`` punctuation. The SLOC ratio is SLOC per
total line. Special-character density is non-whitespace, non-alphanumeric
characters per non-whitespace character. Indent depth is a line's indentation
in units of the file's smallest indent.

Operand reuse is operand occurrences per distinct operand in a file. Paren
nesting depth is the mean nesting level of ``([{`` brackets outside strings
and comments. Keyword density is reserved-word operators per operator.
Non-alphanumeric line density is the mean per-line ratio of non-alphanumeric to
alphanumeric characters over SLOC lines (comment lines skipped), so lines made
only of braces, brackets, parens, commas, ``begin``/``end`` and the like are
excluded. Structural line share is the share of nonblank lines made only of
those tokens.

Ratios are pooled over all of a language's files. Distinct operators and max
indent depth are per-file values averaged with token-count weights.
Text-adventure SLOC is measured separately from the exact
``text-adventure/adventure.<extension>`` file, or is null if it is absent.
If a language has multiple recognized extensions, the first available one in
LANGUAGES_BY_SUFFIX order is used.
"""

import argparse
import json
import re
import subprocess
from pathlib import Path


LANGUAGES_BY_SUFFIX = {
    ".art": "Arturo",
    ".c": "C",
    ".chicken.scm": "Chicken Scheme",
    ".clj": "Clojure",
    ".cljs": "ClojureScript",
    ".cpp": "C++",
    ".cs": "C#",
    ".coffee": "CoffeeScript",
    ".dart": "Dart",
    ".elm": "Elm",
    ".erl": "Erlang",
    ".ex": "Elixir",
    ".fs": "F#",
    ".fnl": "Fennel",
    ".gambit.scm": "Gambit Scheme",
    ".gleam": "Gleam",
    ".go": "Go",
    ".groovy": "Groovy",
    ".hs": "Haskell",
    ".hx": "Haxe",
    ".io": "Io",
    ".inform7": "Inform 7",
    ".janet": "Janet",
    ".java": "Java",
    ".jl": "Julia",
    ".js": "JavaScript",
    ".kt": "Kotlin",
    ".lean": "Lean",
    ".lisp": "Common Lisp",
    ".lua": "Lua",
    ".ml": "OCaml",
    ".mli": "OCaml",
    ".mojo": "Mojo",
    ".moon": "MoonScript",
    ".nim": "Nim",
    ".pl": "Perl",
    ".prolog": "Prolog",
    ".purs": "PureScript",
    ".py": "Python",
    ".rb": "Ruby",
    ".res": "ReScript",
    ".rkt": "Racket",
    ".roc": "Roc",
    ".rs": "Rust",
    ".scala": "Scala",
    ".scm": "Scheme",
    ".sml": "Standard ML",
    ".st": "Smalltalk",
    ".tl": "Teal",
    ".ts": "TypeScript",
    ".u": "Unison",
    ".yue": "YueScript",
    ".zig": "Zig",
}

LINE_COMMENTS = {
    ".art": (";",),
    ".c": ("//",),
    ".chicken.scm": (";",),
    ".clj": (";",),
    ".cljs": (";",),
    ".coffee": ("#",),
    ".cpp": ("//",),
    ".cs": ("//",),
    ".dart": ("//",),
    ".elm": ("--",),
    ".erl": ("%",),
    ".ex": ("#",),
    ".fs": ("//",),
    ".fnl": (";",),
    ".gambit.scm": (";",),
    ".gleam": ("//",),
    ".go": ("//",),
    ".groovy": ("//",),
    ".hs": ("--",),
    ".hx": ("//",),
    ".io": ("//",),
    ".inform7": (),
    ".janet": ("#",),
    ".java": ("//",),
    ".jl": ("#",),
    ".js": ("//",),
    ".kt": ("//",),
    ".lean": ("--",),
    ".lisp": (";",),
    ".lua": ("--",),
    ".ml": (),
    ".mli": (),
    ".mojo": ("#",),
    ".moon": ("--",),
    ".nim": ("#",),
    ".pl": ("#",),
    ".prolog": ("%",),
    ".purs": ("--",),
    ".py": ("#",),
    ".rb": ("#",),
    ".res": ("//",),
    ".rkt": (";",),
    ".roc": ("#",),
    ".rs": ("//",),
    ".scala": ("//",),
    ".scm": (";",),
    ".sml": (),
    ".st": (),
    ".tl": ("--",),
    ".ts": ("//",),
    ".u": ("--",),
    ".yue": ("--",),
    ".zig": ("//",),
}

BLOCK_COMMENTS = {
    ".c": (("/*", "*/", False),),
    ".cpp": (("/*", "*/", False),),
    ".cs": (("/*", "*/", False),),
    ".coffee": (("###", "###", False),),
    ".dart": (("/*", "*/", False),),
    ".elm": (("{-", "-}", True),),
    ".go": (("/*", "*/", False),),
    ".groovy": (("/*", "*/", False),),
    ".hs": (("{-", "-}", True),),
    ".hx": (("/*", "*/", False),),
    ".inform7": (("[", "]", True),),
    ".io": (("/*", "*/", False),),
    ".java": (("/*", "*/", False),),
    ".js": (("/*", "*/", False),),
    ".kt": (("/*", "*/", True),),
    ".lean": (("/-", "-/", True),),
    ".lua": (("--[[", "]]", False),),
    ".ml": (("(*", "*)", True),),
    ".mli": (("(*", "*)", True),),
    ".mojo": (("/*", "*/", False),),
    ".moon": (("--[[", "]]", False),),
    ".nim": (("#[", "]#", True),),
    ".prolog": (("/*", "*/", False),),
    ".purs": (("{-", "-}", True),),
    ".res": (("/*", "*/", False),),
    ".rs": (("/*", "*/", True),),
    ".scala": (("/*", "*/", True),),
    ".sml": (("(*", "*)", True),),
    ".st": (),
    ".ts": (("/*", "*/", False),),
    ".u": (("{-", "-}", True),),
    ".yue": (("--[[", "]]", False),),
    ".zig": (("/*", "*/", False),),
}

COMMENT_QUOTES = {".st": ('"',)}

OPERATOR_KEYWORDS = frozenset(
    """
    and as assert async await begin break case catch class const continue data
    def defer do elif else end enum except export extends finally for from func
    function if implements import in instance interface is lambda let loop match
    module mut new not of or override package private protected pub raise repeat
    return select sizeof static struct switch then throw trait try type typeof
    union until use var virtual while with yield where by isnt unless when
    """.split()
)

MULTI_CHAR_OPERATORS = tuple(
    sorted(
        {
            ">>>=", "===", "!==", "**=", "...", "<<=", ">>=", ">>>", "&&=",
            "||=", "??=", "=>", "->", "::", ":=", "==", "!=", "<=", ">=",
            "&&", "||", "++", "--", "+=", "-=", "*=", "/=", "%=", "&=",
            "|=", "^=", "<<", ">>", "**", "//", "?.", "??", "..", "|>",
            "<|", "<-", "->>", "=>", "==>", "!!", "~=", "<>", "::=",
        },
        key=len,
        reverse=True,
    )
)

NUMBER_PATTERN = re.compile(
    r"(?:0[xX][\da-fA-F_]+|0[bB][01_]+|0[oO][0-7_]+|"
    r"(?:\d[\d_]*\.?[\d_]*|\.\d[\d_]*)(?:[eE][+-]?[\d_]+)?)"
)
IDENTIFIER_PATTERN = re.compile(r"(?:[^\W\d]|[_$])[\w$]*", re.UNICODE)
SLOC_IGNORED_PUNCTUATION = frozenset("{}[](),;.")
SLOC_IGNORED_WORDS = re.compile(r"\b(?:begin|end|let|in|try)\b", re.IGNORECASE)


# Apostrophes are not always string delimiters: they start character literals
# (and lifetimes/type variables), quote forms, or appear inside identifiers.
CHAR_LITERAL_PATTERN = re.compile(r"'(?:\\[^'\n]*|[^'\\\n])'")
CHAR_LITERAL_SUFFIXES = frozenset(
    {".rs", ".ml", ".mli", ".elm", ".fs", ".hs", ".purs", ".jl"}
)
QUOTE_MARK_SUFFIXES = frozenset(
    {".art", ".lisp", ".janet", ".u", ".fnl", ".sml", ".clj", ".cljs",
     ".chicken.scm"}
)
PRIME_IDENTIFIER_SUFFIXES = frozenset(
    {".ml", ".mli", ".fs", ".elm", ".hs", ".purs", ".sml"}
)
PRIME_IDENTIFIER_PATTERN = re.compile(r"(?:[^\W\d]|[_$])[\w$']*", re.UNICODE)
# Arturo names may end in "?" (for example ``empty?``).
ARTURO_IDENTIFIER_PATTERN = re.compile(r"(?:[^\W\d]|_)\w*\??", re.UNICODE)


def source_suffix(file_name):
    for suffix in sorted(LANGUAGES_BY_SUFFIX, key=len, reverse=True):
        if file_name.endswith(suffix):
            return suffix
    raise ValueError(f"Unknown language extension: {file_name}")


def consume_block_comment(contents, start, opening, closing, nested):
    depth = 1
    position = start + len(opening)
    while position < len(contents):
        if nested and contents.startswith(opening, position):
            depth += 1
            position += len(opening)
        elif contents.startswith(closing, position):
            depth -= 1
            position += len(closing)
            if depth == 0:
                return position
        else:
            position += 1
    return len(contents)


def consume_quoted(contents, start, quote):
    delimiter = quote * 3 if contents.startswith(quote * 3, start) else quote
    position = start + len(delimiter)
    while position < len(contents):
        if contents[position] == "\\":
            position += 2
        elif contents.startswith(delimiter, position):
            return min(len(contents), position + len(delimiter))
        else:
            position += 1
    return len(contents)


def halstead_counts(contents, file_name):
    """Estimate operator/operand counts with lightweight, language-aware lexing.

    This intentionally does not parse syntax trees; unsupported language
    constructs can therefore be misclassified.
    """
    suffix = source_suffix(file_name)
    line_comments = LINE_COMMENTS[suffix]
    block_comments = BLOCK_COMMENTS.get(suffix, ())
    comment_quotes = COMMENT_QUOTES.get(suffix, ())
    identifier_pattern = (
        ARTURO_IDENTIFIER_PATTERN
        if suffix == ".art"
        else PRIME_IDENTIFIER_PATTERN
        if suffix in PRIME_IDENTIFIER_SUFFIXES
        else IDENTIFIER_PATTERN
    )
    operators = []
    operands = []
    position = 0

    while position < len(contents):
        character = contents[position]
        if character.isspace():
            position += 1
            continue

        if character in comment_quotes:
            position = consume_quoted(contents, position, character)
            continue

        if character == "'" and (
            suffix in CHAR_LITERAL_SUFFIXES or suffix in QUOTE_MARK_SUFFIXES
        ):
            literal = (
                CHAR_LITERAL_PATTERN.match(contents, position)
                if suffix in CHAR_LITERAL_SUFFIXES
                else None
            )
            if literal:
                operands.append(literal.group())
                position = literal.end()
            else:
                operators.append("'")
                position += 1
            continue

        if character in ("'", '"', "`"):
            end = consume_quoted(contents, position, character)
            operands.append(contents[position:end])
            position = end
            continue

        block_comment = next(
            (
                comment
                for comment in block_comments
                if contents.startswith(comment[0], position)
            ),
            None,
        )
        if block_comment:
            position = consume_block_comment(contents, position, *block_comment)
            continue

        line_comment = next(
            (
                marker
                for marker in line_comments
                if contents.startswith(marker, position)
            ),
            None,
        )
        if line_comment:
            newline = contents.find("\n", position + len(line_comment))
            position = len(contents) if newline == -1 else newline + 1
            continue

        number = NUMBER_PATTERN.match(contents, position)
        if number:
            operands.append(number.group())
            position = number.end()
            continue

        identifier = identifier_pattern.match(contents, position)
        if identifier:
            token = identifier.group()
            if token.casefold() in OPERATOR_KEYWORDS:
                operators.append(token.casefold())
            else:
                operands.append(token)
            position = identifier.end()
            continue

        operator = next(
            (
                token
                for token in MULTI_CHAR_OPERATORS
                if contents.startswith(token, position)
            ),
            character,
        )
        operators.append(operator)
        position += len(operator)

    return operators, operands


def has_sloc_content(line):
    line = SLOC_IGNORED_WORDS.sub("", line)
    return any(
        not character.isspace()
        and character not in SLOC_IGNORED_PUNCTUATION
        for character in line
    )


def indent_depths(lines):
    """Nesting depth per line, from indentation in units of the smallest indent."""
    widths = [
        len(line.expandtabs(4)) - len(line.expandtabs(4).lstrip())
        for line in lines
    ]
    positive = [width for width in widths if width > 0]
    unit = min(positive) if positive else 1
    return [width // unit for width in widths]


ROOT = Path(__file__).resolve().parent
METRICS = (
    "text_adv_sloc",
    "distinct_operators",
    "special_char_density",
    "max_indent_depth",
    "average_sloc_line_length",
    "program_density",
    "sloc_ratio",
    "operand_reuse",
    "paren_nesting_depth",
    "keyword_density",
    "non_alnum_line_density",
    "structural_line_share",
)
TABLE_HEADINGS = (
    "Text adv SLOC",
    "Distinct ops",
    "Special dens",
    "Max indent",
    "Avg SLOC len",
    "Density",
    "SLOC ratio",
    "Operand reuse",
    "Paren depth",
    "Keyword dens",
    "Non-alnum ln",
    "Struct share",
)
OPEN_BRACKETS = frozenset("([{")
CLOSE_BRACKETS = frozenset(")]}")


def bracket_depths(operators):
    """Nesting depth of each opening bracket (outermost is 1)."""
    depth = 0
    depths = []
    for operator in operators:
        if operator in OPEN_BRACKETS:
            depth += 1
            depths.append(depth)
        elif operator in CLOSE_BRACKETS:
            depth = max(0, depth - 1)
    return depths


def non_alnum_line_ratios(lines, comment_markers):
    """Per-line non-alphanumeric to alphanumeric ratios for code lines."""
    ratios = []
    for line in lines:
        if line.lstrip().startswith(comment_markers):
            continue
        compact = "".join(line.split())
        alnum = sum(character.isalnum() for character in compact)
        if alnum:
            ratios.append((len(compact) - alnum) / alnum)
    return ratios


def source_files(root=ROOT):
    """Git-tracked files with a known language suffix, minus gitignored paths."""
    tracked = subprocess.run(
        ["git", "ls-files", "-z", "--", "."],
        cwd=root,
        check=True,
        stdout=subprocess.PIPE,
        text=True,
    ).stdout.split("\0")
    candidates = [
        name
        for name in tracked
        if name and name.endswith(tuple(LANGUAGES_BY_SUFFIX))
    ]
    # --no-index also matches tracked files that sit under ignored paths.
    ignored = subprocess.run(
        ["git", "check-ignore", "--no-index", "-z", "--stdin"],
        cwd=root,
        input="\0".join(candidates),
        stdout=subprocess.PIPE,
        text=True,
    ).stdout.split("\0")
    ignored = set(ignored)
    paths = (root / name for name in candidates if name not in ignored)
    return [path for path in paths if path.is_file()]


def measure(path):
    """Raw per-file components; ratios are computed after pooling."""
    contents = path.read_text(encoding="utf-8", errors="replace")
    all_lines = contents.splitlines()
    lines = [line for line in all_lines if line.strip()]
    sloc_lines = [line for line in lines if has_sloc_content(line)]
    operators, operands = halstead_counts(contents, path.name)
    depths = indent_depths(sloc_lines)
    keyword_count = sum(
        operator.casefold() in OPERATOR_KEYWORDS for operator in operators
    )
    bracket_levels = bracket_depths(operators)
    line_ratios = non_alnum_line_ratios(
        sloc_lines, LINE_COMMENTS[source_suffix(path.name)]
    )
    return {
        "path": str(path.relative_to(ROOT)),
        "language": LANGUAGES_BY_SUFFIX[source_suffix(path.name)],
        "tokens": len(operators) + len(operands),
        "operator_set": set(operators),
        "lines": len(lines),
        "total_lines": len(all_lines),
        "sloc": len(sloc_lines),
        "sloc_chars": sum(len(line) for line in sloc_lines),
        "non_whitespace": sum(not c.isspace() for c in contents),
        "special": sum(
            not c.isspace() and not c.isalnum() for c in contents
        ),
        "max_indent_depth": max(depths, default=0),
        "operators": len(operators),
        "operands": len(operands),
        "distinct_operands": len(set(operands)),
        "keywords": keyword_count,
        "brackets": len(bracket_levels),
        "bracket_depth_sum": sum(bracket_levels),
        "ratio_lines": len(line_ratios),
        "ratio_sum": sum(line_ratios),
    }


def aggregate(files):
    totals = {}
    for item in files:
        entry = totals.setdefault(
            item["language"],
            {
                "language": item["language"],
                "files": 0,
                "tokens": 0,
                "lines": 0,
                "total_lines": 0,
                "sloc": 0,
                "sloc_chars": 0,
                "non_whitespace": 0,
                "special": 0,
                "weighted_ops": 0,
                "weighted_indent": 0,
                "operators": 0,
                "operands": 0,
                "weighted_reuse": 0,
                "keywords": 0,
                "brackets": 0,
                "bracket_depth_sum": 0,
                "ratio_lines": 0,
                "ratio_sum": 0.0,
            },
        )
        entry["files"] += 1
        for key in (
            "tokens", "lines", "total_lines", "sloc", "sloc_chars",
            "non_whitespace", "special", "operators", "operands",
            "keywords", "brackets", "bracket_depth_sum", "ratio_lines",
            "ratio_sum",
        ):
            entry[key] += item[key]
        entry["weighted_ops"] += len(item["operator_set"]) * item["tokens"]
        if item["distinct_operands"]:
            entry["weighted_reuse"] += (
                item["operands"] / item["distinct_operands"] * item["tokens"]
            )
        entry["weighted_indent"] += item["max_indent_depth"] * item["tokens"]

    def ratio(numerator, denominator):
        return numerator / denominator if denominator else 0.0

    results = []
    for entry in totals.values():
        results.append(
            {
                "language": entry["language"],
                "files": entry["files"],
                "distinct_operators": ratio(
                    entry["weighted_ops"], entry["tokens"]
                ),
                "special_char_density": ratio(
                    entry["special"], entry["non_whitespace"]
                ),
                "max_indent_depth": ratio(
                    entry["weighted_indent"], entry["tokens"]
                ),
                "average_sloc_line_length": ratio(
                    entry["sloc_chars"], entry["sloc"]
                ),
                "program_density": ratio(entry["tokens"], entry["lines"]),
                "sloc_ratio": ratio(entry["sloc"], entry["total_lines"]),
                "operand_reuse": ratio(
                    entry["weighted_reuse"], entry["tokens"]
                ),
                "paren_nesting_depth": ratio(
                    entry["bracket_depth_sum"], entry["brackets"]
                ),
                "keyword_density": ratio(
                    entry["keywords"], entry["operators"]
                ),
                "non_alnum_line_density": ratio(
                    entry["ratio_sum"], entry["ratio_lines"]
                ),
                "structural_line_share": ratio(
                    entry["lines"] - entry["sloc"], entry["lines"]
                ),
            }
        )
    return sorted(results, key=lambda result: result["language"])


def collect_metrics(root=ROOT, exclude_languages=()):
    print(f"Collecting metrics in folder: {root}")
    results = aggregate([
        measure(path) for path in source_files(root)
        if LANGUAGES_BY_SUFFIX[source_suffix(path.name)] not in exclude_languages
    ])
    adventure_sloc = {}
    for suffix, language in LANGUAGES_BY_SUFFIX.items():
        if language in exclude_languages:
            continue
        path = root / "text-adventure" / f"adventure{suffix}"
        if language not in adventure_sloc and path.is_file():
            contents = path.read_text(encoding="utf-8", errors="replace")
            adventure_sloc[language] = sum(
                has_sloc_content(line) for line in contents.splitlines()
            )
    for result in results:
        result["text_adv_sloc"] = adventure_sloc.get(result["language"])
    return results


def main():
    parser = argparse.ArgumentParser(
        description="Measure source metrics per language."
    )
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    results = collect_metrics()
    if args.json:
        print(json.dumps(results))
        return

    print(f"{'Language':<18}{'Files':>7}" + "".join(
        f"{heading:>14}" for heading in TABLE_HEADINGS
    ))
    print("-" * (25 + 14 * len(TABLE_HEADINGS)))
    for result in results:
        print(f"{result['language']:<18}{result['files']:>7}" + "".join(
            f"{result[metric]:>14.3f}" if result[metric] is not None
            else f"{'':>14}"
            for metric in METRICS
        ))


if __name__ == "__main__":
    main()


