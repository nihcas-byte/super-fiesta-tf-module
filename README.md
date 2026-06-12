# Azure Networking Terraform Modules

A collection of **reusable, modular Terraform configurations** for provisioning a complete Azure networking stack — Resource Group, dual VNets, dynamic Subnets, NSG, Public IP, Azure Bastion Host, and VNet Peering — with remote state stored in Azure Blob Storage.

> **Purpose:** Terraform modules practice project (2026) demonstrating module composition, `for_each` patterns, and AzureRM provider usage.

***

## 📐 Architecture Overview

The root configuration acts as a **module orchestrator**, wiring eight child modules into a fully connected network topology.

```
Root Configuration
├── mod_resource_group          → Azure Resource Group
├── mod_virtual_network1        → Virtual Network 1 (Hub)
├── mod_virtual_network2        → Virtual Network 2 (Spoke)
├── mod_subnet [for_each]       → Multiple subnets inside VNet1
├── mod_nsg                     → Network Security Group
├── mod_public_ip               → Static Public IP (for Bastion)
├── mod_bastion_host [for_each] → Azure Bastion Host
└── mod_vnet_peering            → VNet Peering (VNet1 ↔ VNet2)
```

### Network Topology Diagram

```
                    ┌─────────────────────────────────┐
                    │         Resource Group           │
                    │                                  │
          ┌─────────┴──────────┐     ┌─────────────────┴──────┐
          │   Virtual Network 1 │     │  Virtual Network 2      │
          │   (Hub / 10.0.0.0) │◄────►│  (Spoke / 10.1.0.0)    │
          │                    │VNet  │                          │
          │  ┌──────────────┐  │Peer  └──────────────────────────┘
          │  │  Subnet 1    │  │
          │  │  Subnet 2    │  │     ┌──────────────────┐
          │  │  Subnet N    │  │     │  Public IP        │
          │  │  AzureBastion│  │     │  (Static/Standard)│
          │  └──────────────┘  │     └────────┬──────────┘
          │         │          │              │
          │  ┌──────▼──────────┴──────────────▼──┐
          │  │       Azure Bastion Host           │
          │  │   (Secure RDP/SSH — no public IP   │
          │  │    required on target VMs)         │
          │  └───────────────────────────────────-┘
          │                                    │
          │  ┌─────────────────────────────┐   │
          │  │  Network Security Group     │   │
          │  │  (nsg_name / inbound rules) │   │
          │  └─────────────────────────────┘   │
          └────────────────────────────────────┘
```

***

## 📁 Azure Resources Visualizer
![My Screenshot](azure-networking-vizualizer.png)


## 📁 Repository Structure

```
super-fiesta-tf-module/
├── main.tf                              # Terraform settings, provider version constraints, remote backend
├── provider.tf                          # AzureRM provider block
├── modules.tf                           # Root config — instantiates all child modules
├── variables.tf                         # Root-level input variable declarations
├── output.tf                            # Root-level outputs
├── .gitignore
├── .terraform.lock.hcl                  # Provider dependency lock file
└── modules/
    ├── azurerm_resource_group/          # Resource Group module
    │   ├── main.tf
    │   └── variables.tf
    ├── azurerm_virtual_network/         # Virtual Network module (used twice)
    │   ├── main.tf
    │   └── variables.tf
    ├── azurerm_subnet/                  # Subnet module (for_each)
    │   ├── main.tf
    │   └── variables.tf
    ├── azurerm_network_security_group/  # NSG module
    │   ├── main.tf
    │   └── variables.tf
    ├── azurerm_public_ip/               # Public IP module (for Bastion)
    │   └── main.tf
    ├── azurerm_bastion_host/            # Azure Bastion Host module (for_each)
    │   ├── main.tf
    │   └── variables.tf
    └── azurerm_virtual_network_peering/ # VNet Peering module
        └── main.tf
```

***

## ✅ Prerequisites

