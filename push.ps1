# Швидкий push змін у GitHub
# Використання: .\push.ps1 "коротке повідомлення"
# Якщо без параметра — візьме дефолтне

param(
    [string]$Message = "update"
)

Write-Host "📦 Додаю файли..." -ForegroundColor Cyan
git add .

Write-Host "💾 Комічу: $Message" -ForegroundColor Cyan
git commit -m "$Message"

Write-Host "🚀 Пушу на GitHub..." -ForegroundColor Cyan
git push

Write-Host "✅ Готово. Сайт оновиться за ~30-60 сек: перевір https://<твій-username>.github.io/home-project/" -ForegroundColor Green
