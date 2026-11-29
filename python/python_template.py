# /// script
# requires-python = ">=3.11"
# dependencies = [
#     "python-dotenv>=1.0.0",
#     "requests>=2.32.0",
# ]
# ///
"""Starter template for standalone PEP-723 Python scripts with .env settings.

Demonstrates python-project-standards: PEP-723 metadata for uv, English
identifiers and docstrings, 3-group import ordering, pathlib.Path, typed
settings, logging instead of print(), specific exception handling, and
safe __main__ execution guard.
"""

from dataclasses import dataclass
import logging
import os
from pathlib import Path

from dotenv import load_dotenv
import requests

DEFAULT_LOG_FORMAT = "%(asctime)s | %(levelname)s | %(name)s | %(message)s"
DEFAULT_API_URL = "https://api.example.com/data"
DEFAULT_TIMEOUT_SECONDS = 10.0
LOGGER = logging.getLogger(__name__)


@dataclass(frozen=True)
class AppSettings:
    """Typed configuration loaded from environment variables."""

    api_key: str
    api_url: str = DEFAULT_API_URL
    timeout_seconds: float = DEFAULT_TIMEOUT_SECONDS

    @classmethod
    def from_env(cls) -> "AppSettings":
        """Load and validate application settings from environment variables.

        :return: Validated ``AppSettings`` instance.
        :raises ValueError: If required environment variables are missing or invalid.
        """
        api_key = os.environ.get("API_KEY", "").strip()
        if not api_key:
            raise ValueError("Missing required environment variable: API_KEY")

        api_url = os.environ.get("API_URL", DEFAULT_API_URL).strip()
        raw_timeout = os.environ.get("TIMEOUT_SECONDS", str(DEFAULT_TIMEOUT_SECONDS))
        try:
            timeout_seconds = float(raw_timeout)
        except ValueError as exc:
            raise ValueError(f"Invalid TIMEOUT_SECONDS value: {raw_timeout!r}") from exc

        return cls(
            api_key=api_key,
            api_url=api_url,
            timeout_seconds=timeout_seconds,
        )


class SampleService:
    """Example service class illustrating encapsulation and logging."""

    def __init__(self, name: str) -> None:
        """Initialize the service instance.

        :param name: Human-readable service name.
        :return: None.
        """
        self._name = name
        self.processed_count = 0

    def get_name(self) -> str:
        """Return the configured service name.

        :return: Service name string.
        """
        LOGGER.debug("Accessing service name: %s", self._name)
        return self._name

    def process_items(self, items: list[int]) -> int:
        """Process a list of integer items and update the internal counter.

        :param items: Sequence of integers to process.
        :return: Number of processed items.
        """
        self.processed_count += len(items)
        LOGGER.info("Processed %d items in %s", len(items), self._name)
        return len(items)


def fetch_remote_data(settings: AppSettings) -> bool:
    """Perform an authenticated HTTP GET request using the configured settings.

    :param settings: Validated application settings.
    :return: ``True`` if the request succeeded, otherwise ``False``.
    """
    headers = {"Authorization": f"Bearer {settings.api_key}"}
    try:
        response = requests.get(
            settings.api_url,
            headers=headers,
            timeout=settings.timeout_seconds,
        )
        response.raise_for_status()
        LOGGER.info("HTTP request succeeded with status %d.", response.status_code)
        return True
    except requests.RequestException as exc:
        LOGGER.error("HTTP request failed: %s", exc)
        return False


def _configure_logging(log_file: Path | None = None) -> None:
    """Configure root logging for console and optional file output.

    :param log_file: Optional path to a UTF-8 log file.
    :return: None.
    """
    handlers: list[logging.Handler] = [logging.StreamHandler()]
    if log_file is not None:
        log_file.parent.mkdir(parents=True, exist_ok=True)
        handlers.append(logging.FileHandler(log_file, encoding="utf-8"))

    logging.basicConfig(
        level=logging.INFO,
        format=DEFAULT_LOG_FORMAT,
        handlers=handlers,
    )


def main() -> int:
    """Run the script entry point.

    :return: Process exit code (0 on success, 1 on failure).
    """
    _configure_logging()
    load_dotenv()

    try:
        settings = AppSettings.from_env()
    except ValueError as exc:
        LOGGER.error("Configuration error: %s", exc)
        return 1

    service = SampleService("ExampleService")
    LOGGER.info("Initialized service: %s", service.get_name())
    service.process_items([1, 2, 3])

    if not fetch_remote_data(settings):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