| Requirement | Version / Detail |
|---|---|
| [Terraform](https://developer.hashicorp.com/terraform/downloads) | `= 1.14.6` (exact, pinned) |
| [AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest) | `= 4.72.0` |
| [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) | Latest |
| Azure Subscription | Active with sufficient permissions |
| Azure Storage Account | Pre-created for remote backend (see below) |

### Remote Backend Pre-Requirement

The Terraform state is stored remotely. The following Azure resources **must exist before `terraform init`**:

| Property | Value |
|---|---|
| Resource Group | `rg-st-terraform-state` |
| Storage Account | `tfstate10062026in` |
| Container Name | `terraform-state` |
| State Key | `10jun26.terraform.tfstate` |

To create the backend storage account if it doesn't exist:

```bash
az group create --name rg-st-terraform-state --location centralindia

az storage account create \
  --name tfstate10062026in \
  --resource-group rg-st-terraform-state \
  --location centralindia \
  --sku Standard_LRS

az storage container create \
  --name terraform-state \
  --account-name tfstate10062026in
```

***

## 🚀 Getting Started

### 1. Authenticate to Azure

```bash
az login
az account set --subscription "<your-subscription-id>"
```

### 2. Clone the Repository

```bash
git clone https://github.com/nihcas-byte/super-fiesta-tf-module.git
cd super-fiesta-tf-module
```

### 3. Create `terraform.tfvars`

Create a `terraform.tfvars` file in the root directory with your environment-specific values:

```hcl
# Resource Group
location = "centralindia"
rg_name  = "rg-hub-network"

# Virtual Networks
vnet_name     = "vnet-hub"
address_space = ["10.0.0.0/16"]

vnet_name2     = "vnet-spoke"
address_space2 = ["10.1.0.0/16"]

# Subnets (for_each map — key = subnet name, value = CIDR prefix)
subnets = {
  "snet-web"             = "10.0.1.0/24"
  "snet-app"             = "10.0.2.0/24"
  "snet-data"            = "10.0.3.0/24"
  "AzureBastionSubnet"   = "10.0.4.0/26"  # Required name & minimum /26 for Bastion
}

# Network Security Group
nsg_name = "nsg-app-tier"

# Public IP (for Azure Bastion)
public_ip_name    = "pip-bastion"
allocation_method = "Static"
sku               = "Standard"

# Bastion Host (for_each map)
bastion_hosts = {
  "bastion1" = {
    bastion_name    = "bastion-hub"
    ip_config_name  = "ipconfig-bastion"
  }
}
```

> ⚠️ **Note:** The subnet named `AzureBastionSubnet` is **mandatory** and must use a `/26` or larger prefix. The Bastion module references this subnet by its exact key via `module.mod_subnet["AzureBastionSubnet"].subnet_id`.

### 4. Initialize Terraform

```bash
terraform init
```

This downloads the AzureRM provider and configures the Azure Blob remote backend.

### 5. Preview the Plan

```bash
terraform plan -out=tfplan
```

Review the output to confirm all expected resources will be created.

### 6. Apply

```bash
terraform apply tfplan
```

***

## 📥 Input Variables

### Root Variables (`variables.tf`)

| Variable | Type | Description | Default | Required |
|---|---|---|---|---|
| `location` | `string` | Azure region for all resources | `centralindia` | No |
| `rg_name` | `string` | Name of the Resource Group | — | **Yes** |
| `nsg_name` | `string` | Name of the Network Security Group | `nsg_app` | No |
| `vnet_name` | `string` | Name of Virtual Network 1 | — | **Yes** |
| `address_space` | `list(string)` | CIDR block(s) for VNet 1 | — | **Yes** |
| `vnet_name2` | `string` | Name of Virtual Network 2 | — | **Yes** |
| `address_space2` | `list(string)` | CIDR block(s) for VNet 2 | — | **Yes** |
| `subnets` | `map(string)` | Map of `subnet_name → CIDR_prefix` for VNet1 | — | **Yes** |
| `public_ip_name` | `string` | Name of the Public IP resource | — | **Yes** |
| `allocation_method` | `string` | IP allocation method (`Static` or `Dynamic`) | — | **Yes** |
| `sku` | `string` | Public IP SKU (`Standard` or `Basic`) | — | **Yes** |
| `bastion_hosts` | `map(any)` | Map of Bastion Host configurations | — | **Yes** |

#### `bastion_hosts` map structure

```hcl
bastion_hosts = {
  "<key>" = {
    bastion_name   = string  # Name of the Bastion Host resource
    ip_config_name = string  # Name of the IP configuration block
  }
}
```

***

## 📤 Outputs

| Output | Source Module | Description |
|---|---|---|
| `rg_name` | `mod_resource_group` | Name of the deployed Resource Group |
| `rg_id` | `mod_resource_group` | Resource ID of the Resource Group |
| `rg_location` | `mod_resource_group` | Azure region of the Resource Group |
| `vnet_id` | `mod_virtual_network1` | Resource ID of Virtual Network 1 |
| `vnet_guid` | `mod_virtual_network1` | GUID of Virtual Network 1 |
| `vnet_subnets` | `mod_virtual_network1` | Subnet objects inside VNet 1 |
| `subnet_ids` | `mod_subnet` | List of all subnet IDs (via `for_each`) |
| `public_ip_id` | `mod_public_ip` | Resource ID of the Public IP |
| `public_ip_address` | `mod_public_ip` | Allocated Public IP address |

***

## 🧩 Child Modules

### `azurerm_resource_group`

Creates an Azure Resource Group that acts as the logical container for all resources.

| Input | Default | Description |
|---|---|---|
| `rg_name` | `rg-tf-10-06-26` | Resource Group name |
| `location` | `centralindia` | Azure region |

***

### `azurerm_virtual_network`

Creates an Azure Virtual Network. This module is called **twice** in `modules.tf` — as `mod_virtual_network1` (hub) and `mod_virtual_network2` (spoke).

| Input | Description |
|---|---|
| `vnet_name` | Name of the VNet |
| `address_space` | CIDR block list (e.g. `["10.0.0.0/16"]`) |
| `rg_name` | Resource Group name |
| `rg_location` | Azure region (passed from `mod_resource_group`) |

***

### `azurerm_subnet`

Creates subnets within VNet1 using `for_each` over the `var.subnets` map. Each map entry creates one subnet resource, enabling a clean, DRY approach to multi-subnet deployments.

| Input | Default | Description |
|---|---|---|
| `subnet_name` | — | Subnet name (from map key) |
| `subnet_prefix` | — | CIDR prefix (from map value) |
| `vnet_name` | — | Parent VNet name |
| `rg_name` | `rg-tf-10-06-26` | Resource Group name |

***

### `azurerm_network_security_group`

Creates an NSG with one inbound security rule. The default rule (`test123`) is a permissive allow-all inbound TCP rule for development purposes.

| Input | Default | Description |
|---|---|---|
| `nsg_name` | `nsg_app` | NSG resource name |
| `location` | `centralindia` | Azure region |
| `rg_name` | — | Resource Group name |

> ⚠️ **Default Rule:** `test123` — Priority 100, Inbound, TCP, Allow, `*` → `*`. Must be replaced with restrictive rules before production use.

***

### `azurerm_public_ip`

Creates a Public IP address, used as the frontend IP for the Azure Bastion Host.

| Input | Description |
|---|---|
| `public_ip_name` | Name of the Public IP resource |
| `allocation_method` | `Static` or `Dynamic` — Bastion requires `Static` |
| `sku` | `Standard` or `Basic` — Bastion requires `Standard` |
| `rg_name` | Resource Group name |
| `rg_location` | Azure region |

***

### `azurerm_bastion_host`

Creates an Azure Bastion Host using `for_each` over `var.bastion_hosts`. Bastion provides **browser-based, secure RDP/SSH connectivity** to VMs without needing public IPs on the VMs themselves. It requires a dedicated subnet named **`AzureBastionSubnet`** with a minimum `/26` prefix.

| Input | Type | Description |
|---|---|---|
| `bastion_name` | `string` | Bastion Host resource name |
| `ip_config_name` | `string` | IP configuration block name |
| `subnet_id` | `any` | ID of the `AzureBastionSubnet` subnet |
| `public_ip_id` | `any` | ID of the Public IP resource |
| `rg_name` | `string` | Resource Group name |
| `rg_location` | `string` | Azure region |

***

### `azurerm_virtual_network_peering`

Establishes VNet Peering between VNet1 and VNet2, enabling private network connectivity across the two virtual networks without traffic leaving the Azure backbone.

***

## 🗄️ Remote State Configuration

```hcl
# main.tf
terraform {
  required_version = "1.14.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.72.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-st-terraform-state"
    storage_account_name = "tfstate10062026in"
    container_name       = "terraform-state"
    key                  = "10jun26.terraform.tfstate"
  }
}
```

Remote state enables:
- **State locking** — prevents concurrent modifications
- **Team collaboration** — shared state accessible to all pipeline agents
- **Auditability** — versioned state history in Azure Blob Storage

***

## ⚠️ Security Notes

- **NSG default rule** (`test123`) allows ALL inbound TCP traffic from any source to any destination. Replace this with least-privilege rules scoped to specific ports and source IP ranges before any non-development use.
- **`AzureBastionSubnet`** must be a dedicated subnet — no other resources should be deployed into it.
- **Public IP SKU**: Azure Bastion requires a `Standard` SKU Static Public IP. Using `Basic` SKU will cause a deployment error.
- **`.gitignore`** is included — ensure `terraform.tfvars` and `*.tfstate` are never committed to source control. Do not hardcode subscription IDs, secrets, or credentials in `.tf` files.
- Consider using **Azure Key Vault** or CI/CD pipeline secret variables (Azure DevOps Library / GitHub Actions Secrets) for sensitive values.

***

## 🛠️ Common Terraform Commands

```bash
# Download providers and configure backend
terraform init

# Validate configuration syntax
terraform validate

# Format all .tf files recursively
terraform fmt -recursive

# Preview changes (safe, no modifications)
terraform plan

# Apply with an approved plan file
terraform plan -out=tfplan && terraform apply tfplan

# Destroy all provisioned resources
terraform destroy

# Show current state
terraform show

# List all resources in state
terraform state list
```

***

## 📄 License

This project is open-source and intended for **learning and Terraform modules practice**. No warranty is provided for production use.