import json
import os
import time


DEFAULT_LOG_PATH = "logs/bandwidth_estimator_probe.log"
DEFAULT_BANDWIDTH_BPS = 300000


def _read_log_path():
    return os.environ.get("BANDWIDTH_ESTIMATOR_LOG_PATH", DEFAULT_LOG_PATH)


def _read_bandwidth_bps():
    raw_value = os.environ.get("BANDWIDTH_ESTIMATOR_BPS")
    if not raw_value:
        return DEFAULT_BANDWIDTH_BPS
    try:
        bandwidth_bps = int(raw_value)
    except ValueError:
        _write_probe(
            "invalid_bandwidth_env",
            {"raw_value": raw_value, "fallback_bandwidth": DEFAULT_BANDWIDTH_BPS},
        )
        return DEFAULT_BANDWIDTH_BPS
    if bandwidth_bps <= 0:
        _write_probe(
            "invalid_bandwidth_env",
            {"raw_value": raw_value, "fallback_bandwidth": DEFAULT_BANDWIDTH_BPS},
        )
        return DEFAULT_BANDWIDTH_BPS
    return bandwidth_bps


def _write_probe(event, payload=None):
    log_path = _read_log_path()
    with open(log_path, "a", encoding="utf-8") as log_file:
        record = {
            "time": time.time(),
            "event": event,
            "payload": payload,
        }
        log_file.write(json.dumps(record, ensure_ascii=False) + "\n")


class Estimator(object):
    def __init__(self):
        self.bandwidth_bps = _read_bandwidth_bps()
        _write_probe("init", {"bandwidth": self.bandwidth_bps})

    def report_states(self, stats: dict):
        _write_probe("report_states", stats)

    def get_estimated_bandwidth(self) -> int:
        _write_probe("get_estimated_bandwidth", {"bandwidth": self.bandwidth_bps})
        return self.bandwidth_bps
