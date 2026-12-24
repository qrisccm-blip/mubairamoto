# Reads images\cars\<category>\<car folder>\info.txt and writes cars-data.js
$root = Join-Path $PSScriptRoot "images\cars"
$out  = Join-Path $PSScriptRoot "cars-data.js"
# Shrink very large photos (phone photos are huge and slow the site down). Originals are copied to ..\mubaira-originals first.
$ResizeImages = $true
$MaxWidth = 1600
$Quality = 82
if ($ResizeImages) {
  Add-Type -AssemblyName System.Drawing
  $imgRoot = Join-Path $PSScriptRoot "images"
  $bak = Join-Path (Split-Path $PSScriptRoot -Parent) "mubaira-originals"
  $jpgCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
  $encP = New-Object System.Drawing.Imaging.EncoderParameters(1)
  $encP.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]$Quality)
  $shrunk = 0
  foreach ($pf in (Get-ChildItem $imgRoot -Recurse -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png)$' })) {
    try {
      $src = [System.Drawing.Image]::FromFile($pf.FullName)
      if ($src.Width -le $MaxWidth -and $src.Height -le $MaxWidth) { $src.Dispose(); continue }
      if ($src.PropertyIdList -contains 0x0112) {
        $o = [int]$src.GetPropertyItem(0x0112).Value[0]
        if ($o -eq 3) { $src.RotateFlip([System.Drawing.RotateFlipType]::Rotate180FlipNone) }
        elseif ($o -eq 6) { $src.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipNone) }
        elseif ($o -eq 8) { $src.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipNone) }
      }
      $scale = [math]::Min(1.0, $MaxWidth / [double][math]::Max($src.Width, $src.Height))
      $nw = [int][math]::Round($src.Width * $scale); $nh = [int][math]::Round($src.Height * $scale)
      $bmp = New-Object System.Drawing.Bitmap($nw, $nh)
      $gfx = [System.Drawing.Graphics]::FromImage($bmp)
      $gfx.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
      $gfx.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
      $gfx.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
      $gfx.DrawImage($src, 0, 0, $nw, $nh)
      $gfx.Dispose(); $src.Dispose()
      $rel = $pf.FullName.Substring($PSScriptRoot.Length).TrimStart('\')
      $dest = Join-Path $bak $rel
      if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null; Copy-Item $pf.FullName $dest }
      $tmp = $pf.FullName + ".tmp"
      if ($pf.Extension -match 'png') { $bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png) } else { $bmp.Save($tmp, $jpgCodec, $encP) }
      $bmp.Dispose()
      Move-Item $tmp $pf.FullName -Force
      $shrunk++
    } catch { Write-Host "Could not shrink $($pf.Name): $($_.Exception.Message)" }
  }
  if ($shrunk -gt 0) { Write-Host "Shrunk $shrunk large photos. Originals are kept in $bak" }
}

