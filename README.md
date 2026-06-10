# Azure Networking Terraform Modules

A collection of reusable Terraform modules for provisioning core Azure networking infrastructure. This project demonstrates modular Infrastructure-as-Code (IaC) patterns using Terraform with an Azure backend for remote state management.

***

## 📐 Architecture Overview

The root configuration orchestrates six child modules that together deploy a complete Azure networking topology:

```
super-fiesta-tf-module/
├── main.tf              # Terraform settings, required providers, remote backend
├── provider.tf          # AzureRM provider configuration
├── modules.tf           # Root module — wires all child modules together
├── variables.tf         # Input variable declarations
├── output.tf            # Root-level outputs
├── .gitignore
├── .terraform.lock.hcl
└── modules/
    ├── azurerm_resource_group/         # Resource Group
    ├── azurerm_virtual_network/        # Virtual Network (reused for VNet1 & VNet2)
    ├── azurerm_subnet/                 # Subnets (deployed via for_each)
    ├── azurerm_network_security_group/ # NSG with a default inbound rule
    ├── azurerm_bastion_host/           # Azure Bastion Host
    └── azurerm_virtual_network_peering # VNet Peering between VNet1 and VNet2
```

### Resource Topology

```
Resource Group
└── Virtual Network 1 (vnet_name / address_space)
│   └── Subnets (for_each over var.subnets map)
└── Virtual Network 2 (vnet_name2 / address_space2)
└── Network Security Group (nsg_name)
└── Azure Bastion Host
└── VNet Peering (VNet1 ↔ VNet2)
```

***

## ✅ Prerequisites

| Requirement | Version |
|---|---|
| Terraform | `>= 1.14.6` |
| AzureRM Provider | `4.72` |
| Azure CLI | Latest |
| Azure Subscription | Active |

- An **Azure Storage Account** must exist to store remote state. The backend is pre-configured to use:
  - Resource Group: `rg-st-terraform-state`
  - Storage Account: `tfstate10062026in`
  - Container: `terraform-state`
  - State Key: `10jun26.terraform.tfstate`

***

## 🚀 Getting Started

### 1. Authenticate with Azure

```bash
az login
az account set --subscription "<your-subscription-id>"
```

### 2. Clone the Repository

```bash
git clone https://github.com/nihcas-byte/super-fiesta-tf-module.git
cd super-fiesta-tf-module
```

### 3. Create a `terraform.tfvars` File

```hcl
location       = "centralindia"
rg_name        = "rg-my-network"
nsg_name       = "nsg-app"

vnet_name      = "vnet-hub"
address_space  = ["10.0.0.0/16"]

vnet_name2     = "vnet-spoke"
address_space2 = ["10.1.0.0/16"]

subnets = {
  "snet-web"  = "10.0.1.0/24"
  "snet-app"  = "10.0.2.0/24"
  "snet-data" = "10.0.3.0/24"
}
```

### 4. Initialize Terraform

```bash
terraform init
```

This downloads the AzureRM provider and configures the remote backend.

### 5. Plan and Apply

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

***

## 📥 Input Variables

| Variable | Description | Default | Required |
|---|---|---|---|
| `location` | Azure region for all resources | `centralindia` | No |
| `rg_name` | Name of the Resource Group | — | **Yes** |
| `nsg_name` | Name of the Network Security Group | `nsg_app` | No |
| `vnet_name` | Name of Virtual Network 1 | — | **Yes** |
| `address_space` | CIDR block for Virtual Network 1 (list) | — | **Yes** |
| `vnet_name2` | Name of Virtual Network 2 | — | **Yes** |
| `address_space2` | CIDR block for Virtual Network 2 (list) | — | **Yes** |
| `subnets` | Map of subnet name → CIDR prefix for VNet1 | — | **Yes** |

**`subnets` variable format:**

```hcl
subnets = {
  "subnet-name-1" = "10.0.1.0/24"
  "subnet-name-2" = "10.0.2.0/24"
}
```

***

## 📤 Outputs

