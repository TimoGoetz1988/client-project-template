"""Lab: HTTP → malt-run (subprocess run_malt_package.sh)."""
from __future__ import annotations

import os
import re
import subprocess
from pathlib import Path

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

ROOT = Path(os.environ.get("MANDANT_ROOT", "/mandant"))
SCRIPT = ROOT / "08_ops" / "run_malt_package.sh"
INBOX = ROOT / "04_data" / "malt-runner" / "inbox"
MANIFEST_RE = re.compile(r"^0[1-5]_[a-z0-9_]+\.json$")

app = FastAPI(title="malt-trigger", version="0.1.0")


class RunRequest(BaseModel):
    manifest: str = Field(examples=["01_erechnung_validator_quarantaene.json"])
    input_relpath: str = Field(
        description="Pfad relativ zu malt-runner/inbox oder absolut unter inbox",
        examples=["sample_input.json"],
    )


@app.get("/health/live")
def health_live() -> dict[str, str]:
    return {"status": "alive"}


@app.post("/run")
def run_package(body: RunRequest) -> dict[str, object]:
    if not MANIFEST_RE.match(body.manifest):
        raise HTTPException(422, detail="MANIFEST_POLICY")
    INBOX.mkdir(parents=True, exist_ok=True)
    raw = body.input_relpath.strip()
    if raw.startswith("/"):
        inp = Path(raw)
    else:
        inp = (INBOX / raw).resolve()
    if not str(inp).startswith(str(INBOX.resolve())):
        raise HTTPException(422, detail="PATH_POLICY")
    if not inp.is_file():
        raise HTTPException(404, detail="INPUT_NOT_FOUND")
    if not SCRIPT.is_file():
        raise HTTPException(503, detail="RUNNER_SCRIPT_MISSING")
    env = os.environ.copy()
    env["MALT_SKIP_OP"] = "1"
    env["MALT_USE_PILOT_VAULT"] = os.environ.get("MALT_USE_PILOT_VAULT", "0")
    env["PATH"] = "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
    proc = subprocess.run(
        ["/bin/bash", str(SCRIPT), body.manifest, inp.name],
        capture_output=True,
        text=True,
        env=env,
        timeout=int(os.environ.get("MALT_RUN_TIMEOUT", "300")),
    )
    return {
        "exit_code": proc.returncode,
        "stdout_tail": proc.stdout[-4000:],
        "stderr_tail": proc.stderr[-2000:],
    }