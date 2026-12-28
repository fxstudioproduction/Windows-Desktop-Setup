[CmdletBinding()]
param(
 [switch]$Apply,
 [switch]$IncludeNekoDrop,
 [switch]$KeepExplorerDefault
)
$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$manifest=Get-Content -Raw -Encoding UTF8 (Join-Path $root 'config/packages.json')|ConvertFrom-Json
if(-not $Apply){
 Write-Host 'Anteprima. Usa .\Install.cmd oppure .\Install.ps1 -Apply.'
 $manifest.winget|ForEach-Object {Write-Host ('  '+$_.name+' (winget)')}
 Write-Host '  RustyFiles e Muelle (GitHub ufficiale, SHA256)'
 Write-Host '  NekoDrop opzionale: -IncludeNekoDrop (driver di rete, richiede amministratore).'
 Write-Host '  RustyFiles diventa predefinito salvo -KeepExplorerDefault.'
 return
}
if(-not [Environment]::Is64BitOperatingSystem){throw 'Serve Windows x64.'}
if(-not (Get-Command winget -ErrorAction SilentlyContinue)){throw 'Installa App Installer dal Microsoft Store per ottenere winget.'}
$session=(Get-Process -Id $PID).SessionId
if(Get-Process muelle,muelle-settings,rustyfiles -ErrorAction SilentlyContinue|Where-Object {$_.SessionId -eq $session}){
 throw 'Chiudi Muelle e RustyFiles prima di applicare la configurazione.'
}
$cache=Join-Path $root '.cache'
$state=Join-Path $root ('.state\'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force $cache,$state|Out-Null
foreach($app in $manifest.winget){
 & winget list --id $app.id --exact --source winget --accept-source-agreements --disable-interactivity *> $null
 if($LASTEXITCODE -eq 0){Write-Host ('Gia presente: '+$app.name);continue}
 Write-Host ('Installazione: '+$app.name)
 & winget install --id $app.id --exact --source winget --silent --accept-source-agreements --accept-package-agreements --disable-interactivity
 if($LASTEXITCODE -ne 0){throw ('Installazione fallita: '+$app.name+' ('+$LASTEXITCODE+')')}
}
function Get-VerifiedDownload($item){
 $file=Join-Path $cache $item.file
 if(-not(Test-Path $file) -or (Get-FileHash $file -Algorithm SHA256).Hash -ne $item.sha256){
  [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
  Invoke-WebRequest -UseBasicParsing -Uri $item.url -OutFile $file
 }
 if((Get-FileHash $file -Algorithm SHA256).Hash -ne $item.sha256){throw ('SHA256 non valido: '+$item.name)}
 return $file
}
function Run-Installer($file,$arguments,[switch]$Admin){
 $opts=@{FilePath=$file;ArgumentList=$arguments;Wait=$true;PassThru=$true}
 if($Admin){$opts.Verb='RunAs'}
 $p=Start-Process @opts
 if($p.ExitCode -notin @(0,1641,3010)){throw ('Installer fallito: '+$file+' ('+$p.ExitCode+')')}
}
$programs=Join-Path $env:LOCALAPPDATA 'Programs'
$rusty=Join-Path $programs 'RustyFiles\current\rustyfiles.exe'
$muelle=Join-Path $programs 'Muelle\muelle.exe'
$neko=Join-Path $env:ProgramFiles 'nekodrop\nekodrop.exe'
foreach($item in $manifest.downloads){
 if($item.name -eq 'NekoDrop' -and -not $IncludeNekoDrop){continue}
 $target=switch($item.name){'RustyFiles'{$rusty};'Muelle'{$muelle};'NekoDrop'{$neko}}
 if(Test-Path $target){Write-Host ('Gia presente: '+$item.name);continue}
 $file=Get-VerifiedDownload $item
 switch($item.name){
  'RustyFiles' {
   $dir=Join-Path $programs 'RustyFiles'
   New-Item -ItemType Directory -Force $dir|Out-Null
   Expand-Archive -LiteralPath $file -DestinationPath $dir -Force
   New-Item -ItemType File -Force (Join-Path (Split-Path $rusty) '.portable')|Out-Null
  }
  'Muelle' {
   Run-Installer $file '/S'
   if(Test-Path $muelle){Run-Installer $muelle '--quit';Start-Sleep -Seconds 2}
  }
  'NekoDrop' {Run-Installer $file '/LANG=en /SILENT /SUPPRESSMSGBOXES /NORESTART' -Admin}
 }
 if(-not(Test-Path $target)){throw ('Eseguibile non trovato dopo installazione: '+$item.name)}
}
& (Join-Path $root 'Configure.ps1') -StateDir $state -KeepExplorerDefault:$KeepExplorerDefault -IncludeNekoDrop:$IncludeNekoDrop
Write-Host ('Configurazione completata. Backup: '+$state)
Write-Host 'Per Brave predefinito, scegli Brave nelle Impostazioni delle app predefinite di Windows.'
Start-Process 'ms-settings:defaultapps'
