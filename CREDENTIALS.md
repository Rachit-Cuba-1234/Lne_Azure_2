# Credentials generated during the exercise

> Fill in the values after the pipelines have run. **Do not commit real secrets to the public GitHub repo.**
> Keep the filled-in copy outside the repo, or share it privately.
> Every secret below is also stored in Key Vault **lnerb0512-kv** (Portal → Key Vault → Secrets).

| Item | Where to find it | Value |
|---|---|---|
| Azure DevOps org / project | dev.azure.com | |
| Azure DevOps service connection | Project settings → Service connections → `azure-sc` (workload identity, no secret) | |
| Service principal (App) ID | Service connection → "Manage App registration" | |
| PostgreSQL server | Key Vault secret `pg-host` | lnerb0512-pg.postgres.database.azure.com |
| PostgreSQL admin user | Key Vault secret `pg-admin-user` | pgadmin |
| PostgreSQL admin password | Key Vault secret `pg-admin-password` | |
| PostgreSQL app database | Key Vault secret `pg-database` | employees |
| ACR login server | ACR → Overview | lnerb0512acr.azurecr.io |
| ACR admin user | Key Vault secret `acr-admin-user` | |
| ACR admin password | Key Vault secret `acr-admin-password` | |
| Terraform state storage | Storage account `lnerb0512tfstate`, container `tfstate` | (access key: Storage account → Access keys) |
| Employee backend (ACI) | Private IP / `backend.lne.internal:8080`; DB password passed as ACI secure env var | |
| Ingress public URL | Pipeline 03/04 log → `ingress-nginx-controller` EXTERNAL-IP | http://&lt;IP&gt;/emp/ and http://&lt;IP&gt;/to-do/ |
