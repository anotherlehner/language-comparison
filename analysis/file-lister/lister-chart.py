import json
import subprocess
import sys
from pathlib import Path

import matplotlib.pyplot as plt

TOP_PROGRAM_COUNT = 15


LANGUAGES_BY_SUFFIX = {
    ".art": "Arturo",
    ".c": "C",
    ".chicken.scm": "Chicken Scheme",
    ".clj": "Clojure",
    ".cljs": "ClojureScript",
    ".cpp": "C++",
    ".cs": "C#",
    ".dart": "Dart",
    ".erl": "Erlang",
    ".ex": "Elixir",
    ".fs": "F#",
    ".gambit.scm": "Gambit Scheme",
    ".gleam": "Gleam",
    ".go": "Go",
    ".groovy": "Groovy",
    ".hs": "Haskell",
    ".io": "Io",
    ".janet": "Janet",
    ".java": "Java",
    ".jl": "Julia",
    ".js": "JavaScript",
    ".kt": "Kotlin",
    ".lean": "Lean",
    ".lisp": "Common Lisp",
    ".lua": "Lua",
    ".ml": "OCaml",
    ".mojo": "Mojo",
    ".nim": "Nim",
    ".prolog": "Prolog",
    ".purs": "PureScript",
    ".py": "Python",
    ".rb": "Ruby",
    ".res": "ReScript",
    ".rkt": "Racket",
    ".rs": "Rust",
    ".scala": "Scala",
    ".scm": "Scheme",
    ".sml": "Standard ML",
    ".st": "Smalltalk",
    ".ts": "TypeScript",
    ".u": "Unison",
    ".zig": "Zig",
}


def language_for(file_name):
    suffixes = sorted(LANGUAGES_BY_SUFFIX, key=len, reverse=True)
    for suffix in suffixes:
        if file_name.endswith(suffix):
            return LANGUAGES_BY_SUFFIX[suffix]
    raise ValueError(f"Unknown language extension: {file_name}")


def load_metrics(folder):
    info_script = folder / "lister-info.py"
    result = subprocess.run(
        [sys.executable, str(info_script), "--json"],
        check=True,
        capture_output=True,
        text=True,
    )
    return json.loads(result.stdout)


def main():
    folder = Path(__file__).resolve().parent
    programs = sorted(
        load_metrics(folder),
        key=lambda program: (
            program["non_whitespace_chars"],
            program["file_name"],
        ),
    )[:TOP_PROGRAM_COUNT]
    labels = [
        f"{language_for(program['file_name'])}\n"
        f"{program['file_name'].removeprefix('file-lister.')}"
        for program in programs
    ]
    figure, axis = plt.subplots(figsize=(19.2, 10.8), dpi=100)
    positions = list(range(len(programs)))
    bar_width = 0.24
    metrics = [
        (
            "Non-ws lines",
            [program["non_whitespace_lines"] for program in programs],
            "#3b82f6",
        ),
        (
            "Non-ws chars",
            [program["non_whitespace_chars"] for program in programs],
            "#f97316",
        ),
        (
            "Non-alnum chars",
            [program["non_alphanumeric_chars"] for program in programs],
            "#22c55e",
        ),
    ]

    for index, (name, values, color) in enumerate(metrics):
        offset = (index - 1) * bar_width
        bars = axis.bar(
            [position + offset for position in positions],
            values,
            width=bar_width,
            label=name,
            color=color,
        )
        axis.bar_label(bars, padding=4, fontsize=10)

    axis.set_title(
        f"Top {len(programs)} Shortest File-Lister Programs", fontsize=24, pad=20
    )
    axis.set_xticks(positions, labels)
    axis.set_xlabel("Language and source file", fontsize=16, labelpad=14)
    axis.set_ylabel("Count", fontsize=16, labelpad=14)
    axis.tick_params(axis="x", labelsize=12)
    axis.tick_params(axis="y", labelsize=13)
    axis.grid(axis="y", linestyle="--", alpha=0.35)
    axis.set_axisbelow(True)
    axis.legend(loc="upper center", bbox_to_anchor=(0.5, 1.12), ncol=3)
    figure.tight_layout(rect=(0, 0, 1, 0.92))

    output = folder / "lister-chart.png"
    figure.savefig(output, dpi=100)
    plt.close(figure)
    print(f"Chart saved to {output}")


if __name__ == "__main__":
    main()
