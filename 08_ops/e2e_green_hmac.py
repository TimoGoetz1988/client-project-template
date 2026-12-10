#!/usr/bin/env python3
"""STEP-33 Green Path — HMAC gegen laufenden Guard (deterministischer Body)."""
from __future__ import annotations

import hashlib
import hmac
import json
import os
import sys
import time
import urllib.error
import urllib.request

BASE = os.environ.get("GUARD_BASE_URL", "http://127.0.0.1:8088")


def main() -> int:
    secret = os.environ.get("HMAC_SHARED_SECRET", "").encode()
    if not secret:
        print("HMAC_SHARED_SECRET fehlt", file=sys.stderr)
        return 2
    body = {
        "invoice_number": "RE-2026-TEST-01",
        "issue_date": "2026-12-10",
        "currency": "EUR",
        "profile": "EN16931",
        "document_type_code": "380",
        "supplier_iban": "DE89370400440532013000",
        "net_amount": "100.00",
        "tax_amount": "19.00",
        "gross_amount": "119.00",
        "line_items": [
            {
                "quantity": "1",
                "unit_price_net": "100.00",
                "net_amount": "100.00",
                "tax_amount": "19.00",
                "unit_code": "C62",
            }
        ],
    }
    raw = json.dumps(body).encode()
    ts = str(int(time.time()))
    sig = hmac.new(secret, f"{ts}.".encode() + raw, hashlib.sha256).hexdigest()
    req = urllib.request.Request(
        f"{BASE}/validate",
        data=raw,
        method="POST",
        headers={
            "Content-Type": "application/json",
            "X-Timestamp": ts,
            "X-Signature-256": sig,
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = resp.read().decode()
            print(resp.status, data)
            return 0 if '"VERIFIED"' in data else 1
    except urllib.error.HTTPError as exc:
        print(exc.code, exc.read().decode(), file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())