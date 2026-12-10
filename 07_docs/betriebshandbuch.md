# Betriebshandbuch (Vorlage)

- Stack starten: `08_ops/bootstrap.sh` mit `op run` und `01_core/.env.tpl`
- Kanon EXT_AGI: nur Pfade unter `/Volumes/EXT_AGI`, keine Legacy-`AI_WORKSPACE`-Aliase
- `WEBHOOK_URL` muss produktive HTTPS-Subdomain sein (nicht `localhost:5678`)
- Logs: `docker compose -f 01_core/docker-compose.yml logs -f preflight-guard n8n`