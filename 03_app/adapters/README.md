# ERP-Adapter (Gerüste)

Referenz-Bruno: `ext-agi-library/tools/bruno/{lexoffice,sevdesk,hero,...}`

| Adapter | Basis-URL | Limit / Schutz |
|---------|-----------|----------------|
| Lexware Office | `https://api.lexware.io` | 2 req/s, 429 backoff, `X-Lxo-Signature` |
| sevdesk | `https://my.sevdesk.de/api/v1` | Entwurf Status 50, kein Überschreiben festgeschriebener Belege |
| DATEV | OAuth-Store, Mutex 15min/11h | Kein 24/7-Cron-Polling |
| HERO / Plancraft / UGL / GAEB | Webhook-Idempotenz, XXE, UGL 202-Byte-Regel | SHA-256 auf GAEB DA XML 3.3 |

Implementierung: Python-Module pro Mandant, keine Secrets in Git.