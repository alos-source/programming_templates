# /// script
# requires-python = ">=3.11"
# dependencies = []
# ///
"""Starter template for standalone PEP-723 Python scripts.

Follows python-project-standards: English identifiers, module docstring,
3-group import ordering, pathlib.Path, type hints, Sphinx docstrings,
logging instead of print(), specific exception handling, and __main__ guard.
"""

import argparse
import logging
from pathlib import Path

DEFAULT_LOG_FORMAT = "%(asctime)s | %(levelname)s | %(name)s | %(message)s"
LOGGER = logging.getLogger(__name__)


def process_input(input_path: Path) -> int:
    """Validate and process the given input path.

    :param input_path: File path to inspect.
    :return: Number of non-empty lines read from the file.
    :raises FileNotFoundError: If ``input_path`` does not exist.
    """
    if not input_path.is_file():
        raise FileNotFoundError(f"Input file not found: {input_path}")

    lines = [line for line in input_path.read_text(encoding="utf-8").splitlines() if line.strip()]
    LOGGER.info("Processed %d non-empty lines from %s", len(lines), input_path)
    return len(lines)


def _parse_args() -> argparse.Namespace:
    """Parse command-line arguments.

    :return: Parsed argument namespace.
    """
    parser = argparse.ArgumentParser(description="Standalone PEP-723 script template.")
    parser.add_argument("input_path", type=Path, help="Path to the input file.")
    parser.add_argument("--verbose", action="store_true", help="Enable debug logging.")
    return parser.parse_args()


def main() -> int:
    """Execute the CLI workflow.

    :return: Process exit code (0 on success, 1 on expected runtime failure).
    """
    args = _parse_args()
    logging.basicConfig(
        level=logging.DEBUG if args.verbose else logging.INFO,
        format=DEFAULT_LOG_FORMAT,
    )

    try:
        process_input(args.input_path)
    except (FileNotFoundError, OSError, UnicodeDecodeError) as exc:
        LOGGER.error("Execution failed: %s", exc)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
