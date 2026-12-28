$ErrorActionPreference='Stop'
$root=$PSScriptRoot
foreach($file in Get-ChildItem $root -Filter *.ps1 -Recurse){
 $tokens=$null;$errors=$null
 [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$errors)
 if($errors){throw ($file.FullName+': '+($errors -join '; '))}
}
$manifest=Get-Content (Join-Path $root 'config/packages.json') -Raw|ConvertFrom-Json
$null=Get-Content (Join-Path $root 'config/appearance.json') -Raw|ConvertFrom-Json
foreach($app in $manifest.winget){if($app.id -notmatch '^[A-Za-z0-9._-]+$'){throw 'ID winget non valido'}}
foreach($app in $manifest.downloads){
 if($app.url -notmatch '^https://github\.com/[^/]+/[^/]+/releases/download/' -or $app.sha256 -notmatch '^[a-f0-9]{64}$'){throw ('Download non valido: '+$app.name)}
}
Write-Host 'PASS: sintassi e manifesti validi. Nessuna installazione eseguita.'
