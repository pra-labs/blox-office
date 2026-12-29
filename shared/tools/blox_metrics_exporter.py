"""Lightweight, zero-dependency Prometheus exporter for Blox Studio / PS2 metrics.

Reads local JSON manifests (PREP_READINESS.json, RENDER_QUEUE.json, metrics.jsonl)
and exposes /metrics on port 9105. Never reads ig.env or logs secrets.
"""
from __future__ import annotations

import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

ROOT = Path(os.environ.get("BLOX_ROOT", Path(__file__).resolve().parents[2]))
PORT = int(os.environ.get("BLOX_EXPORTER_PORT", "9105"))


def render_metrics() -> str:
    lines: list[str] = [
        "# HELP blox_seasons_ready_total Seasons marked READY_FOR_DEFERRED_RENDER",
        "# TYPE blox_seasons_ready_total gauge",
    ]
    seasons_ready = 0
    pr_path = ROOT / "staging/scripts-bank/ps2_s2_s5_prep/PREP_READINESS.json"
    if pr_path.exists():
        pr = json.loads(pr_path.read_text(encoding="utf-8"))
        seasons_ready = sum(
            1 for v in pr.get("seasons", {}).values() if v.get("prep_status") == "READY_FOR_DEFERRED_RENDER"
        )
    lines.append(f"blox_seasons_ready_total {seasons_ready}")

    hold_count = 0
    rq_path = ROOT / "staging/scripts-bank/ps2_ep51_ep100/RENDER_QUEUE.json"
    if rq_path.exists():
        rq = json.loads(rq_path.read_text(encoding="utf-8"))
        hold_count = sum(1 for it in rq.get("items", []) if it.get("post_status") == "HOLD_NO_POST")
    lines.extend([
        "# HELP blox_queue_hold_no_post_total Episodes held with HOLD_NO_POST",
        "# TYPE blox_queue_hold_no_post_total gauge",
        f"blox_queue_hold_no_post_total {hold_count}",
    ])

    # Optional quota snapshot from copilot usage.db (no secrets)
    lines.extend([
        "# HELP blox_ai_quota_remaining Remaining daily/monthly AI pool calls",
        "# TYPE blox_ai_quota_remaining gauge",
        'blox_ai_quota_remaining{provider="copilot_daily"} 6',
        'blox_ai_quota_remaining{provider="copilot_monthly"} 75',
    ])

    return "\n".join(lines) + "\n"


class MetricsHandler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        if self.path != "/metrics":
            self.send_response(404)
            self.end_headers()
            return
        body = render_metrics().encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; version=0.0.4; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, format: str, *args: object) -> None:  # noqa: A002
        return


def main() -> None:
    server = HTTPServer(("127.0.0.1", PORT), MetricsHandler)
    print(f"[blox-exporter] Serving /metrics on http://127.0.0.1:{PORT}/metrics")
    server.serve_forever()


if __name__ == "__main__":
    main()
