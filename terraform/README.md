# Terraform Infrastructure for RAG Application on Azure

Infrastructure as Code (IaC) in Terraform to deploy a complete RAG (Retrieval-Augmented Generation) application on Azure.

## ✨ Features

- **Language and Speech Configuration** (40+ languages supported)
- **Advanced OpenAI Settings** (deployment types, versions, monitoring)
- **Advanced AI Search** (analyzer, semantic reranking, indexing)
- **15 Resource Reuse Types** (reuse existing resources)
- **Private DNS Zones Module** (7 zones created automatically)
- **Custom Names** for all resources

---

## 📋 Contents

1. [Architecture](#-architecture)
2. [Prerequisites](#-prerequisites)
3. [Quick Start](#-quick-start)
4. [Resources Created](#-resources-created)
5. [Advanced Configuration](#-advanced-configuration)
6. [Troubleshooting](#-troubleshooting)

---

## 🏗️ Architecture

Terraform modules structure:

```
modules/
├── network/          # VNet, Subnets, NSGs
├── dns/              # Private DNS Zones (7 zones)
├── security/         # Key Vault + RBAC
├── monitoring/       # Application Insights + Log Analytics
├── storage/          # Storage Accounts + Containers
├── ai/               # Azure OpenAI with deployments
├── search/           # Azure AI Search
├── database/         # Cosmos DB with containers
├── compute/          # App Service Plan, Functions, Web App
├── loadtesting/      # Azure Load Testing (optional)
└── vm/               # Data Science VM (optional)
```

---

## 📋 Prerequisites

1. **Terraform** (>= 1.5.0)
   ```bash
   winget install Hashicorp.Terraform  # Windows
   brew install terraform              # macOS
   ```

2. **Azure CLI** (authenticated)
   ```bash
   az login
   az account set --subscription "YOUR_SUBSCRIPTION_ID"
   ```

3. **Azure Permissions**
   - Minimum: `Contributor` role on the subscription
   - Recommended: `Owner` role for RBAC assignments

4. **Get Your Principal ID**
   ```bash
   az ad signed-in-user show --query id -o tsv
   ```

---

## 🚀 Quick Start

### 1. Configure Variables

Create `terraform.tfvars`:

```hcl
# Basic Configuration
environment_name = "dev"
location         = "eastus"
principal_id     = "YOUR-PRINCIPAL-ID-HERE"

# Optional Features (disabled by default)
network_isolation      = false
provision_load_testing = false
deploy_vm              = false
```

### 2. Deploy

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

**⏱️ Estimated time:** 15-20 minutes

### 3. View Outputs

```bash
terraform output
terraform output app_service_url
terraform output openai_endpoint
```

---

## 🏗️ Resources Created

### Core Resources (always created)

| Resource | Purpose |
|---------|---------|
| **Resource Group** | Logical container |
| **Azure OpenAI** | AI models (GPT-4 + Embeddings) |
| **AI Search** | Cognitive search service |
| **Storage Account** (3x) | Document storage |
| **Cosmos DB** | NoSQL database |
| **Key Vault** | Secrets management |
| **Application Insights** | Monitoring |
| **Log Analytics** | Logs aggregation |
| **App Service Plan** | Linux hosting |
| **Function App** (2x) | Orchestrator + Ingestion |
| **Web App** | Frontend |

### Optional Resources

| Resource | When Created |
|---------|--------------|
| **Virtual Network** | `network_isolation = true` |
| **Private Endpoints** (7x) | `network_isolation = true` |
| **Private DNS Zones** (7x) | `network_isolation = true` |
| **NSGs** (5x) | `network_isolation = true` |
| **Load Testing** | `provision_load_testing = true` |
| **Data Science VM** | `deploy_vm = true` |
| **Azure Bastion** | `deploy_vm = true` |

---

## 🔧 Advanced Configuration

### 1. Language and Speech Configuration

```hcl
orchestrator_messages_language = "en"      # en, pt, es, fr, de, etc.
speech_recognition_language    = "en-US"   # en-US, pt-BR, es-ES, etc.
speech_synthesis_language      = "en-US"
speech_synthesis_voice_name    = "en-US-RyanMultilingualNeural"
```

**Supported languages:** 40+ languages (en-US, pt-BR, es-ES, fr-FR, de-DE, etc.)

### 2. Advanced OpenAI Configuration

```hcl
chat_gpt_model_deployment_type = "GlobalStandard"  # Standard, ProvisionedManaged, GlobalStandard
embedding_deployment_type      = "Standard"
chat_gpt_model_version         = "turbo-2024-04-09"
embedding_model_version        = "2"
embedding_vector_size          = 3072  # 1536 for ada-002, 3072 for text-embedding-3-large
chat_gpt_llm_monitoring        = true
openai_api_version             = "2024-10-21"
```

### 3. Advanced AI Search Configuration

```hcl
search_analyzer_name       = "standard"  # standard, en.microsoft, pt.lucene, etc.
use_semantic_reranking     = false       # requires Standard SKU or higher
search_index_name          = "ragindex"
search_index_interval      = "PT1H"      # PT5M (5min), PT1H (1hr), P1D (1day)
retrieval_approach         = "hybrid"    # term, vector, hybrid, oyd
search_use_managed_identity = false
search_api_version         = "2024-07-01"
```

### 4. Additional Storage Containers

```hcl
storage_documents_container = "documents"
storage_images_container    = "documents-images"
storage_nl2sql_container    = "nl2sql"
```

### 5. Private DNS Zones (Automatic)

When `network_isolation = true`, **7 Private DNS Zones** are automatically created:

```
✅ privatelink.blob.core.windows.net
✅ privatelink.documents.azure.com
✅ privatelink.vaultcore.azure.net
✅ privatelink.azurewebsites.net
✅ privatelink.cognitiveservices.azure.com
✅ privatelink.openai.azure.com
✅ privatelink.search.windows.net
```

### 6. Custom Resource Names

```hcl
resource_group_name = "rg-myapp-prod"
azure_openai_name   = "openai-myapp"
azure_search_name   = "search-myapp"
cosmos_account_name = "cosmos-myapp"
storage_account_name = "stmyapp"
# ... and many others
```

### 7. Reuse Existing Resources

Reuse up to **15 types** of existing Azure resources:

```hcl
# Azure OpenAI
reuse_aoai                   = true
existing_aoai_resource_group = "existing-rg"
existing_aoai_name           = "existing-openai"

# AI Search
reuse_search                   = true
existing_search_resource_group = "existing-rg"
existing_search_name           = "existing-search"

# Storage Account
reuse_storage                   = true
existing_storage_resource_group = "existing-rg"
existing_storage_account_name   = "existingst"

# And 12 more resource types...
```

### 8. Network Isolation

```hcl
network_isolation = true
vnet_address      = "10.0.0.0/23"  # 512 IPs

# Subnet configuration (optional)
ai_subnet_address_prefix              = "10.0.0.0/26"    # 64 IPs
app_integration_subnet_address_prefix = "10.0.0.128/26"  # 64 IPs
app_service_subnet_address_prefix     = "10.0.0.192/26"  # 64 IPs
database_subnet_address_prefix        = "10.0.1.0/26"    # 64 IPs
bastion_subnet_address_prefix         = "10.0.1.64/26"   # 64 IPs
```

This creates:
- ✅ VNet with 5 specialized subnets
- ✅ Network Security Groups (NSGs)
- ✅ 7 Private Endpoints
- ✅ 7 Private DNS Zones (automatic)
- ✅ VNet Integration for Functions and Web Apps
- ✅ Public access disabled on all services

---

## 🗑️ Destroy Infrastructure

```bash
# Preview what will be destroyed
terraform plan -destroy

# Destroy with confirmation
terraform destroy
```

⚠️ **WARNING:** This action is irreversible!

---

## 🔍 Troubleshooting

### Common Issues

#### 1. Duplicate Name Error

**Error:** `A resource with the ID already exists`

**Solution:**
```hcl
environment_name = "dev2"  # Change environment name
```

#### 2. Quota Exceeded

**Error:** `Quota exceeded for resource type`

**Solution:**
```bash
az vm list-usage --location eastus -o table
# Request increase via Azure Portal: Support → Quota limits
```

#### 3. Permission Denied

**Error:** `Authorization failed` or `Forbidden`

**Solution:**
```bash
# Check your roles
az role assignment list --assignee $(az ad signed-in-user show --query id -o tsv) -o table
# You need at least "Contributor" role
```

#### 4. Provider Not Registered

**Error:** `The subscription is not registered to use namespace`

**Solution:**
```bash
az provider register --namespace Microsoft.CognitiveServices
az provider register --namespace Microsoft.Search
az provider register --namespace Microsoft.DocumentDB
az provider register --namespace Microsoft.KeyVault
```

#### 5. OpenAI Deployment Failed

**Error:** `OpenAI deployment failed` or `Model not available`

**Solution:**
```hcl
# Use available models in your region
chat_gpt_model_name  = "gpt-35-turbo"
embedding_model_name = "text-embedding-ada-002"

# Or try different region
location = "swedencentral"
```

### Debug Mode

```bash
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform-debug.log
terraform apply
```

---

## 📞 Support & Resources

### Terraform
- [Terraform Documentation](https://www.terraform.io/docs)
- [Azure Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

### Azure
- [Azure Documentation](https://docs.microsoft.com/azure/)
- [Azure OpenAI Service](https://learn.microsoft.com/azure/ai-services/openai/)
- [Azure AI Search](https://learn.microsoft.com/azure/search/)
- [Azure Cosmos DB](https://learn.microsoft.com/azure/cosmos-db/)

### RAG Architecture
- [Retrieval-Augmented Generation](https://learn.microsoft.com/azure/search/retrieval-augmented-generation-overview)
- [Azure OpenAI RAG Pattern](https://learn.microsoft.com/azure/architecture/ai-ml/guide/rag/rag-solution-design-and-evaluation-guide)

---

**Version:** 2.0 | **Terraform:** >= 1.5.0 | **Azure Provider:** >= 3.80.0

**Happy Deploying! 🚀**
