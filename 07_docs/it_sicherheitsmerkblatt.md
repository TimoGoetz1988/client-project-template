# IT-Sicherheitsmerkblatt (NIS2-Lieferkette, Vorlage)

- Secrets: ausschließlich `op://Malt-Prod-KMU/...`
- Edge: Cloudflare WAF + Tunnel; HITL über Access auf `hitl.kunde.de`
- Webhooks: HMAC-SHA256, 60s Fenster, preflight-guard vor n8n
- mTLS Enterprise: Client-Cert-Header vor RFC-9440 entfernen (Transform Rules dokumentieren)