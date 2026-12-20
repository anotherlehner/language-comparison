"""Rank languages and chart source metrics.

Text-adventure SLOC is lower-is-better. Missing values are excluded from
normalization and each affected language's weighted average is renormalized
over its available metrics, so scores may use different metric sets. Languages
with no positively weighted available metrics are omitted from rankings.
Languages listed in exclude.json are omitted from metric collection and charts.
"""

import argparse
import json
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

from info import METRICS, collect_metrics

ROOT = Path(__file__).resolve().parent
CHARTS_DIR = ROOT / "charts"
CATEGORIES_FILE_NAME = "language-categories.json"
WEIGHTS_FILE_NAME = "preference-metric-weights.json"
EXCLUDE_FILE_NAME = "exclude.json"
MAINSTREAM_LANGUAGES = (
    "Ruby",
    "Lua",
    "Python",
    "JavaScript",
    "TypeScript",
    "Go",
    "Rust",
    "C",
    "Scala",
)
TO_JS_LANGUAGES = (
    "CoffeeScript",
    "Nim",
    "Kotlin",
    "Scala",
    "OCaml",
    "Dart",
    "TypeScript",
    "Haxe",
    "F#",
    "ReScript",
    "PureScript",
    "ClojureScript",
    "Gleam",
    "JavaScript"
)
SYSTEMS_LANGUAGES = (
    "Nim",
    "OCaml",
    "Go",
    "Haxe",
    "Haskell",
    "Roc",
    "C++",
    "C",
    "Rust",
    "Zig"
)
FUNCTIONAL_LANGUAGES = (
    "Unison",
    "Lean",
    "Scala",
    "OCaml",
    "Haskell",
    "F#",
    "PureScript",
    "Standard ML",
    "ClojureScript",
    "Roc",
    "Gleam",
    "Elm",
    "Clojure",
    "Erlang",
    "Elixir",
    "Scheme",
    "Racket"
)
WASM_LANGUAGES = (  # Keep in sync with wasm.md.
    "C",
    "C++",
    "C#",
    "Clojure",
    "Common Lisp",
    "Dart",
    "F#",
    "Go",
    "Haskell",
    "Io",
    "Java",
    "JavaScript",
    "Kotlin",
    "Lua",
    "Nim",
    "OCaml",
    "Perl",
    "Prolog",
    "Python",
    "Racket",
    "Roc",
    "Ruby",
    "Rust",
    "Scala",
    "Scheme",
    "TypeScript",
    "Zig",
)
HIGHER_IS_BETTER = frozenset({"sloc_ratio"})
WINNER_COUNT = 3
SERIES = (
    ("text_adv_sloc", "Text-adventure SLOC", "#0f766e", "%.0f"),
    ("distinct_operators", "Distinct operators", "#0ea5e9", "%.2f"),
    ("special_char_density", "Special-char density", "#ec4899", "%.3f"),
    ("max_indent_depth", "Max indent depth", "#84cc16", "%.2f"),
    ("average_sloc_line_length", "Avg SLOC line length", "#a855f7", "%.2f"),
    ("program_density", "Program density", "#eab308", "%.2f"),
    ("sloc_ratio", "SLOC ratio", "#14b8a6", "%.3f"),
    ("operand_reuse", "Operand reuse", "#f97316", "%.2f"),
    ("paren_nesting_depth", "Paren nesting depth", "#6366f1", "%.2f"),
    ("keyword_density", "Keyword density", "#ef4444", "%.3f"),
    ("non_alnum_line_density", "Non-alnum line density", "#22c55e", "%.3f"),
    ("structural_line_share", "Structural line share", "#78716c", "%.3f"),
)
WINNER_SERIES = (("weighted_preference", "Weighted preference", "#8b5cf6"),) + tuple(
    (f"{field}_preference", name, color) for field, name, color, _ in SERIES
)


def load_json(name):
    path = ROOT / name
    try:
        return json.loads(path.read_text())
    except (OSError, json.JSONDecodeError) as error:
        raise ValueError(f"Cannot read {path}: {error}") from error


