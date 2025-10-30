# Azure Functions - Independent Deployment Module

Este módulo Terraform cria **duas Azure Functions** (Orchestrator e Data Ingestion) de forma independente, replicando a estrutura das functions existentes mas com novos nomes. Inclui toda a configuração de RBAC automaticamente.

## 📋 O Que Este Módulo Faz

✅ Cria **2 Azure Functions**:
  - **Orchestrator Function**: Para orquestração de conversas
  - **Data Ingestion Function**: Para ingestão e processamento de documentos

✅ Cria **2 Storage Accounts** dedicadas (uma para cada function)

✅ Configura **RBAC automaticamente** para:
  - Azure OpenAI (acesso aos modelos)
  - Azure AI Search (leitura/escrita de índices)
  - Azure Storage (acesso a blobs)
  - Azure Cosmos DB (acesso a dados)
  - Azure Key Vault (acesso a secrets)

✅ Mantém **mesmas configurações** das functions originais

✅ Permite **deploy de código independente** (não gerenciado pelo Terraform)

## 🏗️ Arquitetura

```
terraform-compass/
├── 2x Azure Linux Function Apps
│   ├── func-orch-compass-001 (nova orchestrator)
│   └── func-ingest-compass-001 (nova ingestion)
├── 2x Storage Accounts
│   ├── storchcompass001
│   └── stingestcompass001
└── RBAC (configurado automaticamente)
    ├── OpenAI User
    ├── Search Reader/Contributor
    ├── Storage Blob Reader/Contributor
    ├── Cosmos DB Contributor
    └── Key Vault Secrets Get/List
```

**Reutiliza recursos existentes:**
- App Service Plan
- Key Vault
- Storage Account (documentos)
- Cosmos DB
- Azure AI Search
- Azure OpenAI
- Application Insights

## 🚀 Como Usar

### 1. Configure as Variáveis

```bash
cp terraform.tfvars.example terraform.tfvars
# Edite terraform.tfvars com suas configurações
```

**Variáveis obrigatórias:**
```hcl
# Nomes únicos para suas novas functions
orchestrator_function_name = "func-orch-compass-001"
orchestrator_storage_name  = "storchcompass001"
ingestion_function_name    = "func-ingest-compass-001"
ingestion_storage_name     = "stingestcompass001"

# Recursos existentes
resource_group_name   = "rg-gptragztachat"
app_service_plan_name = "appplan0-pttroylcn4av2"
key_vault_name        = "kv-pttroylcn4av2"
# ... (veja terraform.tfvars.example para mais)
```

### 2. Obter Application Insights Credentials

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

Adicione esses valores no `terraform.tfvars`.

### 3. Deploy da Infraestrutura

```bash
# Inicializar Terraform
terraform init

# Validar configuração
terraform validate

# Ver plano de execução
terraform plan

# Aplicar (criar recursos)
terraform apply
```

**⏱️ Tempo estimado:** 5-10 minutos

### 4. Configurar Secrets no Key Vault (Opcional)

**⚠️ Atenção:** OpenAI, Search e **Document Intelligence** usam **Managed Identity** (não precisam de API keys).

Apenas preencha os seguintes secrets se necessário:

```bash
# Blob Storage Connection String
az keyvault secret set \
  --vault-name kv-aicoe-001 \
  --name blob-storage-connection-string \
  --value "DefaultEndpointsProtocol=https;AccountName=strag0pttroylcn4av2;AccountKey=xxx;EndpointSuffix=core.windows.net"

# Cosmos DB Connection String
az keyvault secret set \
  --vault-name kv-aicoe-001 \
  --name cosmos-db-connection-string \
  --value "AccountEndpoint=https://xxx.documents.azure.com:443/;AccountKey=xxx;"

# Queue Connection String
az keyvault secret set \
  --vault-name kv-aicoe-001 \
  --name queue-connection-string \
  --value "DefaultEndpointsProtocol=https;AccountName=stingestaicoe001;AccountKey=xxx;EndpointSuffix=core.windows.net"
```

**✅ Já preenchido automaticamente:**
- `azure-webjobs-storage` (connection string da ingestion storage)

### 5. Upload do Código das Functions

#### Orchestrator Function

```bash
cd /path/to/orchestrator-code
zip -r orchestrator.zip .

az functionapp deployment source config-zip \
  --resource-group rg-gptragztachat \
  --name func-orch-compass-001 \
  --src orchestrator.zip
```

#### Data Ingestion Function

```bash
cd /path/to/ingestion-code
zip -r ingestion.zip .

az functionapp deployment source config-zip \
  --resource-group rg-gptragztachat \
  --name func-ingest-aicoe-001 \
  --src ingestion.zip
```

### 6. Verificar Deployment

```bash
# Ver outputs
terraform output

# Ver URLs das functions
terraform output orchestrator_function_url
terraform output ingestion_function_url

# Ver Principal IDs (para RBAC manual adicional, se necessário)
terraform output orchestrator_function_principal_id
terraform output ingestion_function_principal_id
```

## 📊 Outputs Disponíveis

```bash
# Orchestrator Function
terraform output orchestrator_function_url
terraform output orchestrator_function_name
terraform output orchestrator_function_principal_id
terraform output orchestrator_storage_name

# Data Ingestion Function
terraform output ingestion_function_url
terraform output ingestion_function_name
terraform output ingestion_function_principal_id
terraform output ingestion_storage_name

# Summary
terraform output deployment_summary
```

## � Permissões RBAC (Configuradas Automaticamente)

### Orchestrator Function

