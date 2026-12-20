"""Write adventure-report.md: rankings by category, per-metric leaders and a
weight-sensitivity analysis, using the same weights as chart.py."""

import json
from pathlib import Path

import chart

CATEGORY_FILE = "language-categories.json"
REPORT_FILE = "adventure-report.md"
SENSITIVITY_FACTORS = (0, 0.5, 2)
METRIC_NAMES = {
    field.removesuffix("_preference"): label
    for label, field, _ in chart.WINNER_SERIES
}


def language_of(program):
    return chart.language_for(program["file_name"])


def fmt(value):
    return f"{value:.0f}" if float(value).is_integer() or value > 100 else f"{value:.2f}"


def rank(programs, weights):
    return chart.add_weighted_preference(programs, weights)


def table(headers, rows):
    lines = [
        "| " + " | ".join(headers) + " |",
        "|" + "|".join("---" for _ in headers) + "|",
    ]
    lines += ["| " + " | ".join(str(cell) for cell in row) + " |" for row in rows]
    return lines


def ranking_table(ranked, categories):
    return table(
        ["#", "Language", "Typing", "Paradigm", "Score"],
        [
            (
                position,
                language_of(program),
                categories.get(language_of(program), {}).get("typing", "?"),
                categories.get(language_of(program), {}).get("paradigm", "?"),
                f"{program['weighted_preference']:.3f}",
            )
            for position, program in enumerate(ranked, 1)
        ],
    )


def category_sections(programs, weights, categories):
    groups = (
        (
            "Simplest dynamically typed language",
            lambda c: c.get("typing") == "dynamic",
        ),
        (
            "Simplest statically typed language",
            lambda c: c.get("typing") == "static",
        ),
        (
            "Simplest statically typed functional / multi-paradigm language",
            lambda c: c.get("typing") == "static"
            and c.get("paradigm") in ("functional", "multi"),
        ),
    )
    lines = []
    for title, include in groups:
        members = [
            program
            for program in programs
            if include(categories.get(language_of(program), {}))
        ]
        lines += [f"### {title}", ""]
        lines += ranking_table(rank(members, weights), categories)
        lines.append("")
    return lines


def metric_leaders(programs, weights):
    rows = []
    for metric in chart.PREFERENCE_METRICS:
        ordered = sorted(programs, key=lambda program: program[metric])
        best, worst = ordered[0], ordered[-1]
        rows.append(
            (
                METRIC_NAMES.get(metric, metric),
                weights[metric],
                f"{language_of(best)} ({fmt(best[metric])})",
                f"{language_of(worst)} ({fmt(worst[metric])})",
            )
        )
    return table(["Metric", "Weight", "Best (lowest)", "Worst (highest)"], rows)


def sensitivity(programs, weights):
    baseline = [language_of(p) for p in rank(programs, weights)]
    top = baseline[:5]
    ranks = {language: [] for language in top}
    rows = []
    for metric in chart.PREFERENCE_METRICS:
        cells = [METRIC_NAMES.get(metric, metric)]
        for factor in SENSITIVITY_FACTORS:
            changed = {**weights, metric: weights[metric] * factor}
            if sum(changed.values()) <= 0:
                cells.append("n/a")
                continue
            order = [language_of(p) for p in rank(programs, changed)]
            for language in top:
                ranks[language].append(order.index(language) + 1)
            cells.append(f"{order[0]} / {order[1]} / {order[2]}")
        rows.append(cells)
    headers = ["Metric weight changed"] + [
        f"x{factor:g}: top 3" for factor in SENSITIVITY_FACTORS
    ]
    stability = table(
        ["Language", "Baseline rank", "Best rank", "Worst rank"],
        [
            (
                language,
                baseline.index(language) + 1,
                min(ranks[language]),
                max(ranks[language]),
            )
            for language in top
        ],
    )
    return table(headers, rows), stability


def build_report(programs, weights, categories):
    ranked = rank(programs, weights)
    sensitivity_rows, stability_rows = sensitivity(programs, weights)
    missing = sorted(
        {language_of(p) for p in programs} - set(categories)
    )
    lines = [
        "# Text-adventure language report",
        "",
        f"Languages compared: {len(programs)} (shortest program per language "
        "by non-whitespace characters).",
        "Every measure is lower-is-better. Each is min-max normalized to "
        "0-1 (1 = best) across the languages being ranked, then combined "
        "using the weights in `preference-metric-weights.json`.",
        "",
        "## Overall ranking",
        "",
        *ranking_table(ranked, categories),
        "",
        "## Rankings by goal",
        "",
        "Scores are re-normalized within each group, so they are not "
        "comparable to the overall scores. Edit `language-categories.json` "
        "to change group membership.",
        "",
        *category_sections(programs, weights, categories),
        "## Best and worst per measure",
        "",
        *metric_leaders(programs, weights),
        "",
        "## Sensitivity to weights",
        "",
        "Top 3 languages when one measure's weight is multiplied by the "
        "factor shown (all other weights unchanged).",
        "",
        *sensitivity_rows,
        "",
        "Rank range of the current top 5 across all of those scenarios:",
        "",
        *stability_rows,
        "",
        "## Caveats",
        "",
        "- Halstead volume and density come from a lexer, not a parser, and "
        "treat each string literal as one token, so languages with long "
        "prose strings look lighter than they read.",
        "- Indent depth is indentation relative to the smallest indent in "
        "the file; it is misleading for Lisp-style alignment.",
        "- Comment counts are a line-prefix heuristic; "
        "block comments are not counted.",
        "- The programs implement the same adventure but were not written "
        "to the same style rules, so small score gaps are noise.",
    ]
    if missing:
        lines += [
            f"- No category entry for: {', '.join(missing)} "
            f"(add to `{CATEGORY_FILE}`).",
        ]
    return "\n".join(lines) + "\n"


def main():
    folder = Path(__file__).resolve().parent
    weights = chart.load_preference_weights(folder)
    categories = json.loads((folder / CATEGORY_FILE).read_text())
    programs = chart.one_program_per_language(
        sorted(
            chart.load_metrics(folder),
            key=lambda p: (p["non_whitespace_chars"], p["file_name"]),
        )
    )
    output = folder / REPORT_FILE
    output.write_text(build_report(programs, weights, categories))
    print(f"Report saved to {output}")


if __name__ == "__main__":
    main()
