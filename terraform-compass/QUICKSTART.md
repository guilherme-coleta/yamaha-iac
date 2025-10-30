# 🚀 Quick Start Guide

## O Que Este Módulo Faz

Cria **2 Azure Functions** completas (réplicas das existentes):
- ✅ **Orchestrator Function** - Para orquestração de conversas
- ✅ **Data Ingestion Function** - Para processamento de documentos
- ✅ **RBAC configurado automaticamente** - Sem configuração manual
- ✅ **Mesmas configurações** das functions originais

## Passo a Passo (5 minutos)

### 1. Configure

```bash
cd terraform-compass
cp terraform.tfvars.example terraform.tfvars
```

Edite `terraform.tfvars` e defina nomes únicos:

```hcl
orchestrator_function_name = "func-orch-compass-001"
orchestrator_storage_name  = "storchcompass001"
ingestion_function_name    = "func-ingest-compass-001"
ingestion_storage_name     = "stingestcompass001"
```

### 2. Obtenha Application Insights Credentials

```bash
# Connection String
az monitor app-insights component show \
  --app appins0-pttroylcn4av2 \
  --resource-group rg-gptragztachat \
  --query connectionString -o tsv

# Instrumentation Key
az monitor app-insights component show \
  --app appins0-pttroylcn4av2 \
  --resource-group rg-gptragztachat \
  --query instrumentationKey -o tsv
```

Cole esses valores no `terraform.tfvars`.

### 3. Deploy

**Linux/Mac:**
```bash
./deploy.sh
```

**Windows:**
```powershell
.\deploy.ps1
```

**Ou manualmente:**
```bash
terraform init
terraform plan
terraform apply
```

### 4. Upload do Código

**Orchestrator:**
```bash
cd /path/to/orchestrator-code
zip -r orchestrator.zip .
az functionapp deployment source config-zip \
  --resource-group rg-gptragztachat \
  --name func-orch-compass-001 \
  --src orchestrator.zip
```

**Data Ingestion:**
```bash
cd /path/to/ingestion-code
zip -r ingestion.zip .
az functionapp deployment source config-zip \
  --resource-group rg-gptragztachat \
  --name func-ingest-compass-001 \
  --src ingestion.zip
```

### 5. Teste

```bash
# Ver URLs
terraform output orchestrator_function_url
terraform output ingestion_function_url

# Testar
curl $(terraform output -raw orchestrator_function_url)/api/health
```

## O Que Foi Criado

- ✅ 2 Azure Function Apps
- ✅ 2 Storage Accounts (uma para cada function)
- ✅ RBAC completo:
  - Azure OpenAI (acesso aos modelos)
  - Azure AI Search (leitura/escrita)
  - Azure Storage (blobs)
  - Azure Cosmos DB (dados)
  - Azure Key Vault (secrets)

## Recursos Reutilizados

- App Service Plan (compartilhado)
- Key Vault (existente)
- Storage Account para docs (existente)
- Cosmos DB (existente)
- Azure AI Search (existente)
- Azure OpenAI (existente)
- Application Insights (existente)

## Troubleshooting Rápido

**Storage account já existe?**
```hcl
# Use outro nome
orchestrator_storage_name = "storchcompass002"
```

**Function não acessa recursos?**
```bash
# Aguarde 2-3 minutos para RBAC propagar
```

**Erro no App Insights?**
```bash
# Obtenha novamente as credenciais
az monitor app-insights component show \
  --app appins0-pttroylcn4av2 \
  --resource-group rg-gptragztachat \
  --query "{connectionString:connectionString, instrumentationKey:instrumentationKey}"
```

## Próximos Passos

- 📖 Leia [README.md](./README.md) para detalhes completos
- 🔧 Consulte [TROUBLESHOOTING.md](./TROUBLESHOOTING.md) se tiver problemas
- 🎯 Customize `terraform.tfvars` conforme necessário

## Destruir Recursos

```bash
terraform destroy
```

⚠️ **Atenção**: Remove apenas as functions criadas por este módulo, não afeta resources existentes.

---

**Dúvidas?** Consulte a documentação completa no [README.md](./README.md)