| Recurso | Role | Escopo |
|---------|------|--------|
| Azure OpenAI | Cognitive Services OpenAI User | OpenAI Service |
| Azure AI Search | Search Index Data Reader | Search Service |
| Azure Storage | Storage Blob Data Reader | Storage Account |
| Azure Cosmos DB | Cosmos DB Built-in Data Contributor | Cosmos Account |
| Azure Key Vault | Get, List Secrets | Key Vault |

### Data Ingestion Function

| Recurso | Role | Escopo |
|---------|------|--------|
| Azure OpenAI | Cognitive Services OpenAI User | OpenAI Service |
| Azure AI Search | Search Index Data Contributor | Search Service |
| Azure Storage | Storage Blob Data Contributor | Storage Account |
| Azure Cosmos DB | Cosmos DB Built-in Data Contributor | Cosmos Account |
| Azure Key Vault | Get, List Secrets | Key Vault |

## 🔧 Configurações Avançadas

### Habilitar VNet Integration

```hcl
enable_vnet_integration = true
vnet_subnet_id = "/subscriptions/xxx/resourceGroups/xxx/providers/Microsoft.Network/virtualNetworks/xxx/subnets/app-integration-subnet"
```

### Alterar Versão do Python

```hcl
python_version = "3.10"  # Opções: 3.8, 3.9, 3.10, 3.11
```

### Customizar Chunking Parameters

```hcl
chunk_num_tokens    = 1024
chunk_min_size      = 512
chunk_token_overlap = 256
```

## 📝 Exemplos de Uso

### Exemplo 1: Deploy Básico

```hcl
orchestrator_function_name = "func-orch-prod-001"
orchestrator_storage_name  = "storchprod001"
ingestion_function_name    = "func-ingest-prod-001"
ingestion_storage_name     = "stingestprod001"

resource_group_name   = "rg-gptragztachat"
app_service_plan_name = "appplan0-pttroylcn4av2"
# ... outras configurações ...

tags = {
  environment = "production"
  team        = "ai-platform"
}
```

### Exemplo 2: Deploy com VNet

```hcl
enable_vnet_integration = true
vnet_subnet_id = "/subscriptions/xxx/.../subnets/app-integration-subnet"
```

### Exemplo 3: Múltiplos Ambientes

Crie folders separados:

```
terraform-compass/
├── dev/
│   ├── main.tf -> ../main.tf (symlink)
│   ├── variables.tf -> ../variables.tf
│   ├── outputs.tf -> ../outputs.tf
│   └── terraform.tfvars (dev config)
├── staging/
│   └── terraform.tfvars (staging config)
└── prod/
    └── terraform.tfvars (prod config)
```

## 🗑️ Destruir Recursos

```bash
terraform destroy
```

⚠️ **Atenção**: Isso removerá as functions e storage accounts criadas por este módulo.

## ⚠️ Importante

1. **Storage Account Names**: Devem ser únicos globalmente
   - Apenas letras minúsculas e números
   - 3-24 caracteres

2. **Function App Names**: Devem ser únicos na região
   - Letras minúsculas, números e hífens
   - 2-60 caracteres

3. **Upload de Código**: Terraform cria apenas infraestrutura
   - Você deve fazer upload do código separadamente
   - Use Azure CLI, VS Code Extension, ou CI/CD

4. **Propagação de Permissões**: RBAC pode levar 2-3 minutos para propagar
   - Se tiver erros de autenticação, aguarde alguns minutos

5. **App Service Plan**: Deve existir previamente
   - Este módulo não cria o plan, apenas o reutiliza
   - Certifique-se que o plan suporta múltiplas functions

## 🔍 Troubleshooting

Veja [TROUBLESHOOTING.md](./TROUBLESHOOTING.md) para soluções de problemas comuns.

### Problemas Comuns

**Erro: Storage account name already exists**
```bash
# Escolha um nome diferente e único globalmente
orchestrator_storage_name = "storchcompass$(date +%s | tail -c 5)"
```

**Erro: Function não consegue acessar recursos**
```bash
# Aguarde 2-3 minutos para propagação de RBAC
# Verifique se as permissões foram aplicadas:
az role assignment list --assignee $(terraform output -raw orchestrator_function_principal_id)
```

**Erro: Application Insights connection string inválida**
```bash
# Obtenha novamente:
az monitor app-insights component show \
  --app appins0-pttroylcn4av2 \
  --resource-group rg-gptragztachat \
  --query connectionString -o tsv
```

## 📚 Estrutura do Código

```
terraform-compass/
├── main.tf                      # Recursos principais
├── variables.tf                 # Definições de variáveis
├── outputs.tf                   # Outputs
├── versions.tf                  # Versões do provider
├── terraform.tfvars.example     # Exemplo de configuração
├── README.md                    # Este arquivo
├── TROUBLESHOOTING.md           # Guia de troubleshooting
├── deploy.sh                    # Script de deploy (Linux/Mac)
├── deploy.ps1                   # Script de deploy (Windows)
└── .gitignore                   # Arquivos ignorados
```

## 🎯 Use Cases

1. **Criar functions para novo ambiente** (dev, staging, prod)
2. **Testar mudanças sem afetar functions existentes**
3. **Criar functions para diferentes projetos/equipes**
4. **Segregar cargas de trabalho** (different regions, compliance)
5. **Deploy gradual** (blue-green deployment pattern)

## 💡 Dicas

- Use nomes consistentes para facilitar identificação
- Adicione tags para organização e billing
- Monitore custos no Azure Cost Management
- Use Azure DevOps/GitHub Actions para automação
- Documente app settings customizados

## 📞 Suporte

Para problemas ou dúvidas:
1. Consulte [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
2. Revise os logs do Terraform: `terraform plan -out=tfplan`
3. Verifique Application Insights para erros de runtime
4. Consulte documentação do Azure Functions
