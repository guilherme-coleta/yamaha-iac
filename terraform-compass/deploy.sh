# Quick Start Script for Azure Functions Deployment
# Usage: ./deploy.sh

#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Azure Functions Deployment Script ===${NC}"
echo -e "${BLUE}Creates 2 Functions: Orchestrator + Data Ingestion${NC}\n"

# Check if terraform.tfvars exists
if [ ! -f "terraform.tfvars" ]; then
    echo -e "${YELLOW}terraform.tfvars not found. Creating from example...${NC}"
    cp terraform.tfvars.example terraform.tfvars
    echo -e "${RED}Please edit terraform.tfvars with your configuration and run this script again.${NC}"
    echo -e "\n${YELLOW}Important: Set the Application Insights connection string and instrumentation key!${NC}"
    exit 1
fi

# Initialize Terraform
echo -e "${GREEN}[1/4] Initializing Terraform...${NC}"
terraform init

# Validate configuration
echo -e "${GREEN}[2/4] Validating configuration...${NC}"
terraform validate

if [ $? -ne 0 ]; then
    echo -e "${RED}Validation failed. Please check your configuration.${NC}"
    exit 1
fi

# Plan
echo -e "${GREEN}[3/4] Creating execution plan...${NC}"
terraform plan -out=tfplan

# Apply
echo -e "\n${YELLOW}Ready to create resources. Review the plan above.${NC}"
echo -e "${BLUE}This will create:${NC}"
echo -e "  - 2 Azure Function Apps (Orchestrator + Data Ingestion)"
echo -e "  - 2 Storage Accounts"
echo -e "  - RBAC permissions (auto-configured)"
read -p "Do you want to proceed? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo -e "${RED}Deployment cancelled.${NC}"
    exit 0
fi

echo -e "${GREEN}[4/4] Applying changes...${NC}"
terraform apply tfplan

# Display outputs
echo -e "\n${GREEN}=== Deployment Complete ===${NC}\n"
terraform output deployment_summary

echo -e "\n${YELLOW}=== Next Steps ===${NC}\n"
echo -e "${BLUE}1. Upload Orchestrator Function Code:${NC}"
echo -e "   cd /path/to/orchestrator-code"
echo -e "   zip -r orchestrator.zip ."
echo -e "   az functionapp deployment source config-zip \\"
echo -e "     --resource-group $(terraform output -raw resource_group_name 2>/dev/null || echo 'YOUR_RG') \\"
echo -e "     --name $(terraform output -raw orchestrator_function_name 2>/dev/null || echo 'YOUR_ORCHESTRATOR') \\"
echo -e "     --src orchestrator.zip"

echo -e "\n${BLUE}2. Upload Data Ingestion Function Code:${NC}"
echo -e "   cd /path/to/ingestion-code"
echo -e "   zip -r ingestion.zip ."
echo -e "   az functionapp deployment source config-zip \\"
echo -e "     --resource-group $(terraform output -raw resource_group_name 2>/dev/null || echo 'YOUR_RG') \\"
echo -e "     --name $(terraform output -raw ingestion_function_name 2>/dev/null || echo 'YOUR_INGESTION') \\"
echo -e "     --src ingestion.zip"

echo -e "\n${BLUE}3. Test your functions:${NC}"
echo -e "   Orchestrator: $(terraform output -raw orchestrator_function_url 2>/dev/null || echo 'CHECK_OUTPUT')"
echo -e "   Ingestion: $(terraform output -raw ingestion_function_url 2>/dev/null || echo 'CHECK_OUTPUT')"

echo -e "\n${GREEN}✓ Infrastructure deployed successfully!${NC}"
echo -e "${YELLOW}⚠ RBAC permissions may take 2-3 minutes to propagate.${NC}\n"
