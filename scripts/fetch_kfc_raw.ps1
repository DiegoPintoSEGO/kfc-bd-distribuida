$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$BaseDir = Split-Path -Parent $PSScriptRoot
$RawDir = Join-Path $PSScriptRoot "raw_assets"
$RawCats = Join-Path $RawDir "categories"
$RawProds = Join-Path $RawDir "products"
$RawExtras = Join-Path $RawDir "extras"

New-Item -ItemType Directory -Force -Path $RawDir, $RawCats, $RawProds, $RawExtras | Out-Null
Remove-Item (Join-Path $PSScriptRoot "test_img.png") -ErrorAction SilentlyContinue

$Headers = @{
    "account" = "1"
    "Platform" = "web"
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
}
$ApiBase = "https://kfc-ec-web.api.x-mart.io"
$StoreId = "6158"
$CatalogueId = "3"
$ChannelId = "3"

function Get-Slug([string]$text) {
    if (-not $text) { return "item" }
    $norm = $text.Normalize([Text.NormalizationForm]::FormD)
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $norm.ToCharArray()) {
        if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($ch) -ne [Globalization.UnicodeCategory]::NonSpacingMark) {
            [void]$sb.Append($ch)
        }
    }
    $ascii = $sb.ToString().ToLowerInvariant()
    $slug = ($ascii -replace '[^a-z0-9]+', '-').Trim('-')
    if (-not $slug) { return "item" }
    return $slug
}

function Save-RawImage([string]$url, [string]$destPath) {
    if (-not $url) { return $false }
    if ((Test-Path $destPath) -and ((Get-Item $destPath).Length -gt 2000)) { return $true }
    try {
        Invoke-WebRequest -Uri $url -OutFile $destPath -TimeoutSec 20 -UseBasicParsing
        return $true
    } catch {
        Write-Warning "Failed image $url : $_"
        return $false
    }
}

Write-Output "=== Fetching KFC Ecuador Categories ==="
$catsResp = Invoke-RestMethod -Uri "$ApiBase/v2/store/categories?accountId=1&vendorId=1&storeId=$StoreId&channelId=$ChannelId&catalogueId=$CatalogueId" -Headers $Headers -TimeoutSec 20
$categories = $catsResp.data

$catalogExport = @{
    categories = @()
    wizardQuestions = @()
}

$skipCats = @("CUPONES REWARDS", "UPSELL PICKUP", "CUPONES APP PCK", "PROMOCIONES PCK - LLEVAR")

$idx = 0
foreach ($cat in $categories) {
    $cname = ($cat.name + "").Trim()
    if (-not $cname -or ($skipCats -contains $cname.ToUpperInvariant())) { continue }
    $idx++
    $cslug = Get-Slug $cname
    $cImgUrl = $null
    if ($cat.images -and $cat.images.Count -gt 0) {
        $cImgUrl = ($cat.images | Where-Object { $_.url } | Select-Object -First 1).url
    }
    $cRawFile = ""
    if ($cImgUrl) {
        $f = Join-Path $RawCats "$cslug.png"
        if (Save-RawImage $cImgUrl $f) { $cRawFile = $f }
    }

    $prodUrl = "$ApiBase/api/v3/productsBy?accountId=1&vendorId=1&storeId=$StoreId&channelId=$ChannelId&catalogueId=$CatalogueId&categoryId=$($cat.categoryId)&orderBy=predefined&orderMethod=asc&size=30&page=1"
    $prods = @()
    try {
        $pResp = Invoke-RestMethod -Uri $prodUrl -Headers $Headers -TimeoutSec 20
        if ($pResp.data) { $prods = $pResp.data }
    } catch {
        Write-Warning "Failed products for $cname : $_"
    }

    $prodsList = @()
    foreach ($p in $prods) {
        $prodId = "$($p.productId)"
        $pname = ($p.name + "").Trim()
        $pslug = "$prodId-$(Get-Slug $pname)"
        $pImgUrl = $null
        if ($p.images -and $p.images.Count -gt 0) {
            $pImgUrl = ($p.images | Where-Object { $_.url } | Select-Object -First 1).url
        }
        $pRawFile = ""
        if ($pImgUrl) {
            $pf = Join-Path $RawProds "$pslug.png"
            if (Save-RawImage $pImgUrl $pf) { $pRawFile = $pf }
        }
        $prodsList += @{
            productId = $prodId
            name = $pname
            description = ($p.description + "").Trim()
            prices = $p.prices
            rawFile = $pRawFile
            slug = $pslug
        }
    }

    $catalogExport.categories += @{
        categoryId = $cat.categoryId
        name = $cname
        slug = $cslug
        order = $idx
        rawFile = $cRawFile
        products = $prodsList
    }
    Write-Output "[CAT $idx] $cname -> $($prodsList.Count) products"
}

Write-Output "=== Fetching Official Wizard Modifiers & Drink Assets ==="
$detResp = Invoke-RestMethod -Uri "$ApiBase/v1/products/264657?accountId=1&vendorId=1&storeId=$StoreId&channelId=$ChannelId&catalogueId=$CatalogueId&categoryId=F062A35E-5B1E-F111-88A9-D5B6EC9FC157" -Headers $Headers -TimeoutSec 20
if ($detResp.data -and $detResp.data.questions) {
    foreach ($q in $detResp.data.questions) {
        $qname = ($q.name + "").Trim()
        $qslug = Get-Slug $qname
        $ansOut = @()
        foreach ($a in $q.answers) {
            $aname = ($a.name + "").Trim()
            $aslug = "$qslug-$(Get-Slug $aname)"
            $aImgUrl = $null
            if ($a.images -and $a.images.Count -gt 0) {
                $aImgUrl = ($a.images | Where-Object { $_.url } | Select-Object -First 1).url
            }
            $aRawFile = ""
            if ($aImgUrl) {
                $af = Join-Path $RawExtras "$aslug.png"
                if (Save-RawImage $aImgUrl $af) { $aRawFile = $af }
            }
            $ansOut += @{
                name = $aname
                description = ($a.description + "").Trim()
                prices = $a.prices
                rawFile = $aRawFile
                slug = $aslug
            }
        }
        $catalogExport.wizardQuestions += @{
            name = $qname
            min = $q.min
            max = $q.max
            answers = $ansOut
        }
        Write-Output "[MODIFIER] $qname -> $($ansOut.Count) answers"
    }
}

$rawJsonPath = Join-Path $RawDir "raw_catalog.json"
$catalogExport | ConvertTo-Json -Depth 10 | Set-Content -Path $rawJsonPath -Encoding UTF8
Write-Output "=== Saved raw_catalog.json ==="