def load_preference_weights():
    weights = load_json(WEIGHTS_FILE_NAME)
    if not isinstance(weights, dict):
        raise ValueError(f"{WEIGHTS_FILE_NAME} must contain a JSON object")
    unknown = sorted(set(weights) - set(METRICS))
    missing = [m for m in METRICS if m not in weights]
    if unknown or missing:
        raise ValueError(
            f"{WEIGHTS_FILE_NAME} keys must be exactly {', '.join(METRICS)}"
            f" (unknown: {unknown}, missing: {missing})"
        )
    for metric, weight in weights.items():
        if (
            isinstance(weight, bool)
            or not isinstance(weight, (int, float))
            or weight < 0
        ):
            raise ValueError(
                f"{WEIGHTS_FILE_NAME}: weight for {metric} must be a number >= 0"
            )
    if sum(weights.values()) <= 0:
        raise ValueError(
            f"{WEIGHTS_FILE_NAME}: at least one weight must be above 0"
        )
    return weights


def load_excluded_languages():
    excluded = load_json(EXCLUDE_FILE_NAME)
    if not isinstance(excluded, list) or not all(
        isinstance(language, str) for language in excluded
    ):
        raise ValueError(f"{EXCLUDE_FILE_NAME} must contain a JSON list of language names")
    return set(excluded)


def add_weighted_preference(languages, weights):
    """Score each language as the weighted mean of normalized metric scores.

    Lower values score higher, except for metrics in HIGHER_IS_BETTER.
    Missing metrics are excluded and the remaining weights are renormalized.
    Languages with no available positive-weight metrics have no score.
    """
    if not languages:
        return []
    metric_preferences = {}
    for metric in METRICS:
        values = [language[metric] for language in languages]
        available = [value for value in values if value is not None]
        if not available:
            metric_preferences[metric] = [None] * len(values)
            continue
        low, high = min(available), max(available)
        metric_preferences[metric] = [
            None
            if value is None
            else 1.0
            if low == high
            else (value - low) / (high - low)
            if metric in HIGHER_IS_BETTER
            else 1.0 - (value - low) / (high - low)
            for value in values
        ]
    scored = []
    for index, language in enumerate(languages):
        available = [
            metric for metric in METRICS
            if metric_preferences[metric][index] is not None
        ]
        total_weight = sum(weights[metric] for metric in available)
        score = (
            sum(
                weights[metric] * metric_preferences[metric][index]
                for metric in available
            ) / total_weight
            if total_weight else None
        )
        normalized = {
            f"{metric}_preference": metric_preferences[metric][index]
            for metric in METRICS
        }
        scored.append({**language, **normalized, "weighted_preference": score})
    return sorted(
        scored,
        key=lambda l: (
            l["weighted_preference"] is None,
            -l["weighted_preference"] if l["weighted_preference"] is not None else 0,
            l["language"],
        ),
    )


def save_chart(languages, metrics, title, y_label, output):
    figure, axis = plt.subplots(
        figsize=(max(19.2, len(languages) * 0.8), 10.8), dpi=100
    )
    positions = list(range(len(languages)))
    bar_width = 0.72 / len(metrics)
    for index, (name, values, color, value_format) in enumerate(metrics):
        offset = (index - (len(metrics) - 1) / 2) * bar_width
        present = [
            (position + offset, value)
            for position, value in zip(positions, values)
            if value is not None
        ]
        bars = axis.bar(
            [position for position, _ in present],
            [value for _, value in present],
            width=bar_width,
            label=name,
            color=color,
        )
        axis.bar_label(
            bars,
            padding=4,
            fontsize=10 if len(metrics) < 4 else 7,
            fmt=value_format,
            rotation=0 if len(metrics) < 4 else 90,
        )
    many = len(metrics) > 3
    axis.set_title(title, fontsize=24, pad=90 if many else 20)
    axis.set_xticks(
        positions,
        [language["language"] for language in languages],
        rotation=45 if len(languages) > 12 else 0,
        ha="right" if len(languages) > 12 else "center",
    )
    axis.set_xlabel("Language", fontsize=16, labelpad=14)
    axis.set_ylabel(y_label, fontsize=16, labelpad=14)
    axis.tick_params(axis="x", labelsize=12)
    axis.tick_params(axis="y", labelsize=13)
    axis.grid(axis="y", linestyle="--", alpha=0.35)
    axis.set_axisbelow(True)
    if len(metrics) > 1:
        axis.legend(
            loc="lower center" if many else "upper center",
            bbox_to_anchor=(0.5, 1.0 if many else 1.12),
            ncol=2 if len(metrics) <= 3 else 7,
        )
    figure.tight_layout(rect=(0, 0, 1, 0.92))
    figure.savefig(output, dpi=100)
    plt.close(figure)
    print(f"Chart saved to {output}")


