# 02_workflows

| Ordner | Inhalt |
|--------|--------|
| [`PAKETE_AUFGABEN.md`](PAKETE_AUFGABEN.md) | Kanon: Aufgabe je Paket 01–05 |
| `manifests/` | `malt-run`-Manifeste (sync via `08_ops/import_n8n_workflows.sh`) |
| `n8n/` | n8n-Export-JSON mit `"nodes"` |

Import & Publish:

```bash
# Stack core + n8n läuft
/Volumes/EXT_AGI/06_automation/client-project-template/08_ops/import_n8n_workflows.sh
```

Manuell:

```bash
docker exec ext-agi-mandant-n8n-1 n8n import:workflow --input=/import/workflows/n8n/MALT_01_erechnung_validator_v1.json
```

Keine `DATA_*` / Pain-Radar-Flows aus `06_automation/n8n/workflows`.