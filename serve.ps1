# Запускає локальний HTTP сервер у цій папці.
# Потрібен Python (встановлюється через winget install Python.Python.3.12)

$port = 8000
Write-Host "🌐 Запускаю локальний сервер на http://localhost:$port" -ForegroundColor Cyan
Write-Host "   Натисни Ctrl+C щоб зупинити." -ForegroundColor DarkGray
Write-Host ""

# Відкрити у браузері через 1 секунду
Start-Job -ScriptBlock {
    param($p)
    Start-Sleep -Seconds 1
    Start-Process "http://localhost:$p"
} -ArgumentList $port | Out-Null

# Спробуємо Python (найпоширеніший варіант)
try {
    python -m http.server $port
} catch {
    Write-Host "❌ Python не знайдено." -ForegroundColor Red
    Write-Host "Встанови через: winget install Python.Python.3.12" -ForegroundColor Yellow
    Write-Host "Або відкрий сайт через GitHub Pages (онлайн)." -ForegroundColor Yellow
}