def save_ranking_chart(languages, title, y_label, output):
    save_chart(
        languages,
        [
            (
                "Weighted preference",
                [language["weighted_preference"] for language in languages],
                "#8b5cf6",
                "%.3f",
            )
        ],
        title,
        y_label,
        output,
    )


def save_metric_chart(languages, title, output, metrics):
    figure, axes = plt.subplots(
        len(metrics),
        1,
        figsize=(max(19.2, len(languages) * 0.8), 13.5),
        squeeze=False,
    )
    axes = axes[:, 0]
    for axis, (field, name, color, value_format) in zip(axes, metrics):
        ordered = sorted(
            languages,
            key=lambda l: (
                l[field] is None,
                l[field] if l[field] is not None else 0,
                l["language"],
            ),
        )
        positions = list(range(len(ordered)))
        present = [
            (position, language[field])
            for position, language in zip(positions, ordered)
            if language[field] is not None
        ]
        bars = axis.bar(
            [position for position, _ in present],
            [value for _, value in present],
            color=color,
        )
        axis.bar_label(bars, padding=4, fontsize=9, fmt=value_format)
        axis.set_ylabel(name, fontsize=14, labelpad=12)
        axis.set_xticks(
            positions,
            [l["language"] for l in ordered],
            rotation=45,
            ha="right",
        )
        axis.grid(axis="y", linestyle="--", alpha=0.35)
        axis.set_axisbelow(True)
        axis.tick_params(axis="x", labelsize=11)
        axis.tick_params(axis="y", labelsize=12)
    figure.suptitle(title, fontsize=24)
    figure.tight_layout(rect=(0, 0, 1, 0.96))
    figure.savefig(output, dpi=100)
    plt.close(figure)
    print(f"Chart saved to {output}")