$groups = @(
  @{path="family";            g="family";   sub=$null;       type="Family car"},
  @{path="everyday";          g="everyday"; sub=$null;       type="Everyday car"},
  @{path="business\transport";g="business"; sub="transport"; type="Transport vehicle"},
  @{path="business\trucks";   g="business"; sub="trucks";    type="Truck"},
  @{path="steals";             g="steal";    sub=$null;       type="Special price"}
)
function Num($v) { $d = "$v" -replace '[^\d]', ''; if ($d) { [int]$d } else { 0 } }
$cars = @()
foreach ($grp in $groups) {
  $p = Join-Path $root $grp.path
  if (-not (Test-Path $p)) { continue }
  foreach ($dir in (Get-ChildItem $p -Directory | Where-Object { $_.Name -notlike '_*' } | Sort-Object Name)) {
    $info = @{}
    $f = Join-Path $dir.FullName "info.txt"
    if (Test-Path $f) {
      Get-Content $f | ForEach-Object { if ($_ -match '^\s*([^=#]+?)\s*=\s*(.*)$') { $info[$matches[1].Trim().ToLower()] = $matches[2].Trim() } }
    }
    $year = 0; $make = ($dir.Name -split ' ')[0]
    if ($dir.Name -match '^(\d{4})\s+(\S+)') { $year = [int]$matches[1]; $make = $matches[2] }
    $type = if ($info['type']) { $info['type'] } else { $grp.type }
    $base = "images/cars/" + ($grp.path -replace '\\', '/') + "/" + $dir.Name + "/"
    $files = @(Get-ChildItem $dir.FullName -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|webp)$' } | Sort-Object @{Expression={ if ($_.BaseName -eq 'main') { 0 } else { 1 } }}, Name | ForEach-Object { $base + $_.Name })
    $first = if ($files.Count -gt 0) { $files[0] } else { $base + "main.jpg" }
    $cars += [ordered]@{
      g = $grp.g; sub = $grp.sub; type = $type; name = $dir.Name; make = $make; year = $year
      km = (Num $info['km']); bf = (Num $info['price']); m = (Num $info['sold_month']); y = (Num $info['sold_year'])
      usual = (Num $info['usual']); tag = $info['tag']; country = $info['country']; color = $info['color']; transmission = $info['transmission']; fuel = $info['fuel']; engine = $info['engine']; seats = $info['seats']; desc = $info['description']
      img = $first; imgs = [string[]]$files
    }
  }
}
$json = if ($cars.Count -eq 0) { "[]" } else { ConvertTo-Json -InputObject @($cars) -Depth 3 }
function Read-Info($path) {
  $h = @{}
  $f = Join-Path $path "info.txt"
  if (Test-Path $f) { Get-Content $f | ForEach-Object { if ($_ -match '^\s*([^=#]+?)\s*=\s*(.*)$') { $h[$matches[1].Trim().ToLower()] = $matches[2].Trim() } } }
  return $h
}
# Delivered clients: images\delivered\<one folder per delivery>, plus any loose photos
$exts = '^\.(jpg|jpeg|png|webp)$'
$delRoot = Join-Path $PSScriptRoot "images\delivered"
$del = @()
if (Test-Path $delRoot) {
  # loose photos become their own delivery folder, and every delivery folder gets an info.txt to fill in
  foreach ($f in (Get-ChildItem $delRoot -File | Where-Object { $_.Extension -match $exts })) {
    $nd = Join-Path $delRoot $f.BaseName
    if (-not (Test-Path $nd)) { New-Item -ItemType Directory -Path $nd | Out-Null }
    Move-Item $f.FullName (Join-Path $nd ("photo" + $f.Extension.ToLower()))
  }
  foreach ($d in (Get-ChildItem $delRoot -Directory)) {
    $t = Join-Path $d.FullName "info.txt"
    if (-not (Test-Path $t)) { Set-Content -Path $t -Value "client=`r`ncity=`r`ndate=`r`ncar=`r`nquote=" }
  }
  foreach ($dir in (Get-ChildItem $delRoot -Directory | Sort-Object Name -Descending)) {
    $info = Read-Info $dir.FullName
    $vexts = '^\.(mp4|webm|m4v)$'
    $files = @(Get-ChildItem $dir.FullName -File | Where-Object { $_.Extension -match $exts -or $_.Extension -match $vexts } | Sort-Object @{Expression={ if ($_.BaseName -in @('photo','main')) { 0 } elseif ($_.Extension -match $vexts) { 2 } else { 1 } }}, Name)
    $media = @($files | ForEach-Object { [ordered]@{ t = $(if ($_.Extension -match $vexts) { 'vid' } else { 'img' }); src = "images/delivered/" + $dir.Name + "/" + $_.Name } })
    $img = $null
    $firstPic = $files | Where-Object { $_.Extension -match $exts } | Select-Object -First 1
    if ($firstPic) { $img = "images/delivered/" + $dir.Name + "/" + $firstPic.Name }
    $del += [ordered]@{ client = $info['client']; city = $info['city']; car = $info['car']; date = $info['date']; quote = $info['quote']; img = $img; media = $media }
  }
  foreach ($f in (Get-ChildItem $delRoot -File | Where-Object { $_.Extension -match $exts } | Sort-Object Name)) {
    $del += [ordered]@{ client = $null; city = $null; car = $null; date = $null; quote = $null; img = "images/delivered/" + $f.Name; media = @() }
  }
}
$djson = if ($del.Count -eq 0) { "[]" } else { ConvertTo-Json -InputObject @($del) -Depth 3 }
# On the way: images\ontheway\<one folder per vehicle>. Name folders starting with the expected arrival date so the earliest shows first.
# Folders starting with an underscore are ignored (examples).
$way = @()
$wayRoot = Join-Path $PSScriptRoot "images\ontheway"
$vx = '^\.(mp4|webm|m4v)$'
if (Test-Path $wayRoot) {
  foreach ($wd in (Get-ChildItem $wayRoot -Directory | Where-Object { $_.Name -notlike '_*' } | Sort-Object Name)) {
    $wt = Join-Path $wd.FullName "info.txt"
    if (-not (Test-Path $wt)) { Set-Content -Path $wt -Value "car=`r`nfrom=`r`neta=`r`nstatus=`r`nnote=" }
    $wi = Read-Info $wd.FullName
    $wfiles = @(Get-ChildItem $wd.FullName -File | Where-Object { $_.Extension -match $exts -or $_.Extension -match $vx } | Sort-Object @{Expression={ if ($_.BaseName -in @('photo','main')) { 0 } elseif ($_.Extension -match $vx) { 2 } else { 1 } }}, Name)
    $wmedia = @($wfiles | ForEach-Object { [ordered]@{ t = $(if ($_.Extension -match $vx) { 'vid' } else { 'img' }); src = "images/ontheway/" + $wd.Name + "/" + $_.Name } })
    $wimg = $null
    $wpic = $wfiles | Where-Object { $_.Extension -match $exts } | Select-Object -First 1
    if ($wpic) { $wimg = "images/ontheway/" + $wd.Name + "/" + $wpic.Name }
    $wcar = if ($wi['car']) { $wi['car'] } else { $wd.Name }
    $way += [ordered]@{ car = $wcar; from = $wi['from']; eta = $wi['eta']; status = $wi['status']; note = $wi['note']; img = $wimg; media = $wmedia }
  }
}
$wjson = if ($way.Count -eq 0) { "[]" } else { ConvertTo-Json -InputObject @($way) -Depth 4 }

