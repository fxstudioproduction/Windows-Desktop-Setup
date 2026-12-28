param([Parameter(Mandatory=$true)][string]$Backup)
$ErrorActionPreference='Stop'
$records=Get-Content -LiteralPath $Backup -Raw -Encoding UTF8|ConvertFrom-Json
$allowed=@('Software\Classes\Folder\shell\open\command',
 'Software\Classes\Folder\shell\explore\command',
 'Software\Classes\CLSID\{52205fd8-5dfb-447d-801a-d0b52f2e83e1}\shell\opennewwindow\command')
foreach($record in $records){
 if($record.path -notin $allowed){throw 'Percorso non consentito nel backup.'}
}
foreach($record in $records){
 $key=[Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($record.path,$true)
 if(-not $key){continue}
 try{
  if([string]$key.GetValue('') -notmatch '(?i)rustyfiles\.exe'){Write-Warning ('Voce modificata dopo il ripristino: '+$record.path);continue}
  foreach($name in @('','DelegateExecute')){
   $old=$record.values|Where-Object {$_.name -eq $name}|Select-Object -First 1
   if($old){
    $kind=[Microsoft.Win32.RegistryValueKind][Enum]::Parse([Microsoft.Win32.RegistryValueKind],$old.kind)
    $key.SetValue($name,$old.value,$kind)
   }else{$key.DeleteValue($name,$false)}
  }
  $remove=(-not $record.existed -and $key.ValueCount -eq 0 -and $key.SubKeyCount -eq 0)
 }finally{$key.Dispose()}
 if($remove){[Microsoft.Win32.Registry]::CurrentUser.DeleteSubKey($record.path,$false)}
}
Write-Host 'Voci delle cartelle ripristinate dove ancora gestite da RustyFiles.'