def main():
    parser = argparse.ArgumentParser(
        description="Rank programming languages by weighted preference."
    )
    parser.parse_args()

    try:
        weights = load_preference_weights()
        categories = load_json(CATEGORIES_FILE_NAME)
        excluded = load_excluded_languages()
    except ValueError as error:
        parser.error(str(error))
    typing_by_language = {
        language: category.get("typing")
        for language, category in categories.items()
    }

    languages = collect_metrics(exclude_languages=excluded)
    if not languages:
        parser.error("no source files found for non-excluded languages")
    CHARTS_DIR.mkdir(exist_ok=True)

    scored = add_weighted_preference(languages, weights)
    ranked = [
        language for language in scored if language["weighted_preference"] is not None
    ]
    unranked = [
        language["language"] for language in scored
        if language["weighted_preference"] is None
    ]
    if unranked:
        print(
            "Unranked (no positively weighted metrics): " + ", ".join(unranked),
            file=sys.stderr,
        )
    if not ranked:
        parser.error("no languages have positively weighted metrics available")
    save_ranking_chart(
        ranked,
        "Languages Ranked by Weighted Preference",
        "Preference score (0-1, higher is better)",
        CHARTS_DIR / "weighted-preference-chart.png",
    )

    for index in range(0, len(SERIES), 2):
        pair = SERIES[index:index + 2]
        save_metric_chart(
            languages,
            f"Language Metrics {index // 2 + 1}",
            CHARTS_DIR / f"metrics{index // 2 + 1}-chart.png",
            pair,
        )

    winner_count = min(WINNER_COUNT, len(ranked))
    save_chart(
        ranked[:winner_count],
        [
            (
                name,
                [language[field] for language in ranked[:winner_count]],
                color,
                "%.2f",
            )
            for field, name, color in WINNER_SERIES
        ],
        f"Top {winner_count} Languages by Weighted Preference",
        "Normalized score (0-1, higher is better)",
        CHARTS_DIR / f"top-{winner_count}-winners-chart.png",
    )

    # MAINSTREAM LANGUAGES -------------------
    found = {language["language"] for language in languages}
    missing = [l for l in MAINSTREAM_LANGUAGES if l not in found and l not in excluded]
    if missing:
        parser.error("missing mainstream languages: " + ", ".join(missing))
    mainstream = [
        language for language in add_weighted_preference(
            [l for l in languages if l["language"] in MAINSTREAM_LANGUAGES],
            weights,
        )
        if language["weighted_preference"] is not None
    ]
    if mainstream:
        save_ranking_chart(
            mainstream,
            "Mainstream Languages Ranked by Weighted Preference",
            "Preference score (0-1, higher is better)",
            CHARTS_DIR / "mainstream-weighted-preference-chart.png",
        )

    # TO-JS LANGUAGES --------------------
    found = {language["language"] for language in languages}
    missing = [l for l in TO_JS_LANGUAGES if l not in found and l not in excluded]
    if missing:
        parser.error("missing to_js languages: " + ", ".join(missing))
    to_js = [
        language for language in add_weighted_preference(
            [l for l in languages if l["language"] in TO_JS_LANGUAGES],
            weights,
        )
        if language["weighted_preference"] is not None
    ]
    if to_js:
        save_ranking_chart(
            to_js,
            "To_JS Languages Ranked by Weighted Preference",
            "Preference score (0-1, higher is better)",
            CHARTS_DIR / "to-js-weighted-preference-chart.png",
        )

    # SYSTEMS LANGUAGES ----------------
    found = {language["language"] for language in languages}
    missing = [l for l in SYSTEMS_LANGUAGES if l not in found and l not in excluded]
    if missing:
        parser.error("missing systems_langs languages: " + ", ".join(missing))
    systems_langs = [
        language for language in add_weighted_preference(
            [l for l in languages if l["language"] in SYSTEMS_LANGUAGES],
            weights,
        )
        if language["weighted_preference"] is not None
    ]
    if systems_langs:
        save_ranking_chart(
            systems_langs,
            "Systems Languages Ranked by Weighted Preference",
            "Preference score (0-1, higher is better)",
            CHARTS_DIR / "systems-weighted-preference-chart.png",
        )

    # FUNCTIONAL LANGUAGES ----------------
    found = {language["language"] for language in languages}
    missing = [l for l in FUNCTIONAL_LANGUAGES if l not in found and l not in excluded]
    if missing:
        parser.error("missing functional_langs languages: " + ", ".join(missing))
    functional_langs = [
        language for language in add_weighted_preference(
            [l for l in languages if l["language"] in FUNCTIONAL_LANGUAGES],
            weights,
        )
        if language["weighted_preference"] is not None
    ]
    if functional_langs:
        save_ranking_chart(
            functional_langs,
            "Functional Languages Ranked by Weighted Preference",
            "Preference score (0-1, higher is better)",
            CHARTS_DIR / "functional-weighted-preference-chart.png",
        )

    # WASM LANGUAGES ----------------
    found = {language["language"] for language in languages}
    missing = [l for l in WASM_LANGUAGES if l not in found and l not in excluded]
    if missing:
        parser.error("missing wasm languages: " + ", ".join(missing))
    wasm_langs = [
        language for language in add_weighted_preference(
            [l for l in languages if l["language"] in WASM_LANGUAGES],
            weights,
        )
        if language["weighted_preference"] is not None
    ]
    if wasm_langs:
        save_ranking_chart(
            wasm_langs,
            "WebAssembly Languages Ranked by Weighted Preference",
            "Preference score (0-1, higher is better)",
            CHARTS_DIR / "wasm-weighted-preference-chart.png",
        )

    # STATIC/DYNAMIC LANGUAGES --------------------
    for typing, adverb in (("static", "Statically"), ("dynamic", "Dynamically")):
        group = [
            language
            for language in languages
            if typing_by_language.get(language["language"]) == typing
        ]
        if not group:
            continue
        ranked_group = [
            language for language in add_weighted_preference(group, weights)
            if language["weighted_preference"] is not None
        ]
        if not ranked_group:
            continue
        save_ranking_chart(
            ranked_group,
            f"{adverb} Typed Languages Ranked by Weighted Preference",
            "Preference score (0-1, within this group)",
            CHARTS_DIR / f"{typing}-weighted-preference-chart.png",
        )


if __name__ == "__main__":
    main()
