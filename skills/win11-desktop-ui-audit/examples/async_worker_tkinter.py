"""Reference pattern for non-blocking background work in Tkinter / ttk.

Demonstrates a daemon threading.Thread with cooperative cancellation,
double-click protection, and marshalling all UI updates back onto the
main thread via ``root.after(0, ...)``.
"""

from collections.abc import Callable
import logging
import threading
import time
import tkinter as tk

LOGGER = logging.getLogger(__name__)


class TkAsyncRunner:
    """Manage a single background thread and marshal callbacks to the Tk main loop."""

    def __init__(self, root: tk.Misc) -> None:
        """Initialize the Tkinter async runner.

        :param root: Root Tk window or widget providing ``after()``.
        :return: None.
        """
        self._root = root
        self._thread: threading.Thread | None = None
        self._cancel_event: threading.Event | None = None

    @property
    def is_running(self) -> bool:
        """Return whether a background thread is currently alive.

        :return: ``True`` if a task is running, otherwise ``False``.
        """
        return self._thread is not None and self._thread.is_alive()

    def start(
        self,
        task_fn: Callable[[Callable[[int, str], None], threading.Event], object],
        on_progress: Callable[[int, str], None],
        on_finished: Callable[[object], None],
        on_failed: Callable[[str], None],
        on_cancelled: Callable[[], None],
    ) -> bool:
        """Start a background task if none is active.

        :param task_fn: Callable receiving ``(report_progress, cancel_event)``.
        :param on_progress: Callback invoked on the Tk UI thread with ``(percent, message)``.
        :param on_finished: Callback invoked on the Tk UI thread with the task result.
        :param on_failed: Callback invoked on the Tk UI thread with the error message.
        :param on_cancelled: Callback invoked on the Tk UI thread when cancelled.
        :return: ``True`` if started, ``False`` if a task is already running.
        """
        if self.is_running:
            LOGGER.warning("Ignoring start request while a background task is already running.")
            return False

        cancel_event = threading.Event()
        self._cancel_event = cancel_event

        def _report_progress(percent: int, message: str) -> None:
            self._schedule_ui(lambda: on_progress(percent, message))

        def _worker() -> None:
            try:
                result = task_fn(_report_progress, cancel_event)
                if cancel_event.is_set():
                    self._schedule_ui(on_cancelled)
                else:
                    self._schedule_ui(lambda: on_finished(result))
            except Exception as exc:  # noqa: BLE001 - thread boundary must always notify UI so it recovers cleanly
                LOGGER.exception("Tkinter background task failed.")
                error_text = str(exc)
                self._schedule_ui(lambda: on_failed(error_text))

        self._thread = threading.Thread(target=_worker, name="tk-bg-worker", daemon=True)
        self._thread.start()
        return True

    def cancel(self) -> None:
        """Request cooperative cancellation of the running task.

        :return: None.
        """
        if self._cancel_event is not None:
            self._cancel_event.set()

    def _schedule_ui(self, callback: Callable[[], None]) -> None:
        """Safely marshal a callback onto the Tk UI thread.

        :param callback: Zero-argument UI update callable.
        :return: None.
        """
        try:
            self._root.after(0, callback)
        except tk.TclError:
            LOGGER.debug("Skipping UI callback because the Tk root is already closed.")


def sample_long_task(
    report_progress: Callable[[int, str], None],
    cancel_event: threading.Event,
) -> str:
    """Example cooperative task suitable for TkAsyncRunner.

    :param report_progress: Callback receiving ``(percent, message)``.
    :param cancel_event: Cancellation event checked between steps.
    :return: Completion summary string.
    """
    total_steps = 5
    for step in range(1, total_steps + 1):
        if cancel_event.is_set():
            return "cancelled"
        report_progress(int(step * 100 / total_steps), f"Step {step}/{total_steps}")
        time.sleep(0.2)
    return "completed"
