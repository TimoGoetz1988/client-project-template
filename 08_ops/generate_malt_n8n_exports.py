#!/usr/bin/env python3
"""Erzeugt 5 minimale n8n-Exports für Mandanten-Lab."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "02_workflows" / "n8n"

WORKFLOW_IDS = {
    "01": "mAlt01ErechnungV",
    "02": "mAlt02BuchhaltS",
    "03": "mAlt03FreigabeA",
    "04": "mAlt04Mahnwesen",
    "05": "mAlt05AuditBrun",
}

SPECS = [
    ("MALT_01_erechnung_validator_v1.json", "01", "E-Rechnung Validator", "01_erechnung_validator_quarantaene.json", True),
    ("MALT_02_buchhaltung_sync_v1.json", "02", "Buchhaltung Branchen-Sync", "02_buchhaltung_branchen_sync.json", False),
    ("MALT_03_freigabe_abgleich_v1.json", "03", "Rechnungs-Freigabe Abgleich", "03_rechnungs_freigabe_abgleich.json", False),
    ("MALT_04_mahnwesen_v1.json", "04", "Mahnwesen Skonto Guard", "04_mahnwesen_skonto_guard.json", False),
    ("MALT_05_audit_bruno_v1.json", "05", "Audit Bruno Watcher", "05_audit_compliance_bruno_watcher.json", False),
]


def http_run_node(nid: str, manifest: str, y: int) -> dict:
    return {
        "parameters": {
            "method": "POST",
            "url": "http://malt-trigger:8093/run",
            "sendBody": True,
            "specifyBody": "json",
            "jsonBody": json.dumps(
                {"manifest": manifest, "input_relpath": "sample_input.json"},
            ),
        },
        "id": nid,
        "name": "POST malt-trigger",
        "type": "n8n-nodes-base.httpRequest",
        "typeVersion": 4.2,
        "position": [480, y],
    }


def sticky(num: str, title: str, y: int) -> dict:
    return {
        "parameters": {
            "content": f"## MALT {num} — {title}\nAufgabe: siehe PAKETE_AUFGABEN.md\nSecrets: op://Malt-Prod-KMU\nRunner: malt-run via malt-trigger",
            "width": 420,
            "height": 200,
        },
        "id": f"sticky-{num}",
        "name": "Sticky",
        "type": "n8n-nodes-base.stickyNote",
        "typeVersion": 1,
        "position": [80, y - 80],
    }


def build(filename: str, num: str, title: str, manifest: str, with_webhook: bool) -> None:
    y = int(num) * 120
    nodes = [
        sticky(num, title, y),
        {
            "parameters": {},
            "id": f"manual-{num}",
            "name": "Manuell",
            "type": "n8n-nodes-base.manualTrigger",
            "typeVersion": 1,
            "position": [240, y],
        },
        http_run_node(f"http-{num}", manifest, y),
    ]
    connections = {
        "Manuell": {"main": [[{"node": "POST malt-trigger", "type": "main", "index": 0}]]},
    }
    if with_webhook:
        nodes.insert(
            2,
            {
                "parameters": {"path": f"malt-{num}", "httpMethod": "POST"},
                "id": f"wh-{num}",
                "name": "Webhook",
                "type": "n8n-nodes-base.webhook",
                "typeVersion": 2,
                "position": [240, y + 100],
                "webhookId": f"malt-pkg-{num}",
            },
        )
        connections["Webhook"] = {
            "main": [[{"node": "POST malt-trigger", "type": "main", "index": 0}]],
        }
    if not with_webhook and num != "05":
        nodes.append(
            {
                "parameters": {
                    "rule": {"interval": [{"field": "days", "triggerAtHour": 7}]},
                },
                "id": f"cron-{num}",
                "name": "Schedule",
                "type": "n8n-nodes-base.scheduleTrigger",
                "typeVersion": 1.2,
                "position": [240, y + 80],
            },
        )
        connections["Schedule"] = {
            "main": [[{"node": "POST malt-trigger", "type": "main", "index": 0}]],
        }
    if num == "05":
        nodes.append(
            {
                "parameters": {
                    "rule": {"interval": [{"field": "weeks", "triggerAtDay": [1], "triggerAtHour": 6}]},
                },
                "id": "cron-05",
                "name": "Schedule Weekly",
                "type": "n8n-nodes-base.scheduleTrigger",
                "typeVersion": 1.2,
                "position": [240, y + 80],
            },
        )
        connections["Schedule Weekly"] = {
            "main": [[{"node": "POST malt-trigger", "type": "main", "index": 0}]],
        }

    doc = {
        "id": WORKFLOW_IDS[num],
        "name": f"[MALT] {num} {title}",
        "nodes": nodes,
        "connections": connections,
        "settings": {"executionTimeout": 600},
        "active": False,
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / filename).write_text(json.dumps(doc, indent=2), encoding="utf-8")


def main() -> None:
    for spec in SPECS:
        build(*spec)
    print(f"Wrote {len(SPECS)} workflows to {OUT}")


if __name__ == "__main__":
    main()