| Output | Description |
|---|---|
| `rg_name` | Name of the deployed Resource Group |
| `rg_id` | Resource ID of the Resource Group |
| `rg_location` | Location of the Resource Group |
| `vnet_id` | Resource ID of Virtual Network 1 |
| `vnet_guid` | GUID of Virtual Network 1 |
| `vnet_subnets` | List of subnet objects within Virtual Network 1 |
| `subnet_ids` | List of subnet IDs deployed via `for_each` |

***

## 🧩 Modules

### `azurerm_resource_group`

Provisions an Azure Resource Group.

| Input | Description |
|---|---|
| `rg_name` | Name of the resource group |
| `location` | Azure region |

**Outputs:** `rg_name`, `rg_id`, `rg_location`

***

### `azurerm_virtual_network`

Provisions an Azure Virtual Network. This module is instantiated **twice** — once for VNet1 (`mod_virtual_network1`) and once for VNet2 (`mod_virtual_network2`).

| Input | Description |
|---|---|
| `vnet_name` | Name of the VNet |
| `rg_name` | Resource Group name (from `mod_resource_group`) |
| `rg_location` | Region (from `mod_resource_group`) |
| `address_space` | CIDR block list |

**Outputs:** `vnet_name`, `vnet_id`, `vnet_guid`, `vnet_subnets`

***

### `azurerm_subnet`

Provisions subnets within VNet1 using `for_each` over the `var.subnets` map, enabling multiple subnets to be created from a single module block.

| Input | Description |
|---|---|
| `subnet_name` | Name of the subnet (map key) |
| `subnet_prefix` | CIDR prefix (map value) |
| `vnet_name` | Parent VNet name |
| `rg_name` | Resource Group name |

**Outputs:** `subnet_id`

***

### `azurerm_network_security_group`

Provisions an NSG with a default inbound TCP allow rule (`test123`, priority 100). Intended to be further customized with production-grade security rules.

| Input | Description |
|---|---|
| `nsg_name` | Name of the NSG |
| `location` | Azure region |
| `rg_name` | Resource Group name |

***

### `azurerm_bastion_host`

Provisions an Azure Bastion Host for secure, browser-based RDP/SSH access to virtual machines without exposing public IPs.

***

### `azurerm_virtual_network_peering`

Establishes bidirectional VNet Peering between VNet1 and VNet2, enabling private connectivity across the two virtual networks.

***

## 🗄️ Remote State Backend

State is stored remotely in Azure Blob Storage to support team collaboration and state locking:

```hcl
backend "azurerm" {
  resource_group_name  = "rg-st-terraform-state"
  storage_account_name = "tfstate10062026in"
  container_name       = "terraform-state"
  key                  = "10jun26.terraform.tfstate"
}
```

> **Note:** Ensure the storage account and container exist **before** running `terraform init`.

***

## ⚠️ Security Considerations

- The default NSG rule (`test123`) allows **all inbound TCP traffic** from any source. This is suitable for development/learning but **must be tightened** before use in any production environment.
- Avoid committing `terraform.tfvars` files containing sensitive values (subscription IDs, secrets) to source control. Add them to `.gitignore`.
- Consider using Azure Key Vault or environment variables for secrets rather than hardcoding in `.tfvars`.

***

## 🛠️ Common Commands

```bash
# Initialize (download providers + configure backend)
terraform init

# Preview changes
terraform plan

# Apply changes
terraform apply

# Destroy all provisioned resources
terraform destroy

# Format all .tf files
terraform fmt -recursive

# Validate configuration
terraform validate
```

***

## 📁 Module Directory Structure

```
modules/
├── azurerm_bastion_host/
│   └── main.tf
├── azurerm_network_security_group/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── azurerm_resource_group/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── azurerm_subnet/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── azurerm_virtual_network/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
└── azurerm_virtual_network_peering/
    └── main.tf
```

***

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m "feat: describe your change"`
4. Push to your branch: `git push origin feature/your-feature`
5. Open a Pull Request

***

## 📄 License

This project is open-source and intended for learning and practice purposes.
