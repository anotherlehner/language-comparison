import io
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import chart
import info


class TextAdventureMetricsTests(unittest.TestCase):
    def test_excluded_languages_are_not_measured(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "text-adventure").mkdir()
            python = root / "example.py"
            ruby = root / "example.rb"
            python.write_text("x = 1\n")
            ruby.write_text("x = 1\n")
            adventure_python = root / "text-adventure" / "adventure.py"
            adventure_python.write_text("x = 1\n")
            with (
                patch.object(info, "ROOT", root),
                patch.object(info, "source_files", return_value=[python, ruby]),
                patch.object(info, "measure", wraps=info.measure) as measure,
                patch.object(Path, "read_text", side_effect=Path.read_text, autospec=True) as read_text,
            ):
                results = info.collect_metrics(root, exclude_languages={"Python"})
        self.assertEqual([result["language"] for result in results], ["Ruby"])
        measure.assert_called_once_with(ruby)
        self.assertNotIn(adventure_python, [call.args[0] for call in read_text.call_args_list])

    def test_exact_adventure_files_supply_sloc_without_changing_other_metrics(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            adventure = root / "text-adventure"
            adventure.mkdir()
            python = root / "other.py"
            ruby = root / "other.rb"
            ocaml = root / "other.ml"
            for path in (python, ruby, ocaml):
                path.write_text("x = 1\n", encoding="utf-8")
            (adventure / "adventure.py").write_text(
                "begin\n{ }\nx = 1\n\nend\nprint(x)\n", encoding="utf-8"
            )
            (adventure / "adventure-test.rb").write_text("x\n", encoding="utf-8")
            (adventure / "adventure.ml").write_text("x\ny\n", encoding="utf-8")
            (adventure / "adventure.mli").write_text("x\n", encoding="utf-8")
            with (
                patch.object(info, "ROOT", root),
                patch.object(info, "source_files", return_value=[python, ruby, ocaml]),
            ):
                baseline = info.aggregate([info.measure(p) for p in (python, ruby, ocaml)])
                results = info.collect_metrics(root)

        by_language = {result["language"]: result for result in results}
        self.assertEqual(by_language["Python"]["text_adv_sloc"], 2)
        self.assertIsNone(by_language["Ruby"]["text_adv_sloc"])
        self.assertEqual(by_language["OCaml"]["text_adv_sloc"], 2)
        self.assertEqual(
            [{k: v for k, v in result.items() if k != "text_adv_sloc"} for result in results],
            baseline,
        )

    def test_empty_adventure_is_zero_and_missing_is_blank_or_null(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "text-adventure").mkdir()
            (root / "text-adventure" / "adventure.py").write_text("end\n{}\n")
            python = root / "other.py"
            ruby = root / "other.rb"
            python.write_text("x\n")
            ruby.write_text("x\n")
            with (
                patch.object(info, "ROOT", root),
                patch.object(info, "source_files", return_value=[python, ruby]),
            ):
                results = info.collect_metrics(root)
        self.assertEqual(results[0]["text_adv_sloc"], 0)
        self.assertIsNone(results[1]["text_adv_sloc"])
        with (
            patch.object(info, "collect_metrics", return_value=results),
            patch.object(sys, "argv", ["info.py", "--json"]),
            patch("sys.stdout", new_callable=io.StringIO) as stdout,
        ):
            info.main()
        self.assertIsNone(json.loads(stdout.getvalue())[1]["text_adv_sloc"])
        with (
            patch.object(info, "collect_metrics", return_value=results),
            patch.object(sys, "argv", ["info.py"]),
            patch("sys.stdout", new_callable=io.StringIO) as stdout,
        ):
            info.main()
        ruby_row = stdout.getvalue().splitlines()[3]
        self.assertEqual(ruby_row[25:39], " " * 14)


class PreferenceTests(unittest.TestCase):
    def language(self, name, sloc, other):
        return {
            "language": name,
            **{metric: other for metric in info.METRICS},
            "text_adv_sloc": sloc,
        }

    def test_missing_sloc_is_excluded_and_remaining_weights_are_renormalized(self):
        weights = {metric: 0 for metric in info.METRICS}
        weights.update(text_adv_sloc=3, distinct_operators=1)
        languages = [
            self.language("A", 10, 10),
            self.language("B", 20, 0),
            self.language("C", None, 5),
        ]
        ranked = {item["language"]: item for item in chart.add_weighted_preference(languages, weights)}
        self.assertEqual(ranked["A"]["weighted_preference"], 0.75)
        self.assertEqual(ranked["B"]["weighted_preference"], 0.25)
        self.assertEqual(ranked["C"]["weighted_preference"], 0.5)
        self.assertIsNone(ranked["C"]["text_adv_sloc_preference"])

    def test_missing_or_zero_weight_metrics_do_not_create_a_score(self):
        weights = {metric: 0 for metric in info.METRICS}
        weights["text_adv_sloc"] = 1
        ranked = chart.add_weighted_preference([
            self.language("Missing", None, 1),
            self.language("Empty", 0, 1),
        ], weights)
        self.assertEqual([item["language"] for item in ranked], ["Empty", "Missing"])
        self.assertEqual(ranked[0]["weighted_preference"], 1)
        self.assertIsNone(ranked[1]["weighted_preference"])
        all_missing = chart.add_weighted_preference([self.language("Missing", None, 1)], weights)
        self.assertIsNone(all_missing[0]["weighted_preference"])

    def test_charts_accept_missing_metric_and_preference_values(self):
        languages = [
            self.language("Present", 0, 1),
            self.language("Missing", None, 1),
        ]
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "chart.png"
            chart.save_metric_chart(languages, "Metrics", output, chart.SERIES[:1])
            self.assertTrue(output.is_file())
            chart.save_chart(
                languages, [("SLOC", [0, None], "#000000", "%.0f")],
                "Scores", "Score", output,
            )
            self.assertTrue(output.is_file())

    def test_wasm_chart_filters_languages_and_normalizes_within_group(self):
        names = set(
            chart.MAINSTREAM_LANGUAGES + chart.TO_JS_LANGUAGES
            + chart.SYSTEMS_LANGUAGES + chart.FUNCTIONAL_LANGUAGES
            + chart.WASM_LANGUAGES
        )
        languages = [
            self.language(name, 0 if name == "C" else 10 if name == "Rust" else
                          100 if name == "CoffeeScript" else 5, 1)
            for name in sorted(names)
        ]
        weights = {metric: 0 for metric in info.METRICS}
        weights["text_adv_sloc"] = 1
        with (
            tempfile.TemporaryDirectory() as directory,
            patch.object(chart, "CHARTS_DIR", Path(directory)),
            patch.object(chart, "collect_metrics", return_value=languages),
            patch.object(chart, "load_preference_weights", return_value=weights),
            patch.object(chart, "load_json", return_value={}),
            patch.object(chart, "load_excluded_languages", return_value=set()),
            patch.object(chart, "save_ranking_chart") as save_ranking,
            patch.object(chart, "save_metric_chart"),
            patch.object(chart, "save_chart"),
            patch.object(sys, "argv", ["chart.py"]),
        ):
            chart.main()
        wasm_call = next(
            call for call in save_ranking.call_args_list
            if call.args[3].name == "wasm-weighted-preference-chart.png"
        )
        ranked = wasm_call.args[0]
        self.assertEqual({item["language"] for item in ranked}, set(chart.WASM_LANGUAGES))
        self.assertEqual(ranked[0]["language"], "C")
        self.assertEqual(ranked[0]["weighted_preference"], 1)
        self.assertEqual(ranked[-1]["language"], "Rust")
        self.assertEqual(ranked[-1]["weighted_preference"], 0)

    def test_exclusions_apply_to_all_charts_and_group_checks(self):
        names = set(
            chart.MAINSTREAM_LANGUAGES + chart.TO_JS_LANGUAGES
            + chart.SYSTEMS_LANGUAGES + chart.FUNCTIONAL_LANGUAGES
            + chart.WASM_LANGUAGES
        )
        excluded = {"C", "Rust"}
        languages = [
            self.language(name, 10 if name == "Go" else 5, 1)
            for name in sorted(names - excluded)
        ]
        weights = {metric: 0 for metric in info.METRICS}
        weights["text_adv_sloc"] = 1
        with (
            tempfile.TemporaryDirectory() as directory,
            patch.object(chart, "CHARTS_DIR", Path(directory)),
            patch.object(chart, "collect_metrics", return_value=languages) as collect,
            patch.object(chart, "load_preference_weights", return_value=weights),
            patch.object(chart, "load_json", return_value={"Go": {"typing": "static"}}),
            patch.object(chart, "load_excluded_languages", return_value=excluded),
            patch.object(chart, "save_ranking_chart") as save_ranking,
            patch.object(chart, "save_metric_chart") as save_metric,
            patch.object(chart, "save_chart") as save_chart,
            patch.object(sys, "argv", ["chart.py"]),
        ):
            chart.main()
        collect.assert_called_once_with(exclude_languages=excluded)
        for call in save_ranking.call_args_list + save_metric.call_args_list + save_chart.call_args_list:
            self.assertTrue(excluded.isdisjoint(item["language"] for item in call.args[0]))
        overall = save_ranking.call_args_list[0].args[0]
        self.assertEqual(next(item for item in overall if item["language"] == "Go")["weighted_preference"], 0)

    def test_exclusion_file_requires_list_of_strings(self):
        for value in ({}, ["Python", 1], "Python"):
            with self.subTest(value=value), patch.object(chart, "load_json", return_value=value):
                with self.assertRaisesRegex(ValueError, "JSON list of language names"):
                    chart.load_excluded_languages()
        with patch.object(chart, "load_json", return_value=[]):
            self.assertEqual(chart.load_excluded_languages(), set())


if __name__ == "__main__":
    unittest.main()
