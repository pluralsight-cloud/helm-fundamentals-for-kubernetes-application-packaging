# Incident tracker: end-state Helm chart 

```
helm/
├── incident-tracker/              # the parent chart (what you package and push)
│   ├── Chart.yaml                 # 3.1 metadata, 3.4 dependencies (version 0.2.0)
│   ├── Chart.lock                 # 3.4 created by `helm dependency update`
│   ├── .helmignore                # 4.1
│   ├── values.yaml                # 3.2 documented defaults
│   ├── values.schema.json         # 3.5 preview, 6.3 bad-values scenario
│   ├── charts/
│   │   ├── postgres/              # 1.2, 3.4 local subchart source (from manifests/database/)
│   │   └── postgres-0.1.0.tgz     # 3.4 created by `helm dependency update`
│   └── templates/
│       ├── _helpers.tpl           # 2.3 named templates (labels, fullname, dbHost, dbSecretName)
│       ├── configmap.yaml         # 2.2, 2.4 (range over extraConfig)
│       ├── deployment.yaml        # 2.2, 2.3 (include, checksum), 2.4 (range over extraEnv)
│       ├── service.yaml           # 2.2
│       ├── ingress.yaml           # 2.4 (if, with); off by default
│       ├── NOTES.txt              # 2.3 / 5.2
│       └── hooks/smoke-job.yaml   # 6.3 failed-hook scenario; off by default
└── env/                           # 3.2, 3.3 environment values, OUTSIDE the chart, passed with -f
    ├── values-dev.yaml            # 1 replica, demo password
    └── values-prod.yaml           # 3 replicas, ingress on, no password
```

## Prerequisites
- Helm 4 and a cluster with a **default StorageClass** (for example `local-path`), otherwise `postgres-0` stays Pending. Or pin one: `--set postgres.persistence.storageClass=local-path`.
- **No ingress controller**: `ingress.enabled` is false by default. Treat the Ingress as render-only (`--set ingress.enabled=true` with `helm template`).
- The password is required: use `-f env/values-dev.yaml` or `--set postgres.auth.password=...` (URL-safe characters only; the schema enforces this).
- Docker Hub access for `postgrest/postgrest:v12.2.3` and `postgres:17-alpine`.

## Commands (run from `helm/`)

```bash
helm dependency update incident-tracker
helm lint incident-tracker -f env/values-dev.yaml
helm template incident-tracker incident-tracker -n incident-tracker -f env/values-dev.yaml
helm template incident-tracker incident-tracker -f env/values-prod.yaml --set postgres.auth.password=$PGPASS
helm package incident-tracker -d dist/
helm install incident-tracker incident-tracker -n incident-tracker --create-namespace -f env/values-dev.yaml --wait
# 6.3 failed hook:
helm upgrade incident-tracker incident-tracker -n incident-tracker -f env/values-dev.yaml --set hooks.smoke.enabled=true --set-string hooks.smoke.command=false
```

Release name `incident-tracker` makes resource names match the raw manifests (`incident-tracker`, `incident-tracker-config`); the database becomes `incident-tracker-postgres*`.
