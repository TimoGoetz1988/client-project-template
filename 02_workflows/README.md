# n8n-Workflow-Exporte (Paket 01–05)

Manifeste (Python-Runner, **kein** n8n-JSON): `manifests/0[1-5]_*.json` — via `08_ops/import_n8n_workflows.sh` synchronisiert.

Echte n8n-Exports (`nodes`-Array) direkt in `02_workflows/` legen, dann:

Import:

```bash
docker exec -it <n8n> n8n import:workflow --input=/import/workflows/01_erechnung_validator_quarantaene.json
docker exec -it <n8n> n8n publish:workflow --id=<ID>
```

Keine `DATA_*` / Pain-Radar-Flows aus `06_automation/n8n/workflows`.