# Bruno ERP-Sandbox (Malt-Prod-KMU)

Referenz-Collections liegen in der Library (nicht dupliziert):

- `ext-agi-library/tools/bruno/lexoffice`
- `ext-agi-library/tools/bruno/sevdesk`
- `ext-agi-library/tools/bruno/hero`
- `ext-agi-library/tools/bruno/pds-shk`
- `ext-agi-library/tools/bruno/orderbird`

## Ausführung

```bash
cd 08_ops
./run_bruno_erp_sandbox.sh          # nur ERP
./run_bruno_resilient.sh            # Preflight + ERP, Retries + Fallback
BRUNO_MAX_ATTEMPTS=5 ./run_bruno_resilient.sh
```

**Bekannte Stolpersteine:** Lexoffice-Bruno nutzt `LEXOFFICE_API_TOKEN` (in `.env.erp.tpl` gespiegelt). Hero hat bewusst keine `.bru`-Requests — Klassifikator `no_requests_expected` oder HTTP-Fallback (GraphQL-POST).

**CI:** `.github/workflows/bruno-resilience.yml` — Job `fallback-smoke` ohne Secrets; `live-op` per `workflow_dispatch` mit `OP_SERVICE_ACCOUNT_TOKEN`.

Voraussetzung: `op` angemeldet, Vault **Malt-Prod-KMU**, Items aus `provision_malt_prod_kmu_vault.sh`. Erwartung im Sandbox-Modus: **401/403** ohne Live-Mandant ist akzeptabel (Connectivity + Auth-Header).

Preflight (Guard) bleibt unter `06_tests/bruno/` mit `./run_bruno_ci.sh` und `.env.lab.tpl`.