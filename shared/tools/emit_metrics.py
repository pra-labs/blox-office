"""Non-intrusive JSONL telemetry emitter for Blox Studio / PS2 pipeline and IG API.

Appends low-cardinality, secret-free events to a local JSONL file. Never makes
blocking network calls and never accepts/logs raw tokens or script text.
"""
from __future__ import annotations

import json
import os
import time
from pathlib import Path
from typing import Any

DEFAULT_LOG_PATH = Path(os.environ.get("BLOX_METRICS_PATH", "shared/observability/metrics.jsonl"))
ALLOWED_KEYS = {
    "ts",
    "kind",
    "episode",
    "season",
    "backend",
    "stage",
    "duration_s",
    "lufs",
    "true_peak_dbtp",
    "status",
    "frames_cleaned_mb",
    "endpoint",
    "http_status",
    "poll_latency_s",
    "mode",
    "token_expiry_days",
}


def emit_event(kind: str, log_path: Path | None = None, **fields: Any) -> dict[str, Any]:
    """Append a single sanitized telemetry event to the local JSONL sink."""
    event: dict[str, Any] = {"ts": round(time.time(), 3), "kind": str(kind)}
    for k, v in fields.items():
        if k in ALLOWED_KEYS and v is not None:
            event[k] = v
    target = log_path or DEFAULT_LOG_PATH
    target.parent.mkdir(parents=True, exist_ok=True)
    with open(target, "a", encoding="utf-8") as fh:
        fh.write(json.dumps(event, separators=(",", ":")) + "\n")
    return event


def emit_render_stage(
    episode: str,
    season: str,
    backend: str,
    stage: str,
    duration_s: float,
    status: str = "ok",
    lufs: float | None = None,
    true_peak_dbtp: float | None = None,
    frames_cleaned_mb: float | None = None,
) -> dict[str, Any]:
    return emit_event(
        "pipeline_stage",
        episode=episode,
        season=season,
        backend=backend,
        stage=stage,
        duration_s=round(float(duration_s), 3),
        status=status,
        lufs=lufs,
        true_peak_dbtp=true_peak_dbtp,
        frames_cleaned_mb=frames_cleaned_mb,
    )


def emit_ig_api(
    endpoint: str,
    http_status: int,
    mode: str = "dry_run",
    poll_latency_s: float | None = None,
    token_expiry_days: float | None = None,
) -> dict[str, Any]:
    return emit_event(
        "ig_api_call",
        endpoint=endpoint,
        http_status=int(http_status),
        mode=mode,
        poll_latency_s=poll_latency_s,
        token_expiry_days=token_expiry_days,
    )
