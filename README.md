# Incident tracker

The demo application for Pluralsight's **Helm Fundamentals for Kubernetes** course.

A small internal service where teams post short incident/status notes. A stateless REST API (PostgREST) stores them in Postgres and
authenticates with credentials from a Kubernetes Secret.

The following details the *starting state* of the application, provided as Kubernetes manifests. Throughout the course you will convert this application to a Helm package/chart.

```
incident-tracker/manifests/
├── app/
│   ├── configmap.yaml          # DB host/port/name + PostgREST settings
│   ├── deployment.yaml         # 2 replicas; password read from the Secret
│   ├── service.yaml            # ClusterIP, port 80 -> 3000
│   └── ingress.yaml            # OPTIONAL
└── database/                   # separate so it can become a subchart
    ├── secret.yaml             # demo username/password
    ├── initdb-configmap.yaml   # creates the `notes` table and API role on first start
    ├── statefulset.yaml        # Postgres, 1Gi PVC via volumeClaimTemplates
    └── service.yaml
```

## Images

- API: `postgrest/postgrest:v12.2.3`
- Database: `postgres:17-alpine`

## Prerequisites / Course environment

- Kubernetes cluster at 1.37 
- A default StorageClass:

    ```
    kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.31/deploy/local-path-storage.yaml
    kubectl patch storageclass local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
    ```

- Namespace: `incident-tracker`
- Secret: `database/secret.yaml` holds demo credentials (user `tracker_app`, password `demo-password-123`) and is applied with the database. To use your own password, edit that file before applying.
    -  Use letters and digits only: the app embeds the password in a connection URI.
    -  The Secret must exist before the Pods start, or they sit in `CreateContainerConfigError`.
- Ingress (optional): an ingress controller plus matching IngressClass. `ingress.yaml` uses `ingressClassName: nginx` and host `incident-tracker.example.local`; change both. Otherwise skip the file and port-forward.
- Access to Docker Hub to pull images.

## Deploy

```bash
kubectl create namespace incident-tracker
kubectl apply -n incident-tracker -f manifests/database/
kubectl apply -n incident-tracker -f manifests/app/configmap.yaml \
                           -f manifests/app/deployment.yaml \
                           -f manifests/app/service.yaml
# optional
kubectl apply -n incident-tracker -f manifests/app/ingress.yaml
```

## Verify

```bash
kubectl get all,pvc,secret,configmap -n incident-tracker
kubectl rollout status statefulset/postgres deployment/incident-tracker -n incident-tracker
kubectl port-forward -n incident-tracker svc/incident-tracker 8080:80 &
curl -X POST localhost:8080/notes -H 'Content-Type: application/json' \
     -d '{"service":"checkout","severity":"major","title":"Elevated 500s","message":"Rolled back v2.3.1"}'
curl localhost:8080/notes
```

Persistence check: `kubectl delete pod postgres-0 -n incident-tracker`, wait for it to return, then `GET /notes` again.

## Clean up

```bash
kubectl delete namespace incident-tracker   # also removes the PVC and data
```