# FAQ: content\faq.txt  (lines starting with Q: and A:)
$faq = @()
$faqFile = Join-Path $PSScriptRoot "content\faq.txt"
if (Test-Path $faqFile) {
  $fq = $null; $fa = ""
  foreach ($line in (Get-Content $faqFile -Encoding UTF8)) {
    if ($line -match '^\s*#') { continue }
    if ($line -match '^\s*Q:\s*(.*)$') { if ($fq -and $fa) { $faq += [ordered]@{ q = $fq; a = $fa.Trim() } }; $fq = $matches[1].Trim(); $fa = "" }
    elseif ($line -match '^\s*A:\s*(.*)$') { $fa = $matches[1].Trim() }
    elseif ($fq -and $line.Trim()) { $fa += " " + $line.Trim() }
  }
  if ($fq -and $fa) { $faq += [ordered]@{ q = $fq; a = $fa.Trim() } }
}
$fjson = if ($faq.Count -eq 0) { "[]" } else { ConvertTo-Json -InputObject @($faq) -Depth 3 }

# About: content\about.txt  (name=, role=, location=, then story: followed by paragraphs)
$about = $null
$aboutFile = Join-Path $PSScriptRoot "content\about.txt"
if (Test-Path $aboutFile) {
  $ab = @{}; $story = @(); $inStory = $false
  foreach ($line in (Get-Content $aboutFile -Encoding UTF8)) {
    if ($line -match '^\s*#') { continue }
    if ($inStory) { $story += $line; continue }
    if ($line -match '^\s*story\s*:\s*$') { $inStory = $true; continue }
    if ($line -match '^\s*([^=]+?)\s*=\s*(.*)$') { $ab[$matches[1].Trim().ToLower()] = $matches[2].Trim() }
  }
  $paras = @(); $curp = ""
  foreach ($l in $story) { if ($l.Trim() -eq "") { if ($curp) { $paras += $curp.Trim(); $curp = "" } } else { $curp += " " + $l.Trim() } }
  if ($curp) { $paras += $curp.Trim() }
  if ($ab['name'] -or $paras.Count -gt 0) { $about = [ordered]@{ name = $ab['name']; role = $ab['role']; location = $ab['location']; story = [string[]]$paras } }
}
$ajson = if ($about) { ConvertTo-Json -InputObject $about -Depth 3 } else { "null" }

