#!/bin/bash
# validate.sh - Script para validar a configuração do Terraform antes do deploy

echo "🔍 Iniciando validação do Terraform..."
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

errors=0
warnings=0

# Check if Terraform is installed
echo -n "✓ Verificando instalação do Terraform... "
if command -v terraform &> /dev/null; then
    version=$(terraform --version | head -n1)
    echo -e "${GREEN}OK${NC} ($version)"
else
    echo -e "${RED}FALHOU${NC}"
    echo "  Terraform não está instalado. Execute: winget install Hashicorp.Terraform"
    ((errors++))
fi

# Check if Azure CLI is installed
echo -n "✓ Verificando instalação do Azure CLI... "
if command -v az &> /dev/null; then
    version=$(az --version | head -n1)
    echo -e "${GREEN}OK${NC}"
else
    echo -e "${RED}FALHOU${NC}"
    echo "  Azure CLI não está instalado. Execute: winget install Microsoft.AzureCLI"
    ((errors++))
fi

# Check Azure login
echo -n "✓ Verificando login no Azure... "
if az account show &> /dev/null; then
    account=$(az account show --query name -o tsv)
    echo -e "${GREEN}OK${NC} ($account)"
else
    echo -e "${RED}FALHOU${NC}"
    echo "  Execute: az login"
    ((errors++))
fi

# Check if terraform.tfvars exists
echo -n "✓ Verificando terraform.tfvars... "
if [ -f "terraform.tfvars" ]; then
    echo -e "${GREEN}OK${NC}"
    
    # Check required variables
    if ! grep -q 'principal_id.*=.*".*"' terraform.tfvars; then
        echo -e "  ${YELLOW}AVISO:${NC} principal_id não está definido"
        ((warnings++))
    fi
    
    if ! grep -q 'environment_name.*=.*".*"' terraform.tfvars; then
        echo -e "  ${YELLOW}AVISO:${NC} environment_name não está definido"
        ((warnings++))
    fi
else
    echo -e "${YELLOW}AVISO${NC}"
    echo "  terraform.tfvars não encontrado. Copie de terraform.tfvars.example"
    ((warnings++))
fi

# Check if .terraform directory exists
echo -n "✓ Verificando inicialização do Terraform... "
if [ -d ".terraform" ]; then
    echo -e "${GREEN}OK${NC}"
else
    echo -e "${YELLOW}AVISO${NC}"
    echo "  Execute: terraform init"
    ((warnings++))
fi

# Format check
echo -n "✓ Verificando formatação do código... "
if terraform fmt -check -recursive &> /dev/null; then
    echo -e "${GREEN}OK${NC}"
else
    echo -e "${YELLOW}AVISO${NC}"
    echo "  Execute: terraform fmt -recursive"
    ((warnings++))
fi

# Validate configuration
if [ $errors -eq 0 ]; then
    echo -n "✓ Validando configuração... "
    if terraform validate &> /dev/null; then
        echo -e "${GREEN}OK${NC}"
    else
        echo -e "${RED}FALHOU${NC}"
        terraform validate
        ((errors++))
    fi
fi

# Summary
echo ""
echo "========================================="
if [ $errors -eq 0 ] && [ $warnings -eq 0 ]; then
    echo -e "${GREEN}✓ Validação completa! Tudo OK!${NC}"
    echo ""
    echo "Próximos passos:"
    echo "  1. terraform plan    # Ver o que será criado"
    echo "  2. terraform apply   # Criar recursos"
elif [ $errors -eq 0 ]; then
    echo -e "${YELLOW}⚠ Validação completa com $warnings aviso(s)${NC}"
    echo "Você pode prosseguir, mas revise os avisos acima."
else
    echo -e "${RED}✗ Validação falhou com $errors erro(s) e $warnings aviso(s)${NC}"
    echo "Corrija os erros antes de prosseguir."
    exit 1
fi
echo "========================================="
