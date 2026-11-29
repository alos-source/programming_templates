"""Starter pytest conftest.py template with isolation fixtures.

Ensures unit tests never touch real user profile folders (%LocalAppData%),
never leak environment variables between tests, and remain deterministic.
"""

from pathlib import Path

import pytest


@pytest.fixture
def isolated_app_data(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> Path:
    """Redirect LOCALAPPDATA and APPDATA to a temporary directory for the test.

    :param tmp_path: Pytest-managed temporary directory.
    :param monkeypatch: Pytest monkeypatch fixture.
    :return: Isolated LocalAppData directory path.
    """
    local_app_data = tmp_path / "LocalAppData"
    roaming_app_data = tmp_path / "RoamingAppData"
    local_app_data.mkdir(parents=True, exist_ok=True)
    roaming_app_data.mkdir(parents=True, exist_ok=True)

    monkeypatch.setenv("LOCALAPPDATA", str(local_app_data))
    monkeypatch.setenv("APPDATA", str(roaming_app_data))
    return local_app_data


@pytest.fixture
def clean_app_env(monkeypatch: pytest.MonkeyPatch) -> None:
    """Clear application-specific environment variables before a test runs.

    :param monkeypatch: Pytest monkeypatch fixture.
    :return: None.
    """
    for env_name in ("APP_API_BASE_URL", "APP_LOG_LEVEL", "APP_TIMEOUT_SECONDS"):
        monkeypatch.delenv(env_name, raising=False)
