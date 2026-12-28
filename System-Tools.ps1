$ErrorActionPreference='Stop'
Write-Host 'Strumenti Windows opzionali'
Write-Host '1. Win11Debloat (Raphire)'
Write-Host '2. WinUtil (Chris Titus Tech)'
Write-Host '0. Esci'
Write-Host ''
Write-Host 'Gli strumenti possono modificare app e impostazioni di Windows.'
Write-Host 'Crea un punto di ripristino e controlla le scelte prima di applicarle.'
$choice=Read-Host 'Seleziona uno strumento'
$command=switch($choice){
 '1' {"irm 'https://debloat.raphi.re' | iex"}
 '2' {"irm 'https://christitus.com/win' | iex"}
 default {$null}
}
if(-not $command){return}
Write-Host 'Il codice viene scaricato dal sito ufficiale e puo cambiare nel tempo.'
if((Read-Host 'Aprire lo strumento con privilegi amministrativi? [s/N]') -ine 's'){return}
Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList @('-NoProfile','-NoExit','-Command',('"' + $command + '"'))
