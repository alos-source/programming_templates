"""Reference pattern for non-blocking background work in PySide6 (Qt 6).

Demonstrates QThread + QObject worker separation, progress signals,
cancellation via threading.Event, and double-click protection so the
UI thread is never blocked.
"""

from collections.abc import Callable
import logging
import threading
import time

from PySide6.QtCore import QObject, QThread, Signal, Slot

LOGGER = logging.getLogger(__name__)


class BackgroundWorker(QObject):
    """Worker object executed inside a dedicated QThread."""

    progress = Signal(int, str)
    finished = Signal(object)
    failed = Signal(str)
    cancelled = Signal()

    def __init__(
        self,
        task_fn: Callable[[Callable[[int, str], None], threading.Event], object],
        cancel_event: threading.Event,
    ) -> None:
        """Initialize the background worker.

        :param task_fn: Callable accepting ``(report_progress, cancel_event)`` and returning a result.
        :param cancel_event: Shared cancellation flag checked by the task.
        :return: None.
        """
        super().__init__()
        self._task_fn = task_fn
        self._cancel_event = cancel_event

    @Slot()
    def run(self) -> None:
        """Execute the configured task on the worker thread.

        :return: None.
        """
        try:
            result = self._task_fn(self._emit_progress, self._cancel_event)
            if self._cancel_event.is_set():
                self.cancelled.emit()
            else:
                self.finished.emit(result)
        except Exception as exc:  # noqa: BLE001 - thread boundary must emit failed so QThread always exits cleanly
            LOGGER.exception("Background task failed.")
            self.failed.emit(str(exc))

    def _emit_progress(self, percent: int, message: str) -> None:
        """Forward progress updates to the UI thread via Qt signal.

        :param percent: Completion percentage (0-100).
        :param message: Short human-readable status text.
        :return: None.
        """
        self.progress.emit(percent, message)


class WorkerController(QObject):
    """Lifecycle manager preventing concurrent runs and cleaning up QThreads."""

    def __init__(self, parent: QObject | None = None) -> None:
        """Initialize the worker controller.

        :param parent: Optional parent QObject.
        :return: None.
        """
        super().__init__(parent)
        self._thread: QThread | None = None
        self._worker: BackgroundWorker | None = None
        self._cancel_event: threading.Event | None = None

    @property
    def is_running(self) -> bool:
        """Return whether a background job is currently active.

        :return: ``True`` if a worker thread is running, otherwise ``False``.
        """
        return self._thread is not None and self._thread.isRunning()

    def start(
        self,
        task_fn: Callable[[Callable[[int, str], None], threading.Event], object],
        on_progress: Callable[[int, str], None],
        on_finished: Callable[[object], None],
        on_failed: Callable[[str], None],
        on_cancelled: Callable[[], None],
    ) -> bool:
        """Start a new background job if none is currently running.

        :param task_fn: Long-running callable executed off the UI thread.
        :param on_progress: Slot invoked on the UI thread with ``(percent, message)``.
        :param on_finished: Slot invoked on the UI thread with the result.
        :param on_failed: Slot invoked on the UI thread with the error message.
        :param on_cancelled: Slot invoked on the UI thread when cancelled.
        :return: ``True`` if started, ``False`` if another job is already active.
        """
        if self.is_running:
            LOGGER.warning("Ignoring start request while a background task is already running.")
            return False

        self._cancel_event = threading.Event()
        self._thread = QThread(self)
        self._worker = BackgroundWorker(task_fn, self._cancel_event)
        self._worker.moveToThread(self._thread)

        self._thread.started.connect(self._worker.run)
        self._worker.progress.connect(on_progress)
        self._worker.finished.connect(on_finished)
        self._worker.failed.connect(on_failed)
        self._worker.cancelled.connect(on_cancelled)

        self._worker.finished.connect(self._thread.quit)
        self._worker.failed.connect(self._thread.quit)
        self._worker.cancelled.connect(self._thread.quit)
        self._thread.finished.connect(self._cleanup)

        self._thread.start()
        return True

    def cancel(self) -> None:
        """Request cooperative cancellation of the active job.

        :return: None.
        """
        if self._cancel_event is not None:
            self._cancel_event.set()

    def _cleanup(self) -> None:
        """Release worker and thread references after the thread exits.

        :return: None.
        """
        if self._worker is not None:
            self._worker.deleteLater()
            self._worker = None
        if self._thread is not None:
            self._thread.deleteLater()
            self._thread = None
        self._cancel_event = None


def sample_long_task(
    report_progress: Callable[[int, str], None],
    cancel_event: threading.Event,
) -> str:
    """Example cooperative task suitable for WorkerController.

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
