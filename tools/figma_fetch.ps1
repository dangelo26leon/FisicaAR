param(
  [string]$Tool = "get_design_context",
  [string]$NodeId = "10:218",
  [string]$OutText = "tools\figma_out.txt",
  [string]$OutImage = "screenshots\figma_node.png",
  [string]$ExtraJson = "{}"
)

$ErrorActionPreference = "Stop"
$url = "http://127.0.0.1:3845/mcp"
$headers = @{
  "content-type" = "application/json"
  "accept"       = "application/json, text/event-stream"
}

# 1. initialize
$initBody = @{
  jsonrpc = "2.0"
  id      = 1
  method  = "initialize"
  params  = @{
    protocolVersion = "2025-03-26"
    capabilities    = @{}
    clientInfo      = @{ name = "vectorlab-script"; version = "1.0" }
  }
} | ConvertTo-Json -Depth 6

$initRes = Invoke-WebRequest -Uri $url -Method Post -Headers $headers -Body $initBody -UseBasicParsing
$sessionId = $initRes.Headers["mcp-session-id"]
if ($sessionId -is [array]) { $sessionId = $sessionId[0] }
Write-Host "session: $sessionId"

$headers["mcp-session-id"] = $sessionId

# 2. initialized
$notifBody = @{ jsonrpc = "2.0"; method = "notifications/initialized" } | ConvertTo-Json
Invoke-WebRequest -Uri $url -Method Post -Headers $headers -Body $notifBody -UseBasicParsing | Out-Null

# 3. tools/call
$argsObj = @{ nodeId = $NodeId; clientLanguages = "dart"; clientFrameworks = "flutter" }
$extra = $ExtraJson | ConvertFrom-Json
foreach ($p in $extra.PSObject.Properties) { $argsObj[$p.Name] = $p.Value }

$callBody = @{
  jsonrpc = "2.0"
  id      = 2
  method  = "tools/call"
  params  = @{ name = $Tool; arguments = $argsObj }
} | ConvertTo-Json -Depth 8

$res = Invoke-WebRequest -Uri $url -Method Post -Headers $headers -Body $callBody -UseBasicParsing

# 4. parse SSE
$raw = $res.Content
if ($raw -is [byte[]]) { $raw = [Text.Encoding]::UTF8.GetString($raw) }
$payload = ($raw -split "`n" | Where-Object { $_ -like "data: *" } | Select-Object -First 1)
if (-not $payload) { throw "No SSE data en la respuesta: $raw" }
$json = ($payload.Substring(6)) | ConvertFrom-Json

if ($json.result.isError) {
  Write-Host "ERROR: $($json.result.content[0].text)"
  exit 1
}

$texts = @()
$imgCount = 0
foreach ($c in $json.result.content) {
  if ($c.type -eq "text") { $texts += $c.text }
  elseif ($c.type -eq "image") {
    $imgCount++
    if ($OutImage) {
      $dir = Split-Path $OutImage -Parent
      if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
      [IO.File]::WriteAllBytes((Resolve-Path -LiteralPath ".").Path + "\" + $OutImage, [Convert]::FromBase64String($c.data))
      Write-Host "imagen -> $OutImage"
    }
  }
}

if ($OutText -and $texts.Count -gt 0) {
  $dir = Split-Path $OutText -Parent
  if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  $texts -join "`n`n" | Set-Content -Path $OutText -Encoding utf8
  Write-Host "texto -> $OutText ($($texts.Count) bloques)"
}
