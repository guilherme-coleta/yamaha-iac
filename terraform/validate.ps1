# validate.ps1 - Script para validar a configuração do Terraform antes do deploy

Write-Host "🔍 Iniciando validação do Terraform...`n" -ForegroundColor Cyan

$errors = 0
$warnings = 0

# Check if Terraform is installed
Write-Host "✓ Verificando instalação do Terraform... " -NoNewline
try {
    $version = (terraform --version 2>$null | Select-Object -First 1)
    Write-Host "OK" -ForegroundColor Green -NoNewline
    Write-Host " ($version)"
} catch {
    Write-Host "FALHOU" -ForegroundColor Red
    Write-Host "  Terraform não está instalado. Execute: winget install Hashicorp.Terraform"
    $errors++
}

# Check if Azure CLI is installed
Write-Host "✓ Verificando instalação do Azure CLI... " -NoNewline
try {
    $null = az --version 2>$null
    Write-Host "OK" -ForegroundColor Green
} catch {
    Write-Host "FALHOU" -ForegroundColor Red
    Write-Host "  Azure CLI não está instalado. Execute: winget install Microsoft.AzureCLI"
    $errors++
}

# Check Azure login
Write-Host "✓ Verificando login no Azure... " -NoNewline
try {
    $account = az account show --query name -o tsv 2>$null
    if ($account) {
        Write-Host "OK" -ForegroundColor Green -NoNewline
        Write-Host " ($account)"
    } else {
        throw
    }
} catch {
    Write-Host "FALHOU" -ForegroundColor Red
    Write-Host "  Execute: az login"
    $errors++
}

# Check if terraform.tfvars exists
Write-Host "✓ Verificando terraform.tfvars... " -NoNewline
if (Test-Path "terraform.tfvars") {
    Write-Host "OK" -ForegroundColor Green
    
    $content = Get-Content "terraform.tfvars" -Raw
    
    # Check required variables
    if ($content -notmatch 'principal_id\s*=\s*"[^"]+"') {
        Write-Host "  AVISO: principal_id não está definido" -ForegroundColor Yellow
        $warnings++
    }
    
    if ($content -notmatch 'environment_name\s*=\s*"[^"]+"') {
        Write-Host "  AVISO: environment_name não está definido" -ForegroundColor Yellow
        $warnings++
    }
} else {
    Write-Host "AVISO" -ForegroundColor Yellow
    Write-Host "  terraform.tfvars não encontrado. Copie de terraform.tfvars.example"
    $warnings++
}

# Check if .terraform directory exists
Write-Host "✓ Verificando inicialização do Terraform... " -NoNewline
if (Test-Path ".terraform") {
    Write-Host "OK" -ForegroundColor Green
} else {
    Write-Host "AVISO" -ForegroundColor Yellow
    Write-Host "  Execute: terraform init"
    $warnings++
}

# Format check
Write-Host "✓ Verificando formatação do código... " -NoNewline
$formatCheck = terraform fmt -check -recursive 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "OK" -ForegroundColor Green
} else {
    Write-Host "AVISO" -ForegroundColor Yellow
    Write-Host "  Execute: terraform fmt -recursive"
    $warnings++
}

# Validate configuration
if ($errors -eq 0) {
    Write-Host "✓ Validando configuração... " -NoNewline
    $validateOutput = terraform validate 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "OK" -ForegroundColor Green
    } else {
        Write-Host "FALHOU" -ForegroundColor Red
        Write-Host $validateOutput
        $errors++
    }
}

# Summary
Write-Host "`n=========================================" -ForegroundColor Cyan
if ($errors -eq 0 -and $warnings -eq 0) {
    Write-Host "✓ Validação completa! Tudo OK!" -ForegroundColor Green
    Write-Host "`nPróximos passos:"
    Write-Host "  1. terraform plan    # Ver o que será criado"
    Write-Host "  2. terraform apply   # Criar recursos"
} elseif ($errors -eq 0) {
    Write-Host "⚠ Validação completa com $warnings aviso(s)" -ForegroundColor Yellow
    Write-Host "Você pode prosseguir, mas revise os avisos acima."
} else {
    Write-Host "✗ Validação falhou com $errors erro(s) e $warnings aviso(s)" -ForegroundColor Red
    Write-Host "Corrija os erros antes de prosseguir."
    exit 1
}
Write-Host "=========================================" -ForegroundColor Cyan
