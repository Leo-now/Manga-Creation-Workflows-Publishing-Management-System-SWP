# Chay 1 lan sau khi clone / pull de nap secret local (KHONG push len GitHub)
# Usage: powershell -ExecutionPolicy Bypass -File scripts/setup-local-secrets.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

$mangaProject = Join-Path $root "Services\MangaPublishingSystem\MangaPublishingSystem.Presentation\MangaPublishingSystem.Presentation.csproj"
$gatewayProject = Join-Path $root "GatewayAPI\GatewayAPI.csproj"

Write-Host "Setting User Secrets for Manga Publishing Service..." -ForegroundColor Cyan

dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=localhost\SQL2022;Database=MangaPublishing;User Id=sa;Password=12345;TrustServerCertificate=True;Encrypt=False" --project $mangaProject
dotnet user-secrets set "Jwt:Key" "SuperSecretKeyForMangaPublishingSystemTokenValidationPurposeOnly!" --project $mangaProject
dotnet user-secrets set "EmailSettings:DefaultFromEmail" "tieuviem0607@gmail.com" --project $mangaProject
dotnet user-secrets set "EmailSettings:DefaultFromName" "Manga Publishing System" --project $mangaProject
dotnet user-secrets set "EmailSettings:SmtpServer" "smtp.gmail.com" --project $mangaProject
dotnet user-secrets set "EmailSettings:Port" "587" --project $mangaProject
dotnet user-secrets set "EmailSettings:Username" "tieuviem0607@gmail.com" --project $mangaProject
dotnet user-secrets set "EmailSettings:Password" "kbvj jsus mwec vdtr" --project $mangaProject
dotnet user-secrets set "EmailSettings:EnableSsl" "true" --project $mangaProject
dotnet user-secrets set "VnPay:TmnCode" "0NLJV3OJ" --project $mangaProject
dotnet user-secrets set "VnPay:HashSecret" "4W2N65NBLLT0XAM4ULPMXF5MPY3JC18C" --project $mangaProject
dotnet user-secrets set "VnPay:PaymentUrl" "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html" --project $mangaProject
dotnet user-secrets set "VnPay:QueryUrl" "https://sandbox.vnpayment.vn/merchant_webapi/api/transaction" --project $mangaProject
dotnet user-secrets set "VnPay:ReturnUrl" "http://localhost:5000/api/v1/wallets/deposit/return" --project $mangaProject
dotnet user-secrets set "VnPay:IpnUrl" "http://localhost:5000/api/v1/wallets/deposit/ipn" --project $mangaProject

Write-Host "Setting User Secrets for Gateway API..." -ForegroundColor Cyan

dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=localhost;Database=MangaPublishing;Trusted_Connection=True;TrustServerCertificate=True" --project $gatewayProject
dotnet user-secrets set "Jwt:Key" "SuperSecretKeyForMangaPublishingSystemTokenValidationPurposeOnly!" --project $gatewayProject

Write-Host ""
Write-Host "Done. Secrets saved locally only (not in git)." -ForegroundColor Green
Write-Host "Neu SQL Server khac (vd: localhost\SQL2022), sua ConnectionStrings trong User Secrets." -ForegroundColor Yellow
