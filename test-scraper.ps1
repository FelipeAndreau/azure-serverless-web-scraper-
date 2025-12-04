# Script para probar el Azure Scraper
Write-Host "🧪 Testing Azure Scraper Functions..." -ForegroundColor Cyan
Write-Host ""

$functionUrl = "https://scraper-func-yw67ocf2.azurewebsites.net"

# Test 1: Health Check
Write-Host "1️⃣  Testing Health Endpoint..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "$functionUrl/api/health"
    Write-Host "✅ Health Check: " -NoNewline -ForegroundColor Green
    Write-Host "$($health.status) at $($health.timestamp)"
    Write-Host ""
} catch {
    Write-Host "❌ Health Check Failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

# Test 2: Simple Scraping
Write-Host "2️⃣  Testing Scraper - Simple Quote..." -ForegroundColor Yellow
$body = @{
    url = "https://quotes.toscrape.com"
    selectors = @{
        quote = ".quote:first-child .text"
        author = ".quote:first-child .author"
    }
} | ConvertTo-Json

try {
    Write-Host "Scraping: https://quotes.toscrape.com" -ForegroundColor Gray
    $result = Invoke-RestMethod -Method Post `
        -Uri "$functionUrl/api/scrape" `
        -Body $body `
        -ContentType "application/json"

    Write-Host "✅ Scraping Success!" -ForegroundColor Green
    Write-Host "Quote: " -NoNewline -ForegroundColor Cyan
    Write-Host $result.data.quote
    Write-Host "Author: " -NoNewline -ForegroundColor Cyan
    Write-Host $result.data.author
    Write-Host "Execution Path: " -NoNewline -ForegroundColor Cyan
    Write-Host $result.execution_path
    Write-Host ""
} catch {
    Write-Host "❌ Scraping Failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

# Test 3: Multiple Elements
Write-Host "3️⃣  Testing Scraper - Multiple Selectors..." -ForegroundColor Yellow
$body2 = @{
    url = "https://example.com"
    selectors = @{
        title = "h1"
        description = "p"
    }
} | ConvertTo-Json

try {
    Write-Host "Scraping: https://example.com" -ForegroundColor Gray
    $result2 = Invoke-RestMethod -Method Post `
        -Uri "$functionUrl/api/scrape" `
        -Body $body2 `
        -ContentType "application/json"

    Write-Host "✅ Scraping Success!" -ForegroundColor Green
    Write-Host "Title: " -NoNewline -ForegroundColor Cyan
    Write-Host $result2.data.title
    Write-Host "Description: " -NoNewline -ForegroundColor Cyan
    Write-Host $result2.data.description
    Write-Host ""
} catch {
    Write-Host "❌ Scraping Failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

Write-Host "🎉 Tests Completed!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 View logs in Azure Portal:" -ForegroundColor Cyan
Write-Host "https://portal.azure.com → scraper-func-yw67ocf2 → Logs" -ForegroundColor Gray
