# Troubleshooting Guide

Este guia ajuda a resolver problemas comuns ao usar este módulo Terraform para criar Azure Functions.

## 🔍 Problemas Comuns

### 1. Nome da Storage Account já existe

**Erro:**
```
Error: A resource with the ID "/subscriptions/.../storageAccounts/stmyfunction" already exists
```

**Solução:**
- Storage Account names devem ser únicos globalmente
- Escolha um nome diferente em `terraform.tfvars`
- Use apenas letras minúsculas e números (3-24 caracteres)

```hcl
storage_account_name = "stmyfunc$(date +%s)"  # Adiciona timestamp
```

### 2. Nome da Function App já existe

**Erro:**
```
Error: A resource with the ID "/subscriptions/.../sites/func-myfunction" already exists
```

**Solução:**
- Function App names devem ser únicos na região
- Escolha um nome diferente em `terraform.tfvars`
- Use letras minúsculas, números e hífens (2-60 caracteres)

```hcl
function_app_name = "func-myfunction-${random_id}"
```

### 3. App Service Plan não encontrado

**Erro:**
```
Error: App Service Plan "appplan0-xxx" was not found
```

**Solução:**
- Verifique se o nome do App Service Plan está correto
- Confirme que ele existe no resource group especificado

```bash
az appservice plan list --resource-group rg-gptragztachat --output table
```

### 4. Erros de autenticação/permissão

**Erro:**
```
Error: insufficient permissions to create resources
```

**Solução:**
- Verifique se você está autenticado no Azure CLI
- Confirme que tem permissões de Contributor no resource group

```bash
az login
az account show
az account set --subscription "subscription-id"
```

### 5. Application Insights não encontrado

**Erro:**
```
Function app cannot find Application Insights
```

**Solução:**
- Verifique se `app_insights_connection_string` está correto
- Obtenha a connection string correta:

```bash
az monitor app-insights component show \
  --app appins0-pttroylcn4av2 \
  --resource-group rg-gptragztachat \
  --query connectionString -o tsv
```

### 6. Erro ao fazer upload do código

**Erro:**
```
Error: Deployment failed with status code 401/403
```

**Solução:**
- Aguarde alguns minutos após criar a function (propagação de recursos)
- Verifique se você tem permissões corretas
- Tente novamente com autenticação:

```bash
az login
az account set --subscription "subscription-id"
az functionapp deployment source config-zip ...
```

### 7. VNet Integration falha

**Erro:**
```
Error: The subnet is not valid for function app integration
```

**Solução:**
- Verifique se a subnet foi delegada para `Microsoft.Web/serverFarms`
- Confirme que a subnet tem espaço de endereços suficiente
- A subnet precisa estar na mesma região da function

```bash
az network vnet subnet update \
  --resource-group rg-gptragztachat \
  --vnet-name aivnet0-pttroylcn4av2 \
  --name app-integration-subnet \
  --delegations Microsoft.Web/serverFarms
```

### 8. Function não inicia / Cold Start

**Problema:**
- Function demora muito para responder
- Timeout na primeira execução

**Solução:**
- Isso é normal (cold start)
- Configure `AlwaysOn` (requer plan Premium ou maior)
- Considere usar plan ElasticPremium
- Otimize o código da function

### 9. Erro de validação do Terraform

**Erro:**
```
Error: Invalid function argument / Invalid value for variable
```

**Solução:**
- Revise `terraform.tfvars` para variáveis obrigatórias
- Verifique o formato dos valores:
  - `python_version`: "3.8", "3.9", "3.10", ou "3.11"
  - `storage_account_name`: apenas letras minúsculas e números
  - `function_app_name`: letras minúsculas, números e hífens

### 10. Permissões de Managed Identity

**Erro:**
```
Function cannot access Key Vault/Storage/Cosmos DB
```

**Solução:**
- Execute o script de configuração RBAC:

```bash
# Linux/Mac
./configure-rbac.sh

# Windows
.\configure-rbac.ps1
```

- Aguarde 2-3 minutos para propagação de permissões
- Verifique as permissões manualmente:

```bash
# Obter Principal ID
PRINCIPAL_ID=$(terraform output -raw function_app_principal_id)

# Verificar role assignments
az role assignment list --assignee $PRINCIPAL_ID --output table
```

## 🛠️ Comandos Úteis para Debug

### Verificar estado do Terraform

```bash
terraform state list
terraform state show azurerm_linux_function_app.main
```

### Verificar logs da Function

```bash
az functionapp log tail \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat
```

### Verificar configurações da Function

```bash
az functionapp config appsettings list \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat \
  --output table
```

### Verificar status da Function

```bash
az functionapp show \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat \
  --query "{name:name, state:state, defaultHostName:defaultHostName}"
```

### Reiniciar a Function

```bash
az functionapp restart \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat
```

### Verificar conectividade VNet

```bash
az functionapp vnet-integration list \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat
```

## 🔧 Validação Passo a Passo

### 1. Validar configuração antes do deploy

```bash
# Validar sintaxe
terraform fmt -check

# Validar configuração
terraform validate

# Ver o que será criado
terraform plan
```

### 2. Validar após o deploy

```bash
# Verificar outputs
terraform output

# Testar URL da function
curl $(terraform output -raw function_app_url)

# Verificar managed identity
PRINCIPAL_ID=$(terraform output -raw function_app_principal_id)
az ad sp show --id $PRINCIPAL_ID
```

### 3. Validar código da function

```bash
# Verificar deployment
az functionapp deployment list-publishing-credentials \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat

# Verificar funções disponíveis
az functionapp function list \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat
```

## 📝 Logs e Diagnóstico

### Application Insights

1. Acesse o Portal Azure
2. Navegue até Application Insights
3. Vá em "Logs" ou "Transaction search"
4. Use queries KQL:

```kql
traces
| where cloud_RoleName == "func-myfunction-dev-001"
| order by timestamp desc
| take 100

exceptions
| where cloud_RoleName == "func-myfunction-dev-001"
| order by timestamp desc
```

### Function App Logs

```bash
# Stream logs em tempo real
az functionapp log tail \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat

# Download logs
az functionapp log download \
  --name func-myfunction-dev-001 \
  --resource-group rg-gptragztachat \
  --log-file function-logs.zip
```

## 🆘 Quando Pedir Ajuda

Se nenhuma das soluções acima funcionar, reúna as seguintes informações:

1. Saída do comando `terraform plan`
2. Saída completa do erro
3. Versão do Terraform: `terraform version`
4. Versão do Azure CLI: `az version`
5. Configurações (sem dados sensíveis):

```bash
# Remover dados sensíveis antes de compartilhar
grep -v "connection_string\|instrumentation_key" terraform.tfvars
```

6. Logs da function (se aplicável)
7. Screenshots do Portal Azure (se relevante)

## 📚 Recursos Adicionais

- [Azure Functions Troubleshooting](https://docs.microsoft.com/azure/azure-functions/functions-diagnostics)
- [Terraform Azure Provider Issues](https://github.com/hashicorp/terraform-provider-azurerm/issues)
- [Azure CLI Troubleshooting](https://docs.microsoft.com/cli/azure/troubleshooting)
