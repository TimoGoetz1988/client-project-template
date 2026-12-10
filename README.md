# client-project-template

**Geschäftsproblem:** Jeder neue KI-/Automatisierungs-Mandant startet sonst mit eigenem Ordner-Chaos, undurchsichtigen Secrets und ohne reproduzierbare Tests — das verzögert Go-Live und gefährdet Compliance.

**Lösung:** Ein **nummeriertes Mandanten-Chassis** (`01_core`–`08_ops`) mit Docker-Compose, n8n-Exports, Bruno-Collections, 1Password-Schema und Workflow-Runner — 1:1 kompatibel mit der EXT_AGI-Referenzarchitektur, aber als eigenständiges Git-Repo klonbar.

## Architektur (Kurz)

```mermaid
flowchart LR
  subgraph ingress [Ingress]
    N8N[n8n Webhooks]
    Mail[E-Mail / Scan]
  end
  subgraph guard [Deterministische Gates]
    PF[preflight-guard]
    BR[Bruno Local-CI]
  end
  subgraph data [Daten]
    PG[(PostgreSQL pain_radar)]
    OP[1Password Environments]
  end
  N8N --> PF --> PG
  Mail --> N8N
  BR --> PG
  OP --> PF
```

## DSGVO / GoBD · Zeit & Kosten

- **DSGVO:** Secrets nur via `op://`-Referenzen; keine Klartext-Credentials im Repo; PII-Gates dokumentiert in `08_ops/`.
- **GoBD:** Draft-only-Dokumente und SQL-Lineage (`ops.document_drafts`, Human-in-the-Loop) vor externem Versand.
- **Nutzen:** Mandanten-Onboarding typischerweise **Tage statt Wochen**; gleiche Paket-Matrix (`PAKETE_AUFGABEN.md`) für wiederholbare Malt-KMU-Projekte.

## Working Copy

`/Volumes/EXT_AGI/06_automation/client-project-template`

## Nachbarn

| Repo | Rolle |
| --- | --- |
| [preflight-guard](https://github.com/TimoGoetz1988/preflight-guard) | HMAC/Sanitizer vor n8n |
| [malt-kmu-workflows](https://github.com/TimoGoetz1988/malt-kmu-workflows) | n8n-JSON-Pakete |
| [ext-agi-library](https://github.com/TimoGoetz1988/ext-agi-library) (private) | Bruno & Tooling-Spiegel |

## Schnellstart

```bash
git clone https://github.com/TimoGoetz1988/client-project-template.git
cd client-project-template
# Secrets: 01_core/.env.tpl + op run (siehe 07_docs/)
./08_ops/ci/run_bruno_resilience_local.sh
```

Mandanten-Lab (optional): `08_ops/run_malt_package.sh` — siehe `07_docs/` und `PAKETE_AUFGABEN.md`.

## Qualitätssicherung (ohne GitHub Actions)

```bash
./08_ops/ci/run_bruno_resilience_local.sh
/Volumes/EXT_AGI/08_ops/ci/github_lint_and_check.sh --repo client-project-template
```

Gesamt-Showcase: `/Volumes/EXT_AGI/08_ops/ci/run_malt_showcase_local.sh`

## Lizenz

MIT — siehe [LICENSE](LICENSE). Demo-Artefakte ohne Kundendaten.