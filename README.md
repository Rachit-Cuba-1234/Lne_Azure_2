# LNE Azure exercise 2 – Employee app + Todo List on AKS / ACI

| Task | Where |
|---|---|
| Q1 Build 3 images → ACR | `pipelines/01-build-push-images.yml`, `apps/*/Dockerfile` |
| Q2 Policy + RG/VNet, ACR, private AKS, ACI, PostgreSQL (`employees` DB), Key Vault, private endpoints | `pipelines/02-infra-terraform.yml`, `terraform/` |
| Q3 NGINX ingress controller via Helm | `pipelines/03-ingress-nginx-helm.yml` |
| Q4 Employee frontend + Todo List to AKS with Flux | `pipelines/04-flux-gitops-deploy.yml`, `k8s/apps/` |
| Q5 Employee backend on ACI, only reachable from frontend | `terraform/compute.tf` (ACI, private IP), `terraform/network.tf` (NSG: only AKS subnet) |
| Q6 Ingress paths `/emp` and `/to-do` | `k8s/apps/ingress.yaml` |

## Architecture
```
Browser ─http─> Ingress public IP ─┬─ /emp   → employee-frontend (AKS, nginx) ──/emp/api──> backend.lne.internal:8080
                                   │                                              (ACI, private IP, NSG allows AKS subnet only)
                                   │                                                   └──> PostgreSQL via private endpoint (TLS)
                                   └─ /to-do → todo-app (AKS, Flask + SQLite)
```
- Policies (subscription): required tags **Business Unit** & **Cost Center**, no public IP on NICs, allowed locations Central/South/West India.
- All resources in `centralindia`, D2s_v5 AKS nodes, Basic ACR, smallest Postgres SKU available in the region.
- Secrets: random Postgres password → Key Vault (private endpoint) and ACI secure env var. Never in git.

## Run order (Azure DevOps)
1. **02-infra-terraform** (creates everything; ACI starts with a placeholder image)
2. **01-build-push-images**
3. **02-infra-terraform** again (detects the backend image and deploys it to ACI)
4. **03-ingress-nginx-helm**
5. **04-flux-gitops-deploy** → open `http://<EXTERNAL-IP>/emp/` and `http://<EXTERNAL-IP>/to-do/`

## Teardown
Delete resource groups `lnerb0512-rg` and `lnerb0512-tfstate-rg`, the 4 policy assignments (Portal → Policy → Assignments), and purge Key Vault `lnerb0512-kv` (Key Vaults → Manage deleted vaults).
