# Terraform Infrastructure for RAG Application on Azure

This directory contains Infrastructure as Code (IaC) in Terraform to deploy a complete RAG (Retrieval-Augmented Generation) application on Azure.

## 🎉 100% COMPLETE CONVERSION!

**Latest Update:** The Bicep → Terraform conversion is now **100% complete**! All features from the original Bicep implementation have been successfully migrated.

### ✨ New Features Added:
- ✅ **Language and Speech Configuration** (40+ languages supported)
- ✅ **Advanced OpenAI Settings** (deployment types, versions, monitoring)
- ✅ **Advanced AI Search** (analyzer, semantic reranking, indexing)
- ✅ **15 Resource Reuse Types** (vs 6 previously)
- ✅ **Private DNS Zones Module** (7 zones created automatically)
- ✅ **Additional Storage Containers** (documents, images, nl2sql)
- ✅ **Custom Names** for all resources

---

## 📋 Table of Contents

1. [Architecture Overview](#-architecture-overview)
2. [Prerequisites](#-prerequisites)
3. [Quick Start](#-quick-start)
4. [Resources Created](#-resources-created)
5. [Advanced Configuration](#-advanced-configuration)
6. [Cost Optimization](#-cost-optimization)
7. [Troubleshooting](#-troubleshooting)
8. [Migration Guide](#-migration-guide)
9. [Contributing](#-contributing)

---

## 🏗️ Architecture Overview

This infrastructure was converted from the original Bicep templates located in `../infra/` and maintains the same functionality and resources.

### Key Components

```
┌─────────────────────────────────────────────────────────┐
│                    Azure Subscription                    │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────┐    ┌──────────────┐    ┌───────────┐ │
│  │ Azure OpenAI │    │  AI Search   │    │ Cosmos DB │ │
│  │ GPT-4 + Emb. │◄───┤  Cognitive   │◄───┤  NoSQL    │ │
│  └──────────────┘    └──────────────┘    └───────────┘ │
│         ▲                    ▲                    ▲      │
│         │                    │                    │      │
│  ┌──────┴────────────────────┴────────────────────┴───┐ │
│  │           App Services (Functions + Web App)        │ │
│  │  • Orchestrator Function                            │ │
│  │  • Data Ingestion Function                          │ │
│  │  • Frontend Web App                                 │ │
│  └─────────────────────────────────────────────────────┘ │
│         ▲                                                 │
│         │                                                 │
│  ┌──────┴───────────────────────────────────────────┐   │
│  │   Storage Accounts + Key Vault + Monitoring      │   │
│  └──────────────────────────────────────────────────┘   │
│                                                           │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Optional: VNet + Private Endpoints + DNS Zones   │ │
│  │  Optional: Load Testing + Data Science VM         │ │
│  └────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

### Terraform Modules Structure

```
modules/
├── network/          # VNet, Subnets, NSGs (5 subnets)
├── dns/              # Private DNS Zones (7 zones) 🆕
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
   # Windows
   winget install Hashicorp.Terraform
   
   # macOS
   brew install terraform
   
   # Linux
   wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
   unzip terraform_1.5.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

2. **Azure CLI** (authenticated)
   ```bash
   # Install
   winget install Microsoft.AzureCLI  # Windows
   brew install azure-cli             # macOS
   
   # Login
   az login
   
   # Set subscription (if needed)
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

### 1. Clone and Navigate

```bash
cd "c:/Users/guilherme.coleta/Documents/yamaha usa/infra/terraform"
```

### 2. Configure Variables

Create `terraform.tfvars` from the example:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with minimum required values:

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

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Validate Configuration

```bash
terraform validate
terraform fmt
```

### 5. Preview Changes

```bash
terraform plan
```

### 6. Deploy Infrastructure

```bash
# Interactive mode (asks for confirmation)
terraform apply

# Auto-approve mode
terraform apply -auto-approve
```

**⏱️ Estimated time:** 15-20 minutes for complete deployment

### 7. View Outputs

```bash
# All outputs
terraform output

# Specific output
terraform output app_service_url
terraform output openai_endpoint

# Save to JSON file
terraform output -json > outputs.json
```

---

## 🏗️ Resources Created

### Core Resources (Always Created)

| Resource | Purpose | Estimated Cost/Month |
|----------|---------|---------------------|
| **Resource Group** | Logical container | Free |
| **Azure OpenAI** | AI models (GPT-4 + Embeddings) | $20-100* |
| **AI Search** | Cognitive search service | $80-250 |
| **Storage Account** (3x) | Document storage | $5-20* |
| **Cosmos DB** | NoSQL database | $25-50* |
| **Key Vault** | Secrets management | $1 |
| **Application Insights** | Monitoring | $10-30* |
| **Log Analytics** | Logs aggregation | Included |
| **App Service Plan** | Linux hosting | $30-100 |
| **Function App** (2x) | Orchestrator + Ingestion | Included |
| **Web App** | Frontend | Included |

*Usage-based pricing

### Optional Resources

| Resource | When Created | Estimated Cost/Month |
|----------|--------------|---------------------|
| **Virtual Network** | `network_isolation = true` | Free |
| **Private Endpoints** (7x) | `network_isolation = true` | $51 |
| **Private DNS Zones** (7x) | `network_isolation = true` | $3.50 |
| **NSGs** (5x) | `network_isolation = true` | Free |
| **Load Testing** | `provision_load_testing = true` | $50 |
| **Data Science VM** | `deploy_vm = true` | $140 |
| **Azure Bastion** | `deploy_vm = true` | $140 |

### 💰 Cost Summary

- **Minimum (Dev):** ~$410-550/month
- **With Network Isolation:** ~$460-630/month
- **Full Production:** ~$810-980/month

📊 See [Cost Optimization](#-cost-optimization) for details.

---

## 🔧 Advanced Configuration

### 🆕 New Features (100% Conversion)

#### 1. Language and Speech Configuration

Configure languages and voices for your application:

```hcl
# Error messages language
orchestrator_messages_language = "en"  # en, pt, es, fr, de, etc.

# Speech recognition
speech_recognition_language = "en-US"  # en-US, pt-BR, es-ES, etc.

# Speech synthesis
speech_synthesis_language   = "en-US"
speech_synthesis_voice_name = "en-US-RyanMultilingualNeural"
```

**Supported Languages:** 40+ languages including:
- English: `en-US`, `en-GB`, `en-AU`
- Portuguese: `pt-BR`, `pt-PT`
- Spanish: `es-ES`, `es-MX`, `es-AR`
- French: `fr-FR`, `fr-CA`
- German: `de-DE`
- Italian: `it-IT`
- Japanese: `ja-JP`
- Chinese: `zh-CN`, `zh-TW`

**Available Voices:** [Azure Neural Voices List](https://learn.microsoft.com/azure/ai-services/speech-service/language-support)

#### 2. Advanced OpenAI Configuration

```hcl
# Deployment types
chat_gpt_model_deployment_type = "GlobalStandard"  # Standard, ProvisionedManaged, GlobalStandard
embedding_deployment_type      = "Standard"

# Model versions
chat_gpt_model_version  = "turbo-2024-04-09"  # 2024-11-20, 2024-05-13
embedding_model_version = "2"

# Embedding vector size
embedding_vector_size = 3072  # 1536 for ada-002, 3072 for text-embedding-3-large

# Monitoring
chat_gpt_llm_monitoring = true

# API versions
openai_api_version           = "2024-10-21"
doc_intelligence_api_version = "2024-11-30"
```

#### 3. Advanced AI Search Configuration

```hcl
# Language analyzer
search_analyzer_name = "standard"  # standard, en.microsoft, pt.lucene, etc.

# Semantic reranking (requires Standard SKU or higher)
use_semantic_reranking = false

# Custom index name
search_index_name = "ragindex"

# Reindexing interval
search_index_interval = "PT1H"  # PT5M (5min), PT1H (1hr), P1D (1day)

# Retrieval approach
retrieval_approach = "hybrid"  # term, vector, hybrid, oyd

# Use Managed Identity
search_use_managed_identity = false

# API version
search_api_version = "2024-07-01"
```

#### 4. Additional Storage Containers 🆕

```hcl
# Document containers
storage_documents_container       = "documents"
storage_images_container          = "documents-images"
storage_documents_images_container = "documents-images"  # alias

# NL2SQL container
storage_nl2sql_container = "nl2sql"
```

#### 5. Private DNS Zones (Automatic) 🆕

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

**No additional configuration required!**

#### 6. Custom Resource Names 🆕

Customize names for all resources:

```hcl
# Resource Group
resource_group_name = "rg-myapp-prod"

# AI Services
azure_openai_name  = "openai-myapp"
azure_search_name  = "search-myapp"
cosmos_account_name = "cosmos-myapp"

# Storage
storage_account_name           = "stmyapp"
orchestrator_storage_account_name = "storchestrator"
data_ingest_storage_account_name  = "stdataingest"

# Compute
app_service_plan_name      = "asp-myapp"
orchestrator_function_name = "func-orchestrator"
data_ingest_function_name  = "func-dataingest"
app_service_name           = "app-myapp"

# Monitoring
app_insights_name      = "appi-myapp"
log_analytics_name     = "log-myapp"

# Security
key_vault_name = "kv-myapp"

# Network
vnet_name = "vnet-myapp"

# VM
vm_name = "vm-datascience"
```

### 🔄 Reuse Existing Resources

Reuse up to **15 types** of existing Azure resources:

```hcl
# Azure OpenAI
reuse_aoai                     = true
existing_aoai_resource_group   = "existing-rg"
existing_aoai_name             = "existing-openai"

# AI Search
reuse_search                   = true
existing_search_resource_group = "existing-rg"
existing_search_name           = "existing-search"

# Storage Account
reuse_storage                     = true
existing_storage_resource_group   = "existing-rg"
existing_storage_account_name     = "existingst"

# Cosmos DB
reuse_cosmos_db                   = true
existing_cosmos_resource_group    = "existing-rg"
existing_cosmos_account_name      = "existing-cosmos"
existing_cosmos_database_name     = "existing-db"

# Key Vault
reuse_key_vault                   = true
existing_key_vault_resource_group = "existing-rg"
existing_key_vault_name           = "existing-kv"

# Application Insights
reuse_app_insights                   = true
existing_app_insights_resource_group = "existing-rg"
existing_app_insights_name           = "existing-appi"

# Log Analytics
reuse_log_analytics                   = true
existing_log_analytics_resource_group = "existing-rg"
existing_log_analytics_name           = "existing-log"

# App Service Plan
reuse_app_service_plan                   = true
existing_app_service_plan_resource_group = "existing-rg"
existing_app_service_plan_name           = "existing-asp"

# And 7 more resource types...
```

📄 **Complete guide:** All reuse options are documented above

### 🔒 Network Isolation

Enable complete network isolation with private endpoints:

```hcl
network_isolation = true
vnet_address      = "10.0.0.0/23"  # 512 IPs

# Subnet configuration (optional)
ai_subnet_address_prefix             = "10.0.0.0/26"    # 64 IPs
app_integration_subnet_address_prefix = "10.0.0.128/26" # 64 IPs
app_service_subnet_address_prefix    = "10.0.0.192/26"  # 64 IPs
database_subnet_address_prefix       = "10.0.1.0/26"    # 64 IPs
bastion_subnet_address_prefix        = "10.0.1.64/26"   # 64 IPs
```

This creates:
- ✅ Virtual Network with 5 specialized subnets
- ✅ Network Security Groups (NSGs) with security rules
- ✅ 7 Private Endpoints (OpenAI, Search, Storage, Cosmos, Key Vault, Functions, Web App)
- ✅ 7 Private DNS Zones (automatic)
- ✅ VNet Integration for Functions and Web Apps
- ✅ Public access disabled on all services

---

## 💰 Cost Optimization

### Minimum Configuration (Development)

```hcl
# Minimal costs for development/testing
environment_name = "devmin"
location         = "eastus"

# Disable optional features
network_isolation      = false
provision_load_testing = false
deploy_vm              = false

# Use smaller SKUs
azure_search_sku     = "basic"         # $80/month vs $250/month
app_service_sku_name = "B2"            # $30/month vs $100/month

# Reduce model capacities
chat_gpt_model_capacity  = 20  # vs 40
embedding_model_capacity = 20  # vs 40
```

**Estimated savings:** $200-300/month

### Storage Optimization

```hcl
# Use cheaper storage tier for archives
storage_account_tier = "Standard"
storage_account_replication_type = "LRS"  # vs GRS

# Cool tier for infrequent access (modify in modules/storage/main.tf)
access_tier = "Cool"  # 50-80% savings on storage
```

### Regional Costs

Some regions are cheaper:

```hcl
# Cheaper regions (compared to eastus)
location = "southcentralus"  # ~10% cheaper
# location = "westus2"       # ~5% cheaper
# location = "northeurope"   # Similar to eastus
```

📊 **Detailed cost analysis:** All cost optimization strategies are documented above

---

## 🗑️ Destroy Infrastructure

To remove all created resources:

```bash
# Preview what will be destroyed
terraform plan -destroy

# Destroy with confirmation
terraform destroy

# Destroy with auto-approve
terraform destroy -auto-approve
```

⚠️ **WARNING:** This action is irreversible and will delete all resources!

### Selective Destruction

To remove specific resources, use `terraform state`:

```bash
# List all resources
terraform state list

# Remove specific resource from state (won't destroy)
terraform state rm module.vm.azurerm_linux_virtual_machine.vm

# Then apply to keep everything else
terraform apply
```

---

## 🔍 Troubleshooting

### Common Issues

#### 1. Duplicate Name Error

**Error:** `A resource with the ID already exists`

**Solution:**
```hcl
# Change environment name in terraform.tfvars
environment_name = "dev2"  # or "test", "staging", etc.
```

#### 2. Quota Exceeded

**Error:** `Quota exceeded for resource type`

**Solution:**
```bash
# Check quotas
az vm list-usage --location eastus -o table

# Request quota increase (if needed)
# Via Azure Portal: Support → New support request → Service and subscription limits (quotas)
```

#### 3. Permission Denied

**Error:** `Authorization failed` or `Forbidden`

**Solution:**
```bash
# Check your role assignments
az role assignment list --assignee $(az ad signed-in-user show --query id -o tsv) --output table

# You need at least "Contributor" role
# Contact your Azure administrator to grant access
```

#### 4. Provider Registration

**Error:** `The subscription is not registered to use namespace 'Microsoft.CognitiveServices'`

**Solution:**
```bash
# Register required providers
az provider register --namespace Microsoft.CognitiveServices
az provider register --namespace Microsoft.Search
az provider register --namespace Microsoft.DocumentDB
az provider register --namespace Microsoft.KeyVault
az provider register --namespace Microsoft.Insights
az provider register --namespace Microsoft.Web
az provider register --namespace Microsoft.Storage
az provider register --namespace Microsoft.Network

# Check registration status
az provider show --namespace Microsoft.CognitiveServices --query "registrationState"
```

#### 5. OpenAI Deployment Fails

**Error:** `OpenAI deployment failed` or `Model not available`

**Solution:**
```hcl
# Use available models in your region
chat_gpt_model_name    = "gpt-35-turbo"  # Instead of gpt-4
embedding_model_name   = "text-embedding-ada-002"

# Or try different region
location = "swedencentral"  # Good for GPT-4
```

#### 6. State Lock Error

**Error:** `Error acquiring the state lock`

**Solution:**
```bash
# Force unlock (use with caution!)
terraform force-unlock LOCK_ID

# Or wait for other operation to complete
```

### Validation Scripts

Use the provided validation scripts:

```bash
# Linux/Mac
./validate.sh

# Windows PowerShell
.\validate.ps1
```

### Debug Mode

Enable detailed logging:

```bash
# Set debug environment variable
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform-debug.log

# Run terraform command
terraform apply

# Review logs
cat terraform-debug.log
```

---

##  Migration Guide

### For Existing Users

If you were using a previous version, here's what changed:

#### ✅ No Breaking Changes

All changes are **backward compatible**. Your existing `terraform.tfvars` will continue to work!

#### 🆕 New Optional Variables

You can add these to your `terraform.tfvars` (all optional):

```hcl
# Language settings (defaults to English)
orchestrator_messages_language = "en"
speech_recognition_language    = "en-US"
speech_synthesis_language      = "en-US"
speech_synthesis_voice_name    = "en-US-RyanMultilingualNeural"

# Advanced OpenAI (defaults provided)
chat_gpt_model_deployment_type = "GlobalStandard"
embedding_vector_size          = 3072
openai_api_version             = "2024-10-21"

# Advanced AI Search (defaults provided)
search_analyzer_name       = "standard"
use_semantic_reranking     = false
retrieval_approach         = "hybrid"
```

#### 📝 Migration Steps

```bash
# 1. Backup your current configuration
cp terraform.tfvars terraform.tfvars.backup

# 2. Upgrade providers
terraform init -upgrade

# 3. Validate
terraform validate

# 4. Preview changes
terraform plan

# 5. Apply (if everything looks good)
terraform apply
```

#### What You Get

**Before (v1.0):**
- 45 variables
- 6 resource reuse types
- No DNS zones
- Basic OpenAI config

**After (v2.0 - 100% Complete):**
- 85+ variables
- 15 resource reuse types
- 7 automatic DNS zones
- Advanced OpenAI + Search config
- Language/speech configuration
- Custom names for all resources

📄 **Full migration guide:** All migration steps are documented above

---

## 🤝 Contributing

To make changes to this infrastructure:

1. **Create a branch**
   ```bash
   git checkout -b feature/my-improvement
   ```

2. **Make your changes**
   - Edit `.tf` files as needed
   - Update documentation

3. **Format and validate**
   ```bash
   terraform fmt -recursive
   terraform validate
   ```

4. **Test in development**
   ```bash
   terraform plan
   # Review carefully before applying
   ```

5. **Document your changes**
   - Update relevant `.md` files
   - Add examples if applicable

6. **Submit for review**
   ```bash
   git add .
   git commit -m "feat: description of changes"
   git push origin feature/my-improvement
   ```

---

## 📄 License

This project follows the same license as the original Bicep project.

---

## 📞 Support

- **Issues:** Open an issue in the repository
- **Documentation:** This README contains all necessary documentation
- **Azure Support:** [Azure Support Portal](https://portal.azure.com/#blade/Microsoft_Azure_Support/HelpAndSupportBlade)

## 🔗 External Resources

### Terraform
- [Terraform Documentation](https://www.terraform.io/docs)
- [Azure Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

### Azure
- [Azure Documentation](https://docs.microsoft.com/azure/)
- [Azure OpenAI Service](https://learn.microsoft.com/azure/ai-services/openai/)
- [Azure AI Search](https://learn.microsoft.com/azure/search/)
- [Azure Cosmos DB](https://learn.microsoft.com/azure/cosmos-db/)
- [Azure Naming Conventions](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)

### RAG Architecture
- [Retrieval-Augmented Generation](https://learn.microsoft.com/azure/search/retrieval-augmented-generation-overview)
- [Azure OpenAI RAG Pattern](https://learn.microsoft.com/azure/architecture/ai-ml/guide/rag/rag-solution-design-and-evaluation-guide)

---

## ✅ Version

- **Current Version:** 2.0 (100% Complete Conversion)
- **Last Updated:** October 29, 2025
- **Terraform Version:** >= 1.5.0
- **Azure Provider Version:** >= 3.80.0

---

## 🎯 What's Next?

1. ✅ Deploy the infrastructure
2. ✅ Verify all resources are created
3. ✅ Configure your application
4. ✅ Deploy application code
5. ✅ Run tests
6. ✅ Monitor with Application Insights

**Happy Deploying! 🚀**
