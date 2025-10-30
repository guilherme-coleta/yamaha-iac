# Quick Start Script for Azure Functions Deployment (PowerShell)
# Usage: .\deploy.ps1 [-AutoApprove]

param(
    [switch]$AutoApprove = $false
)

$ErrorActionPreference = "Stop"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

Write-ColorOutput "=== Azure Functions Deployment Script ===" "Green"
Write-ColorOutput "Creates 2 Functions: Orchestrator + Data Ingestion" "Cyan"
Write-Host ""

# Check if terraform.tfvars exists
if (-not (Test-Path "terraform.tfvars")) {
    Write-ColorOutput "terraform.tfvars not found. Creating from example..." "Yellow"
    Copy-Item "terraform.tfvars.example" "terraform.tfvars"
    Write-ColorOutput "Please edit terraform.tfvars with your configuration and run this script again." "Red"
    Write-ColorOutput "`nImportant: Set the Application Insights connection string and instrumentation key!" "Yellow"
    exit 1
}

# Initialize Terraform
Write-ColorOutput "[1/4] Initializing Terraform..." "Green"
terraform init

if ($LASTEXITCODE -ne 0) {
    Write-ColorOutput "Initialization failed." "Red"
    exit 1
}

# Validate configuration
Write-ColorOutput "[2/4] Validating configuration..." "Green"
terraform validate

if ($LASTEXITCODE -ne 0) {
    Write-ColorOutput "Validation failed. Please check your configuration." "Red"
    exit 1
}

# Plan
Write-ColorOutput "[3/4] Creating execution plan..." "Green"
terraform plan -out=tfplan

if ($LASTEXITCODE -ne 0) {
    Write-ColorOutput "Planning failed." "Red"
    exit 1
}

# Apply
if (-not $AutoApprove) {
    Write-Host ""
    Write-ColorOutput "Ready to create resources. Review the plan above." "Yellow"
    Write-ColorOutput "This will create:" "Cyan"
    Write-Host "  - 2 Azure Function Apps (Orchestrator + Data Ingestion)"
    Write-Host "  - 2 Storage Accounts"
    Write-Host "  - RBAC permissions (auto-configured)"
    $confirm = Read-Host "`nDo you want to proceed? (yes/no)"
    
    if ($confirm -ne "yes") {
        Write-ColorOutput "Deployment cancelled." "Red"
        exit 0
    }
}

Write-ColorOutput "[4/4] Applying changes..." "Green"
terraform apply tfplan

if ($LASTEXITCODE -ne 0) {
    Write-ColorOutput "Deployment failed." "Red"
    exit 1
}

# Display outputs
Write-Host ""
Write-ColorOutput "=== Deployment Complete ===" "Green"
Write-Host ""

terraform output deployment_summary

$orchestratorName = terraform output -raw orchestrator_function_name
$ingestionName = terraform output -raw ingestion_function_name
$resourceGroup = terraform output -raw resource_group_name
$orchestratorUrl = terraform output -raw orchestrator_function_url
$ingestionUrl = terraform output -raw ingestion_function_url

Write-Host ""
Write-ColorOutput "=== Next Steps ===" "Yellow"
Write-Host ""

Write-ColorOutput "1. Upload Orchestrator Function Code:" "Cyan"
Write-Host "   cd \path\to\orchestrator-code"
Write-Host "   Compress-Archive -Path * -DestinationPath orchestrator.zip -Force"
Write-Host "   az functionapp deployment source config-zip ``"
Write-Host "     --resource-group $resourceGroup ``"
Write-Host "     --name $orchestratorName ``"
Write-Host "     --src orchestrator.zip"

Write-Host ""
Write-ColorOutput "2. Upload Data Ingestion Function Code:" "Cyan"
Write-Host "   cd \path\to\ingestion-code"
Write-Host "   Compress-Archive -Path * -DestinationPath ingestion.zip -Force"
Write-Host "   az functionapp deployment source config-zip ``"
Write-Host "     --resource-group $resourceGroup ``"
Write-Host "     --name $ingestionName ``"
Write-Host "     --src ingestion.zip"

Write-Host ""
Write-ColorOutput "3. Test your functions:" "Cyan"
Write-Host "   Orchestrator: $orchestratorUrl"
Write-Host "   Ingestion: $ingestionUrl"

Write-Host ""
Write-ColorOutput "✓ Infrastructure deployed successfully!" "Green"
Write-ColorOutput "⚠ RBAC permissions may take 2-3 minutes to propagate." "Yellow"
Write-Host ""
