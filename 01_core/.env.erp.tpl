# ERP/API — nur op:// (Vault Malt-Prod-KMU). Mit Core kombinieren:
# op run --env-file=01_core/.env.tpl --env-file=01_core/.env.erp.tpl -- …
MALT_TENANT_ID=kmu_pilot_lab
LEXWARE_API_TOKEN=op://Malt-Prod-KMU/Lexware-Office-XL/password
LEXOFFICE_API_TOKEN=op://Malt-Prod-KMU/Lexware-Office-XL/password
LEXWARE_WEBHOOK_SECRET=op://Malt-Prod-KMU/Lexware-Office-XL/webhook_secret
SEVDESK_API_TOKEN=op://Malt-Prod-KMU/Sevdesk-API/password
HERO_API_TOKEN=op://Malt-Prod-KMU/HERO-OS-GraphQL/password
PDS_SHK_API_TOKEN=op://Malt-Prod-KMU/PDS-SHK-Sandbox/password
ORDERBIRD_API_TOKEN=op://Malt-Prod-KMU/Orderbird-Partner/password