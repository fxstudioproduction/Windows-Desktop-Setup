param(
 [Parameter(Mandatory=$true)][string]$StateDir,
 [switch]$KeepExplorerDefault,
 [switch]$IncludeNekoDrop
)
$ErrorActionPreference='Stop'
$programs=Join-Path $env:LOCALAPPDATA 'Programs'
$rusty=Join-Path $programs 'RustyFiles\current\rustyfiles.exe'
$muelle=Join-Path $programs 'Muelle\muelle.exe'
$neko=Join-Path $env:ProgramFiles 'nekodrop\nekodrop.exe'
foreach($exe in @($rusty,$muelle)){if(-not(Test-Path $exe)){throw ('File mancante: '+$exe)}}

if(-not $KeepExplorerDefault){
 # The same per-user folder and Win+E verbs documented by RustyFiles.
 $keys=@('Software\Classes\Folder\shell\open\command',
         'Software\Classes\Folder\shell\explore\command',
         'Software\Classes\CLSID\{52205fd8-5dfb-447d-801a-d0b52f2e83e1}\shell\opennewwindow\command')
 $backup=@()
 foreach($path in $keys){
  $k=[Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($path)
  $values=@()
  if($k){
   foreach($name in @('','DelegateExecute')){
    if($k.GetValueNames() -contains $name){
     $values+=@{name=$name;value=$k.GetValue($name);kind=$k.GetValueKind($name).ToString()}
    }
   }
   $k.Dispose()
  }
  $backup+=@{path=$path;existed=[bool]$k;values=@($values)}
 }
 # Keep the original backup if the same state directory is reused.
 $backup|ConvertTo-Json -Depth 10|Set-Content -Encoding UTF8 (Join-Path $StateDir 'folder-commands.json')
 foreach($path in $keys){
  $k=[Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($path)
  try{
   $command='"'+$rusty+'"'
   if($path -notlike '*opennewwindow*'){$command+=' "%1"'}
   $k.SetValue('',$command,[Microsoft.Win32.RegistryValueKind]::String)
   $k.SetValue('DelegateExecute','',[Microsoft.Win32.RegistryValueKind]::String)
  }finally{$k.Dispose()}
 }
}

$startup=[Environment]::GetFolderPath('Startup')
New-Item -ItemType Directory -Force $startup|Out-Null
$shell=New-Object -ComObject WScript.Shell
function Set-Shortcut($path,$target,$args=''){
  $link=$shell.CreateShortcut($path)
  $link.TargetPath=$target
  $link.Arguments=$args
  $link.WorkingDirectory=Split-Path $target
  $link.Save()
}
$ahk=@(
 (Join-Path $env:ProgramFiles 'AutoHotkey\v2\AutoHotkey64.exe'),
 (Join-Path $programs 'AutoHotkey\v2\AutoHotkey64.exe'),
 (Join-Path $env:ProgramFiles 'AutoHotkey\AutoHotkey64.exe')
)|Where-Object {Test-Path $_}|Select-Object -First 1
if(-not $ahk){throw 'AutoHotkey v2 non trovato. Verifica la posizione di AutoHotkey64.exe.'}
$hotkey=Join-Path $env:LOCALAPPDATA 'WindowsDesktopSetup\Everything-WinSpace.ahk'
New-Item -ItemType Directory -Force (Split-Path $hotkey)|Out-Null
Copy-Item (Join-Path $PSScriptRoot 'src\Everything-WinSpace.ahk') $hotkey -Force
Set-Shortcut (Join-Path $startup 'Everything Win-Space.lnk') $ahk ('"'+$hotkey+'"')
& $muelle --autostart off
Set-Shortcut (Join-Path $startup 'Windows Desktop Muelle.lnk') $muelle

# Resolve installed shortcuts, avoiding user-specific paths in the repository.
$links=@()
foreach($dir in @([Environment]::GetFolderPath('Programs'),[Environment]::GetFolderPath('CommonPrograms'))){
 if(Test-Path $dir){
  foreach($file in Get-ChildItem $dir -Filter *.lnk -Recurse -ErrorAction SilentlyContinue){
   $link=$shell.CreateShortcut($file.FullName)
   if($link.TargetPath -like '*.exe' -and (Test-Path $link.TargetPath)){
    $links+=@{name=$file.BaseName;path=$link.TargetPath}
   }
  }
 }
}
$pins=@($rusty)
foreach($name in @('Everything','Brave','Bitwarden','Open Video Downloader','ArtCraft Launcher','7-Zip','Kudu','LocalSend')){
 $match=$links|Where-Object {$_.name -ieq $name -or ($name -eq 'Brave' -and $_.name -eq 'Brave Browser') -or ($name -eq '7-Zip' -and $_.name -eq '7-Zip File Manager')}|Select-Object -First 1
 if($match){$pins+=$match.path}else{Write-Warning ('Collegamento non trovato per '+$name)}
}
if($IncludeNekoDrop -and (Test-Path $neko)){$pins+=$neko}
$config=Join-Path $env:APPDATA 'Muelle\config.json'
if(Test-Path $config){
 Copy-Item $config (Join-Path $StateDir 'muelle-config.json') -Force
 $obj=Get-Content $config -Raw -Encoding UTF8|ConvertFrom-Json
}else{$obj=[pscustomobject]@{}}
$appearance=Get-Content (Join-Path $PSScriptRoot 'config/appearance.json') -Raw -Encoding UTF8|ConvertFrom-Json
foreach($prop in $appearance.PSObject.Properties){
 $obj|Add-Member -NotePropertyName $prop.Name -NotePropertyValue $prop.Value -Force
}
$old=@()
if($obj.PSObject.Properties['pinned']){$old=@($obj.pinned)}
$all=@($pins)+$old
$obj|Add-Member -NotePropertyName pinned -NotePropertyValue @($all|Select-Object -Unique) -Force
$obj|Add-Member -NotePropertyName taskbarPins -NotePropertyValue $null -Force
$obj|Add-Member -NotePropertyName dockMonitor -NotePropertyValue $null -Force
New-Item -ItemType Directory -Force (Split-Path $config)|Out-Null
[IO.File]::WriteAllText($config,($obj|ConvertTo-Json -Depth 100),[Text.UTF8Encoding]::new($false))

if($IncludeNekoDrop -and (Test-Path $neko)){
 $run='HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
 if(-not(Test-Path $run)){New-Item $run -Force|Out-Null}
 New-ItemProperty $run -Name nekodrop -Value ('"'+$neko+'" --background') -PropertyType String -Force|Out-Null
 if(-not(Get-Process nekodrop -ErrorAction SilentlyContinue)){Start-Process $neko -ArgumentList '--background'}
 $record=$null
 for($i=0;$i -lt 30 -and -not $record;$i++){
  $base='HKCU:\Control Panel\NotifyIconSettings'
  if(Test-Path $base){
   $record=Get-ChildItem $base|Where-Object {
    (Get-ItemProperty -LiteralPath $_.PSPath -ErrorAction SilentlyContinue).ExecutablePath -match '\\nekodrop\\nekodrop\.exe$'
   }|Select-Object -First 1
  }
  if(-not $record){Start-Sleep -Seconds 1}
 }
 if($record){New-ItemProperty -LiteralPath $record.PSPath -Name IsPromoted -PropertyType DWord -Value 1 -Force|Out-Null}
 else{Write-Warning 'Icona NekoDrop non ancora registrata da Windows.'}
}
Start-Process $muelle
