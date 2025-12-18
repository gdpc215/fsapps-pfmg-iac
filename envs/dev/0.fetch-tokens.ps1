# cd infra/envs/dev
# EXECUTE IN BASH
# powershell -File "..\..\..\scripts\fetch-tokens.ps1" -Environment dev -KeyVaultName "AKVT01EU2IASPDEV"
# powershell -File "..\..\..\scripts\fetch-tokens.ps1" -Environment prd -KeyVaultName "AKVT01EU2IASPPRD"
# 
# EXECUTE IN POWERSHELL
# ..\..\..\scripts\fetch-tokens.ps1 -Environment dev -KeyVaultName "AKVT01EU2IASPDEV"
# ..\..\..\scripts\fetch-tokens.ps1 -Environment prd -KeyVaultName "AKVT01EU2IASPPRD"

param(
  [Parameter(Mandatory=$true)][ValidateSet("dev","prd")] $Environment,
  [Parameter(Mandatory=$true)] $KeyVaultName
)

$ErrorActionPreference = "Stop"

$IaspSubscriptionId = "3d50f034-9811-44a4-8d8f-2ffd7e08595f"

# Switch to Subscription A (infra/KV)
az account set --subscription $IaspSubscriptionId | Out-Null

# Fetch tokens
$cf  = az keyvault secret show --vault-name $KeyVaultName --name "cloudflare-api-token" --query value -o tsv
$gh  = az keyvault secret show --vault-name $KeyVaultName --name "github-pat-token" --query value -o tsv

if (-not $cf -or -not $gh) { throw "Missing cloudflare-api-token or github-pat-token in $KeyVaultName" }

# Export for this session
$env:CLOUDFLARE_API_TOKEN = $cf
$env:GITHUB_TOKEN         = $gh

Write-Host "CLOUDFLARE_API_TOKEN = $($env:CLOUDFLARE_API_TOKEN.Substring(0,4))..."
Write-Host "GITHUB_TOKEN = $($env:GITHUB_TOKEN.Substring(0,4))..."
Write-Host "Exported CLOUDFLARE_API_TOKEN and GITHUB_TOKEN for $Environment from $KeyVaultName"