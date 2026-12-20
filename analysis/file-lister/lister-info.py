import argparse
import json
from pathlib import Path


def measure(path):
    contents = path.read_text(encoding="utf-8")
    return (
        path.name,
        sum(bool(line.strip()) for line in contents.splitlines()),
        sum(not character.isspace() for character in contents),
        sum(not character.isalnum() for character in contents),
    )


def collect_metrics(folder):
    programs = (path for path in folder.glob("file-lister.*") if path.is_file())
    return sorted(
        (measure(path) for path in programs),
        key=lambda result: (result[2], result[0]),
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    results = collect_metrics(Path(__file__).resolve().parent)
    if args.json:
        print(
            json.dumps(
                [
                    {
                        "file_name": name,
                        "non_whitespace_lines": lines,
                        "non_whitespace_chars": non_whitespace,
                        "non_alphanumeric_chars": non_alphanumeric,
                    }
                    for name, lines, non_whitespace, non_alphanumeric in results
                ]
            )
        )
        return

    print(f"{'Program':<34} {'Non-ws lines':>14} {'Non-ws chars':>14} {'Non-alnum chars':>16}")
    print("-" * 83)
    for name, lines, non_whitespace, non_alphanumeric in results:
        print(f"{name:<34} {lines:>14} {non_whitespace:>14} {non_alphanumeric:>16}")


if __name__ == "__main__":
    main()
