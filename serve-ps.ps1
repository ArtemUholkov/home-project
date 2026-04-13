# Локальний HTTP сервер на чистому PowerShell (без Python/Node).
# Обслуговує поточну папку на http://localhost:8000

$port = 8000
$root = $PSScriptRoot

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")

try {
    $listener.Start()
} catch {
    Write-Host "❌ Не вдалось запустити сервер на порту $port" -ForegroundColor Red
    Write-Host "   Можливо порт зайнятий або треба права адміністратора." -ForegroundColor Yellow
    exit 1
}

Write-Host "🌐 Сервер запущено: http://localhost:$port" -ForegroundColor Green
Write-Host "   Папка: $root" -ForegroundColor DarkGray
Write-Host "   Ctrl+C щоб зупинити." -ForegroundColor DarkGray
Write-Host ""

Start-Process "http://localhost:$port/"

# MIME типи
$mimeTypes = @{
    ".html" = "text/html; charset=utf-8"
    ".htm"  = "text/html; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".md"   = "text/markdown; charset=utf-8"
    ".txt"  = "text/plain; charset=utf-8"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".png"  = "image/png"
    ".gif"  = "image/gif"
    ".webp" = "image/webp"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
    ".mp4"  = "video/mp4"
    ".webm" = "video/webm"
    ".mov"  = "video/quicktime"
}

try {
    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        $req = $ctx.Request
        $res = $ctx.Response

        try {
            # Декодуємо URL шлях (для кирилиці)
            $urlPath = [System.Uri]::UnescapeDataString($req.Url.AbsolutePath)
            if ($urlPath -eq "/") { $urlPath = "/index.html" }

            $filePath = Join-Path $root ($urlPath.TrimStart("/") -replace "/", "\")

            Write-Host "$($req.HttpMethod) $urlPath" -ForegroundColor DarkGray

            if (Test-Path $filePath -PathType Leaf) {
                $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
                $mime = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { "application/octet-stream" }

                $bytes = [System.IO.File]::ReadAllBytes($filePath)
                $res.ContentType = $mime
                $res.ContentLength64 = $bytes.Length
                $res.OutputStream.Write($bytes, 0, $bytes.Length)
            } else {
                $res.StatusCode = 404
                $msg = [System.Text.Encoding]::UTF8.GetBytes("404: $urlPath")
                $res.OutputStream.Write($msg, 0, $msg.Length)
            }
        } catch {
            Write-Host "⚠️  Помилка: $_" -ForegroundColor Red
            $res.StatusCode = 500
        } finally {
            $res.Close()
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
    Write-Host "`n🛑 Сервер зупинено." -ForegroundColor Yellow
}
