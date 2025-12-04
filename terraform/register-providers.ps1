# Script para registrar solo los Resource Providers necesarios
Write-Host "Registrando Resource Providers necesarios..." -ForegroundColor Green

$providers = @(
    "Microsoft.Storage",
    "Microsoft.Web", 
    "Microsoft.Insights",
    "Microsoft.Network",
    "Microsoft.Compute"
)

foreach ($provider in $providers) {
    Write-Host "Registrando $provider..." -ForegroundColor Yellow
    az provider register --namespace $provider
}

Write-Host ""
Write-Host "Listo! Ahora ejecuta: terraform plan" -ForegroundColor Green
