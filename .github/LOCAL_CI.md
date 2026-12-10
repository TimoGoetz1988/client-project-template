# CI ohne GitHub Actions

Dieses Repo nutzt **keine** GitHub Actions (Free-Tier / kein Actions-Kontingent).

**Lokaler Proof (kanonisch):**

```bash
cd /Volumes/EXT_AGI/06_automation/client-project-template
./08_ops/ci/run_bruno_resilience_local.sh
```

**Lint + Sammellauf:**

```bash
/Volumes/EXT_AGI/08_ops/ci/github_lint_and_check.sh --repo client-project-template
/Volumes/EXT_AGI/08_ops/ci/run_malt_showcase_local.sh
```

Siehe auch `GITHUB.md` und `/Volumes/EXT_AGI/08_ops/LOCAL_CI.md`.