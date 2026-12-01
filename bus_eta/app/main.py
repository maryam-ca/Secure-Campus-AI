"""
SecureCampus Bus ETA job. Runs standalone:

    python -m app.main

or via Docker (see ../Dockerfile / ../docker-compose.yml). Polls the
single campus bus's live location every POLL_INTERVAL_SECONDS and sends
the ~30-seconds-away notification to each affected student, once per
trip (see app/service.py for the dedup logic).
"""

from __future__ import annotations

import logging
import socket
import sys
import time

from app.config import settings
from app.service import run_once

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
log = logging.getLogger("bus_eta.main")


# Held open while the job runs, so a second copy on the same PC cannot start
# (two copies can send the same student the same alert twice).
INSTANCE_PORT = 8765


def acquire_single_instance(port: int = INSTANCE_PORT) -> socket.socket | None:
    """The lock socket, or None when another copy already holds it."""
    lock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    try:
        lock.bind(("127.0.0.1", port))
        lock.listen(1)
    except OSError:
        lock.close()
        return None
    return lock


def main() -> None:
    lock = acquire_single_instance()
    if lock is None:
        log.error("bus_eta is already running (port %s is taken) - not starting a second copy", INSTANCE_PORT)
        sys.exit(1)
    log.info("bus_eta starting - bus_id=%s poll_interval=%ss alert=%smin",
              settings.BUS_ID, settings.POLL_INTERVAL_SECONDS, settings.ALERT_THRESHOLD_MINUTES)
    while True:
        try:
            run_once()
        except Exception:
            log.exception("bus_eta cycle failed - will retry next interval")
        time.sleep(settings.POLL_INTERVAL_SECONDS)


if __name__ == "__main__":
    main()
