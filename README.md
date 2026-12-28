# Windows Desktop Setup

Configurazione per Windows 11 x64 con dock Muelle, barra superiore e applicazioni gratuite. Il progetto contiene script e preferenze generiche. Non contiene profili, password, cronologie o identificativi dei monitor.

## Installazione

1. Scarica o clona il progetto e apri la cartella.
2. Chiudi Muelle e RustyFiles se sono già aperti.
3. Esegui `Install.cmd` come utente normale. App Installer (`winget`) deve essere disponibile. Conferma le richieste amministratore di Windows quando necessarie.
4. Scegli se includere NekoDrop. Il suo installer modifica la gestione della scheda Wi-Fi, richiede privilegi amministrativi e usa un certificato di test. Controlla prima la [compatibilità](https://github.com/zheznanohana/nekodrop/blob/v3.7.4/docs/COMPATIBILITY.md).
5. Nelle Impostazioni di Windows aperte al termine, seleziona **Brave** tra le app predefinite e premi **Imposta come predefinito**. Windows richiede la scelta dell’utente.

Per vedere l’anteprima senza installare nulla esegui `powershell -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1`. Per installare da PowerShell usa ` .\Install.ps1 -Apply`, aggiungendo `-IncludeNekoDrop` se desiderato. Con `-KeepExplorerDefault` mantieni Esplora file come gestore predefinito.

## Applicazioni e comportamento

- **Brave** viene installato tramite winget. La scelta del browser predefinito avviene nelle Impostazioni di Windows.
- **Everything** e **AutoHotkey** forniscono la ricerca con **Win+Spazio**. La scorciatoia parte all’accesso e sostituisce la scorciatoia Windows per il cambio lingua. Puoi disattivarla eliminando il collegamento “Everything Win-Space” dalla cartella Esecuzione automatica.
- **RustyFiles** è il gestore di cartelle predefinito per l’utente, compreso Win+E. Le precedenti voci del registro sono salvate in `.state` prima della modifica. Per conservare Esplora file usa `-KeepExplorerDefault`.
- **Bitwarden**, **Open Video Downloader**, **ArtCraft Launcher**, **7-Zip**, **Kudu** e **LocalSend** vengono installati da winget. ArtCraft Launcher permette di installare le applicazioni della suite ArtCraft. Eventuali servizi a pagamento restano soggetti ai termini dei rispettivi fornitori. Kudu non viene avviato per eseguire pulizie automatiche dallo script.
- **Muelle** viene installato dalla release ufficiale. Tema scuro, dimensioni della dock e barra superiore sono configurati per il monitor principale. I collegamenti trovati vengono fissati nella dock. L’avvio automatico è impostato per l’utente corrente.
- **NekoDrop**, se selezionato, viene scaricato dalla release ufficiale e configurato per l’avvio in background. Lo script promuove la sua icona nell’area di notifica di Windows affinché Muelle possa mostrarla nella barra superiore. La disponibilità di AirDrop dipende dalla scheda Wi-Fi. Per ripristinare il driver originale usa il collegamento di ripristino NekoDrop nel menu Start.

Gli installer GitHub di RustyFiles, Muelle e NekoDrop hanno versione e SHA256 fissati in `config/packages.json`. Le altre applicazioni usano gli ID esatti della fonte winget e la versione disponibile al momento dell’installazione. Se un’app è già installata, lo script la riutilizza.

Per ripristinare il gestore di cartelle precedente, passa a `Restore-FolderDefault.ps1 -Backup` il percorso del file `folder-commands.json` presente nella cartella di backup indicata al termine dell’installazione.

## Strumenti Windows opzionali

Al termine di `Install.cmd` puoi aprire `System-Tools.cmd`, anche separatamente. Il menu avvia [Win11Debloat](https://github.com/Raphire/Win11Debloat) oppure [WinUtil](https://github.com/ChrisTitusTech/winutil) con una richiesta amministratore.

I comandi ufficiali usati sono `irm https://debloat.raphi.re | iex` e `irm https://christitus.com/win | iex`. Scaricano codice aggiornato dai rispettivi siti al momento dell’avvio. Controlla la fonte e le opzioni prima di applicare modifiche. Crea un punto di ripristino e conserva un backup dei dati. Lo script di installazione non applica automaticamente modifiche di debloat, aggiornamenti o impostazioni di sicurezza.

## Dati e sicurezza

Nessun account viene creato o configurato. Le app mantengono le proprie condizioni, informative sulla privacy e licenze. Il progetto non distribuisce installer di terzi. I download provengono da winget o dalle release GitHub indicate. I backup locali di configurazione sono in `.state` e possono contenere dati personali del PC su cui esegui lo script. Non pubblicarli.

## Verifica

Esegui `powershell -NoProfile -ExecutionPolicy Bypass -File .\Test.ps1` per controllare sintassi, manifesti e percorsi inclusi. Il test non installa software. Per una verifica completa serve un ambiente Windows di prova con accesso a Internet.

## Progetti

[Brave](https://brave.com/) · [Everything](https://www.voidtools.com/) · [RustyFiles](https://github.com/gelenmedya/rustyfiles) · [Muelle](https://github.com/crafter-station/Muelle) · [NekoDrop](https://github.com/zheznanohana/nekodrop) · [Bitwarden](https://bitwarden.com/) · [Open Video Downloader](https://github.com/jely2002/youtube-dl-gui) · [ArtCraft Launcher](https://github.com/storytold/craft-launcher) · [7-Zip](https://www.7-zip.org/) · [Kudu](https://github.com/AdventDevInc/kudu) · [LocalSend](https://github.com/localsend/localsend) · [AutoHotkey](https://www.autohotkey.com/)
