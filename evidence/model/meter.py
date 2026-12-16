"""Tells whoever waits how far the comparison has got."""

import os
import threading
import time


class Meter:
    """Says nothing: for a run nobody watches."""

    def begin(self, total: int) -> None:
        """A stage with so many programs begins."""

    def add(self, count: int) -> None:
        """So many programs more are done."""


class FileMeter(Meter):
    """Writes "<done> <total>" into the file that TZ_PROGRESS names, over all the stages."""

    def __init__(self, total: int) -> None:
        self.path = os.environ.get("TZ_PROGRESS", "")
        self.total = total
        self.done = 0
        self.written = 0.0
        self.lock = threading.Lock()

    def add(self, count: int) -> None:
        with self.lock:
            self.done = min(self.done + count, self.total)
            now = time.time()
            if not self.path or (now - self.written < 0.2 and self.done < self.total):
                return
            self.written = now
            try:
                with open(self.path, "w", encoding="utf-8") as out:
                    out.write(f"{self.done} {self.total}")
            except OSError:
                pass
