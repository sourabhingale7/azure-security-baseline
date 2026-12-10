# Azure Security Baseline (Terraform)

[![Terraform security checks](https://github.com/sourabhingale7/azure-security-baseline/actions/workflows/terraform-security.yml/badge.svg)](https://github.com/sourabhingale7/azure-security-baseline/actions/workflows/terraform-security.yml)
![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.5-7B42BC)
![azurerm](https://img.shields.io/badge/azurerm-4.x-0078D4)
![License](https://img.shields.io/badge/license-MIT-green)

Terraform that switches on the security essentials for an Azure subscription in one `apply`: **Microsoft Sentinel** on a Log Analytics workspace, the subscription **Activity Log** flowing into it, **Microsoft Defender for Cloud** plans, the **Microsoft Cloud Security Benchmark** policy initiative, and a **hardened Key Vault**. It is the Azure counterpart to my [AWS secure landing zone](https://github.com/sourabhingale7/aws-secure-landing-zone).

## What it deploys

```mermaid
flowchart LR
  SUB["Azure subscription"] -- Activity Log --> LAW
  subgraph RG["rg-<prefix>-security"]
    LAW["Log Analytics workspace<br/>+ Microsoft Sentinel"]
    KV["Key Vault<br/>RBAC, purge protection,<br/>network deny by default"]
  end
  KV -- audit logs --> LAW
  DFC["Defender for Cloud<br/>VMs, Storage, Key Vault,<br/>ARM, Containers, CSPM"] -- alerts --> LAW
  POL["Azure Policy<br/>Microsoft Cloud Security Benchmark"] -- compliance --> DFC
```

| Control | How | Why it matters |
|---|---|---|
| Central SIEM | Log Analytics + Sentinel onboarding, 90-day retention | One place to detect and investigate |
| Control-plane audit | Activity Log (Administrative, Security, Policy, Alert…) to Sentinel | See who changed what, e.g. a new owner role assignment |
| Workload protection | Defender plans for VMs, Storage, Key Vault, ARM, Containers, Defender CSPM | Threat detection and vulnerability assessment |
| Alerting | Security contact with notifications to the mailbox and subscription owners | High-severity alerts reach a person |
| Posture | Microsoft Cloud Security Benchmark initiative assigned to the subscription | Continuous compliance score in Defender for Cloud |
| Secrets | Key Vault with Azure RBAC, purge protection, 90-day soft delete, public network access disabled, audit logs | Prevents secret loss and unauthorised access |
| Least privilege | The deploying identity gets only *Key Vault Secrets Officer* on the vault | No broad data-plane access |

Detection rules to run on this workspace are in [sentinel-detections](https://github.com/sourabhingale7/sentinel-detections).

## Usage

```bash
az login
cp terraform.tfvars.example terraform.tfvars   # fill in subscription_id and contact email
terraform init
terraform plan
terraform apply
```

The deploying identity needs **Owner** (or Contributor + User Access Administrator + Security Admin) on the subscription.

## Security pipeline

Every push and pull request runs `terraform fmt`, `terraform validate`, **TFLint** with the azurerm ruleset, **Checkov** (results uploaded to the GitHub Security tab) and **Trivy**. Intentional exceptions are skipped inline with a written reason.

## Cost note

Defender plans and Sentinel ingestion are billed per resource and per GB. Both have free trials (Sentinel: 31 days, up to 10 GB/day). Remove plans from `defender_plans` you do not need, and run `terraform destroy` after testing. The Key Vault has purge protection, so its name stays reserved for 90 days after deletion.

## Author

Sourabh Ingale, Cloud Security Engineer · Microsoft SC-500, SC-300, AZ-104 · [LinkedIn](https://www.linkedin.com/in/soourabhingale7)