# Business details for the footer: content\business.txt  (legalname=, address=, email=, hours=, registration=)
$biz = $null
$bizFile = Join-Path $PSScriptRoot "content\business.txt"
if (Test-Path $bizFile) {
  $bz = @{}
  foreach ($line in (Get-Content $bizFile -Encoding UTF8)) {
    if ($line -match '^\s*#') { continue }
    if ($line -match '^\s*([^=]+?)\s*=\s*(.*)$') { $bz[$matches[1].Trim().ToLower()] = $matches[2].Trim() }
  }
  $biz = [ordered]@{ legalname = $bz['legalname']; address = $bz['address']; email = $bz['email']; hours = $bz['hours']; registration = $bz['registration'] }
}
$bjson = if ($biz) { ConvertTo-Json -InputObject $biz -Depth 3 } else { "null" }

# Site settings: content\settings.txt  (WhatsApp numbers and how they are shared, group link, markup)
$cfg = $null
$cfgFile = Join-Path $PSScriptRoot "content\settings.txt"
if (Test-Path $cfgFile) {
  $cs = @{}
  foreach ($line in (Get-Content $cfgFile -Encoding UTF8)) {
    if ($line -match '^\s*#') { continue }
    if ($line -match '^\s*([^=]+?)\s*=\s*(.*)$') { $cs[$matches[1].Trim().ToLower()] = $matches[2].Trim() }
  }
  $nums = @()
  foreach ($k in ($cs.Keys | Where-Object { $_ -match '^number\d+$' } | Sort-Object { [int]($_ -replace '\D', '') })) {
    $digits = $cs[$k] -replace '\D', ''
    if ($digits.Length -ge 8) { $nums += [ordered]@{ n = $digits; t = $cs[$k] } }
  }
  $mode = "$($cs['mode'])".ToLower()
  if ($mode -and @('single', 'split', 'weighted') -notcontains $mode) { Write-Host "settings.txt: mode must be single, split or weighted. Using single."; $mode = 'single' }
  $single = 0; if ($cs['single'] -match '^\d+$') { $single = [int]$cs['single'] }
  if ($mode -eq 'single' -and $nums.Count -gt 0 -and ($single -lt 1 -or $single -gt $nums.Count)) { Write-Host "settings.txt: single must be a number from 1 to $($nums.Count)."}
  $weights = @(); if ($cs['weights']) { foreach ($w in ($cs['weights'] -split '[,\s/]+')) { if ($w -match '^\d+$') { $weights += [int]$w } } }
  if ($mode -eq 'weighted' -and $weights.Count -ne $nums.Count) { Write-Host "settings.txt: weights needs one number for each WhatsApp number, for example 80,20." }
  $shuffle = 1; if ($cs['shuffle'] -match '^\d+$') { $shuffle = [int]$cs['shuffle'] }
  $markup = $null; if ($cs['markup'] -match '^\d+(\.\d+)?$') { $markup = [double]$cs['markup'] }
  $cfg = [ordered]@{ numbers = $nums; mode = $mode; single = $single; weights = [int[]]$weights; shuffle = $shuffle; markup = $markup; group = $cs['group']; goatcounter = $cs['goatcounter'] }
}
$cfgjson = if ($cfg) { ConvertTo-Json -InputObject $cfg -Depth 4 } else { "null" }

[System.IO.File]::WriteAllText($out, "window.CARS_DATA = $json;`r`nwindow.DELIVERED_DATA = $djson;`r`nwindow.FAQ_DATA = $fjson;`r`nwindow.ABOUT_DATA = $ajson;`r`nwindow.BUSINESS_DATA = $bjson;`r`nwindow.ONWAY_DATA = $wjson;`r`nwindow.SITE_SETTINGS = $cfgjson;`r`n", (New-Object System.Text.UTF8Encoding $false))
Write-Host "Found $($cars.Count) cars, $($del.Count) delivered entries, $($faq.Count) FAQ answers and $($way.Count) vehicles on the way. cars-data.js updated."
