"""Typed configuration and Windows desktop persistence template.

Provides:
1. Centralized typed settings loaded from environment variables (for CLI/services).
2. Safe ``%LocalAppData%\\<AppName>\\`` config/log path resolution and corrupt-file
   recovery for Windows desktop applications (no .env required in install folder).
"""

from dataclasses import asdict, dataclass
import json
import logging
import os
from pathlib import Path

LOGGER = logging.getLogger(__name__)
DEFAULT_APP_NAME = "MyDesktopApp"
DEFAULT_LOG_LEVEL = "INFO"


@dataclass(frozen=True)
class ServiceSettings:
    """Typed environment-backed settings for CLI tools and services."""

    api_base_url: str
    log_level: str = DEFAULT_LOG_LEVEL
    timeout_seconds: float = 15.0

    @classmethod
    def from_env(cls) -> "ServiceSettings":
        """Load and validate settings from environment variables.

        :return: Validated ``ServiceSettings`` instance.
        :raises ValueError: If required environment variables are missing or invalid.
        """
        api_base_url = os.environ.get("APP_API_BASE_URL", "").strip()
        if not api_base_url:
            raise ValueError("Missing required environment variable: APP_API_BASE_URL")

        raw_timeout = os.environ.get("APP_TIMEOUT_SECONDS", "15.0")
        try:
            timeout_seconds = float(raw_timeout)
        except ValueError as exc:
            raise ValueError(f"Invalid APP_TIMEOUT_SECONDS value: {raw_timeout!r}") from exc

        log_level = os.environ.get("APP_LOG_LEVEL", DEFAULT_LOG_LEVEL).strip().upper()
        return cls(
            api_base_url=api_base_url,
            log_level=log_level,
            timeout_seconds=timeout_seconds,
        )


@dataclass
class DesktopUserConfig:
    """Non-secret user preferences persisted under %LocalAppData%\\<AppName>\\."""

    window_width: int = 1280
    window_height: int = 800
    last_directory: str = ""
    active_profile: str = "default"


def get_app_data_dir(app_name: str = DEFAULT_APP_NAME) -> Path:
    """Resolve the per-user Windows LocalAppData directory for the application.

    :param app_name: Application folder name under ``%LocalAppData%``.
    :return: Path to ``%LocalAppData%\\<app_name>``.
    """
    local_app_data = os.environ.get("LOCALAPPDATA")
    base_dir = Path(local_app_data) if local_app_data else Path.home() / "AppData" / "Local"
    return base_dir / app_name


def load_desktop_config(config_path: Path) -> DesktopUserConfig:
    """Load desktop user config with corrupt-file backup and default fallback.

    :param config_path: Path to the JSON configuration file.
    :return: Loaded ``DesktopUserConfig`` or defaults if missing/corrupt.
    """
    if not config_path.is_file():
        return DesktopUserConfig()

    try:
        raw_data = json.loads(config_path.read_text(encoding="utf-8"))
        if not isinstance(raw_data, dict):
            raise ValueError("Configuration root must be a JSON object.")
        return DesktopUserConfig(
            window_width=int(raw_data.get("window_width", 1280)),
            window_height=int(raw_data.get("window_height", 800)),
            last_directory=str(raw_data.get("last_directory", "")),
            active_profile=str(raw_data.get("active_profile", "default")),
        )
    except (OSError, ValueError, TypeError, json.JSONDecodeError) as exc:
        corrupt_backup = config_path.with_suffix(config_path.suffix + ".corrupt")
        LOGGER.warning("Config %s is corrupt (%s); backing up to %s.", config_path, exc, corrupt_backup)
        try:
            config_path.replace(corrupt_backup)
        except OSError as backup_exc:
            LOGGER.warning("Could not back up corrupt config %s: %s", config_path, backup_exc)
        return DesktopUserConfig()


def save_desktop_config(config_path: Path, config: DesktopUserConfig) -> None:
    """Persist desktop user config atomically as UTF-8 JSON.

    :param config_path: Destination JSON file path.
    :param config: Configuration dataclass to serialize.
    :return: None.
    """
    config_path.parent.mkdir(parents=True, exist_ok=True)
    temp_path = config_path.with_suffix(config_path.suffix + ".tmp")
    temp_path.write_text(json.dumps(asdict(config), indent=2), encoding="utf-8")
    temp_path.replace(config_path)
