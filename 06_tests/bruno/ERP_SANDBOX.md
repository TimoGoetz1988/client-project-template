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
./run_bruno_erp_sandbox.sh
```

Voraussetzung: `op` angemeldet, Vault **Malt-Prod-KMU**, Items aus `provision_malt_prod_kmu_vault.sh`. Erwartung im Sandbox-Modus: **401/403** ohne Live-Mandant ist akzeptabel (Connectivity + Auth-Header).

Preflight (Guard) bleibt unter `06_tests/bruno/` mit `./run_bruno_ci.sh` und `.env.lab.tpl`.