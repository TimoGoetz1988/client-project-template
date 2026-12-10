# Malt-Pakete 01–05 — Aufgabenmatrix

Stand: 2026-12-10 · Runner: `malt-run` ([malt-workflows-boilerplate](file:///Volumes/EXT_AGI/06_automation/malt-workflows-boilerplate))

| ID | Aufgabe | Manifest (`manifests/`) | n8n (`n8n/`) | Trigger | 1Password |
|----|---------|-------------------------|--------------|---------|-----------|
| 01 | XRechnung/ZUGFeRD prüfen, Quarantäne | `01_erechnung_validator_quarantaene.json` | `MALT_01_erechnung_validator_v1.json` | Webhook + Manuell | Preflight, Postgres, n8n |
| 02 | Branchen-Sync → Lexware/sevdesk **Entwurf** | `02_buchhaltung_branchen_sync.json` | `MALT_02_buchhaltung_sync_v1.json` | Cron | ERP-Items (`.env.erp.tpl`) |
| 03 | Rechnung/Bestellung/Lieferschein | `03_rechnungs_freigabe_abgleich.json` | `MALT_03_freigabe_abgleich_v1.json` | Webhook | wie 02 |
| 04 | Skonto/Mahn, Reklamationssperre | `04_mahnwesen_skonto_guard.json` | `MALT_04_mahnwesen_v1.json` | Cron | ERP |
| 05 | Audit, Secrets, Bruno-Watcher | `05_audit_compliance_bruno_watcher.json` | `MALT_05_audit_bruno_v1.json` | Cron + Manuell | Core + Bruno via `op run` |

## Ergebnisstatus (Runner)

`DRAFT_ONLY` · `APPROVAL_REQUIRED` · `QUARANTINE` · `SAFE_MODE_BLOCKED` · `IDEMPOTENT_SKIP` · `HEALTHY_OK`

Kein Status löst Zahlung oder Festschreibung automatisch aus.

## Ordner

- `manifests/` — Python-Paket-JSON (kein n8n-Import)
- `n8n/` — echte n8n-Exports (`nodes`-Array)