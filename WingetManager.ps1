#Requires -Version 5.1
# Enhanced Winget GUI Manager with Update Support and Search & Install
# Written by Simon Andrews simon@sacomm.ch
# Save as WingetManager.ps1 and run with: powershell -ExecutionPolicy Bypass -File WingetManager.ps1
# Or use runme.bat to launch with Administrator privileges
# File encoding: UTF-8 with BOM for proper display of accented characters

$script:Version = "3.0.0"
$script:VersionDate = "2026-02-13"
$script:Author = "Simon Andrews"
$script:Email = "simon@sacomm.ch"

# Ensure console output encoding supports Unicode
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Multi-language support - detect system language and default to it
$script:SupportedLanguages = @("EN", "DE", "FR", "IT")
$systemLang = [System.Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName.ToUpper()
$script:CurrentLanguage = if ($systemLang -in $script:SupportedLanguages) { $systemLang } else { "EN" }

# Language strings dictionary
$script:Strings = @{
    EN = @{
        # Window title
        WindowTitle = "Winget Package Manager"
        Administrator = "Administrator"

        # Menu items
        MenuFile = "File"
        MenuExport = "Export Package List..."
        MenuImport = "Import Package List..."
        MenuExit = "Exit"
        MenuHelp = "Help"
        MenuAbout = "About"
        MenuUsage = "Usage Guide"
        MenuLanguage = "Language"

        # Tab names
        TabInstalled = "Installed Packages"
        TabSearch = "Search && Install"
        TabTop100 = "Top 100 Apps"

        # Buttons
        BtnRefresh = "Refresh"
        BtnCheckUpdates = "Check Updates"
        BtnUpdate = "Update"
        BtnUpdateAll = "Update All"
        BtnUninstall = "Uninstall"
        BtnExit = "Exit"
        BtnInstall = "Install"
        BtnSearch = "Search"
        BtnShowAll = "Show All"
        BtnUpdatesOnly = "Updates Only"

        # Labels
        LblSearch = "Search:"
        LblCommandLog = "Command Log:"
        LblSilentInstall = "Silent Install"
        LblTop100Desc = "Curated list of top-rated Windows apps"

        # Column headers
        ColName = "Name"
        ColID = "ID"
        ColVersion = "Version"
        ColAvailable = "Available"
        ColSource = "Source"
        ColPublisher = "Publisher"
        ColRank = "Rank"
        ColCategory = "Category"
        ColDescription = "Description"

        # Status messages
        StatusRefreshing = "Refreshing package list..."
        StatusCheckingUpdates = "Checking for updates..."
        StatusInstalling = "Installing"
        StatusUninstalling = "Uninstalling"
        StatusUpdating = "Updating"
        StatusReady = "Ready"
        StatusLoaded = "Loaded {0} packages"
        StatusUpdatesAvailable = "{0} updates available"
        StatusNoUpdates = "All packages up to date"
        StatusSearching = "Searching..."
        StatusNoResults = "No results found"
        StatusFoundResults = "Found {0} packages"

        # Dialog messages
        DlgConfirmUninstall = "Are you sure you want to uninstall '{0}'?"
        DlgConfirmUninstallTitle = "Confirm Uninstall"
        DlgUninstallTip = "Tip: If uninstall fails, close the application first or run as Administrator."
        DlgForceUninstall = "Standard uninstall failed. Would you like to try a force uninstall?"
        DlgForceUninstallTitle = "Uninstall Failed - Try Force?"
        DlgSuccess = "Success"
        DlgFailed = "Failed"
        DlgNoSelection = "Please select a package first."
        DlgNoSelectionTitle = "No Selection"

        # About dialog
        AboutTitle = "About Winget Package Manager"
        AboutText = "Winget Package Manager v{0}`n`nWritten by {1}`nEmail: {2}`n`nA graphical interface for Windows Package Manager (winget)`n`nFeatures:`n- View and manage installed packages`n- Search and install new packages`n- Check for and install updates`n- Curated list of top 100 apps`n`nDate: {3}"

        # Usage/Help dialog
        UsageTitle = "Usage Guide - Winget Package Manager"
        UsageText = @"
WINGET PACKAGE MANAGER - USAGE GUIDE

INSTALLED PACKAGES TAB
━━━━━━━━━━━━━━━━━━━━━
• View all packages installed on your system
• Yellow rows = Updates available
• Green rows = Up to date
• Click column headers to sort (click again to reverse)
• Use search box to filter packages by name
• Double-click a package with update to install it

BUTTONS:
• Refresh - Reload the package list
• Check Updates - Check for available updates
• Update - Update selected package
• Update All - Update all packages with available updates
• Uninstall - Remove selected package

SEARCH & INSTALL TAB
━━━━━━━━━━━━━━━━━━━
• Search the winget repository for new packages
• Type search term and press Enter or click Search
• Select a package and click Install
• Check "Silent Install" for unattended installation

TOP 100 APPS TAB
━━━━━━━━━━━━━━━━
• Curated list of popular Windows applications
• Color-coded by category
• Gray/dimmed = Already installed
• Double-click or select and click Install

TIPS
━━━━
• Run as Administrator for full functionality
• Some packages require elevated privileges to install/uninstall
• Use the draggable splitter to resize the command log area
"@

        # Info messages
        InfoStartingUninstall = "Starting uninstall for '{0}'"
        InfoCurrentVersion = "Current version: {0}"
        InfoAttemptingUninstall = "Attempting standard uninstall..."
        InfoAttemptingForce = "Attempting force uninstall..."
        InfoSuccess = "SUCCESS"
        InfoFailed = "FAILED"
        InfoMsixDetected = "MSIX package detected, using base ID: {0}"
    }

    DE = @{
        # Window title
        WindowTitle = "Winget Paket-Manager"
        Administrator = "Administrator"

        # Menu items
        MenuFile = "Datei"
        MenuExport = "Paketliste exportieren..."
        MenuImport = "Paketliste importieren..."
        MenuExit = "Beenden"
        MenuHelp = "Hilfe"
        MenuAbout = "Über"
        MenuUsage = "Bedienungsanleitung"
        MenuLanguage = "Sprache"

        # Tab names
        TabInstalled = "Installierte Pakete"
        TabSearch = "Suchen && Installieren"
        TabTop100 = "Top 100 Apps"

        # Buttons
        BtnRefresh = "Aktualisieren"
        BtnCheckUpdates = "Updates prüfen"
        BtnUpdate = "Aktualisieren"
        BtnUpdateAll = "Alle aktualisieren"
        BtnUninstall = "Deinstallieren"
        BtnExit = "Beenden"
        BtnInstall = "Installieren"
        BtnSearch = "Suchen"
        BtnShowAll = "Alle anzeigen"
        BtnUpdatesOnly = "Nur Updates"

        # Labels
        LblSearch = "Suche:"
        LblCommandLog = "Befehlsprotokoll:"
        LblSilentInstall = "Stille Installation"
        LblTop100Desc = "Kuratierte Liste der besten Windows-Apps"

        # Column headers
        ColName = "Name"
        ColID = "ID"
        ColVersion = "Version"
        ColAvailable = "Verfügbar"
        ColSource = "Quelle"
        ColPublisher = "Herausgeber"
        ColRank = "Rang"
        ColCategory = "Kategorie"
        ColDescription = "Beschreibung"

        # Status messages
        StatusRefreshing = "Paketliste wird aktualisiert..."
        StatusCheckingUpdates = "Updates werden geprüft..."
        StatusInstalling = "Installiere"
        StatusUninstalling = "Deinstalliere"
        StatusUpdating = "Aktualisiere"
        StatusReady = "Bereit"
        StatusLoaded = "{0} Pakete geladen"
        StatusUpdatesAvailable = "{0} Updates verfügbar"
        StatusNoUpdates = "Alle Pakete sind aktuell"
        StatusSearching = "Suche läuft..."
        StatusNoResults = "Keine Ergebnisse gefunden"
        StatusFoundResults = "{0} Pakete gefunden"

        # Dialog messages
        DlgConfirmUninstall = "Möchten Sie '{0}' wirklich deinstallieren?"
        DlgConfirmUninstallTitle = "Deinstallation bestätigen"
        DlgUninstallTip = "Tipp: Falls die Deinstallation fehlschlägt, schliessen Sie die Anwendung oder starten Sie als Administrator."
        DlgForceUninstall = "Standard-Deinstallation fehlgeschlagen. Erzwungene Deinstallation versuchen?"
        DlgForceUninstallTitle = "Deinstallation fehlgeschlagen - Erzwingen?"
        DlgSuccess = "Erfolg"
        DlgFailed = "Fehlgeschlagen"
        DlgNoSelection = "Bitte wählen Sie zuerst ein Paket aus."
        DlgNoSelectionTitle = "Keine Auswahl"

        # About dialog
        AboutTitle = "Über Winget Paket-Manager"
        AboutText = "Winget Paket-Manager v{0}`n`nGeschrieben von {1}`nE-Mail: {2}`n`nEine grafische Oberfläche für Windows Package Manager (winget)`n`nFunktionen:`n- Installierte Pakete anzeigen und verwalten`n- Neue Pakete suchen und installieren`n- Updates prüfen und installieren`n- Kuratierte Liste von 100 Top-Apps`n`nDatum: {3}"

        # Usage/Help dialog
        UsageTitle = "Bedienungsanleitung - Winget Paket-Manager"
        UsageText = @"
WINGET PAKET-MANAGER - BEDIENUNGSANLEITUNG

TAB INSTALLIERTE PAKETE
━━━━━━━━━━━━━━━━━━━━━━━
• Zeigt alle auf Ihrem System installierten Pakete
• Gelbe Zeilen = Updates verfügbar
• Grüne Zeilen = Aktuell
• Klicken Sie auf Spaltenüberschriften zum Sortieren
• Suchfeld zum Filtern nach Namen verwenden
• Doppelklick auf Paket mit Update zum Installieren

SCHALTFLÄCHEN:
• Aktualisieren - Paketliste neu laden
• Updates prüfen - Nach Updates suchen
• Aktualisieren - Ausgewähltes Paket aktualisieren
• Alle aktualisieren - Alle Pakete mit Updates aktualisieren
• Deinstallieren - Ausgewähltes Paket entfernen

TAB SUCHEN & INSTALLIEREN
━━━━━━━━━━━━━━━━━━━━━━━━━
• Winget-Repository nach neuen Paketen durchsuchen
• Suchbegriff eingeben und Enter drücken oder Suchen klicken
• Paket auswählen und Installieren klicken
• "Stille Installation" für unbeaufsichtigte Installation

TAB TOP 100 APPS
━━━━━━━━━━━━━━━━
• Kuratierte Liste beliebter Windows-Anwendungen
• Farbkodiert nach Kategorie
• Grau/abgedunkelt = Bereits installiert
• Doppelklick oder auswählen und Installieren klicken

TIPPS
━━━━━
• Als Administrator ausführen für volle Funktionalität
• Einige Pakete benötigen erhöhte Rechte
• Ziehbarer Splitter zum Ändern des Befehlsprotokoll-Bereichs
"@

        # Info messages
        InfoStartingUninstall = "Starte Deinstallation für '{0}'"
        InfoCurrentVersion = "Aktuelle Version: {0}"
        InfoAttemptingUninstall = "Versuche Standard-Deinstallation..."
        InfoAttemptingForce = "Versuche erzwungene Deinstallation..."
        InfoSuccess = "ERFOLG"
        InfoFailed = "FEHLGESCHLAGEN"
        InfoMsixDetected = "MSIX-Paket erkannt, verwende Basis-ID: {0}"
    }

    FR = @{
        # Window title
        WindowTitle = "Gestionnaire de paquets Winget"
        Administrator = "Administrateur"

        # Menu items
        MenuFile = "Fichier"
        MenuExport = "Exporter la liste..."
        MenuImport = "Importer la liste..."
        MenuExit = "Quitter"
        MenuHelp = "Aide"
        MenuAbout = "À propos"
        MenuUsage = "Guide d'utilisation"
        MenuLanguage = "Langue"

        # Tab names
        TabInstalled = "Paquets installés"
        TabSearch = "Rechercher && Installer"
        TabTop100 = "Top 100 Apps"

        # Buttons
        BtnRefresh = "Actualiser"
        BtnCheckUpdates = "Vérifier MAJ"
        BtnUpdate = "Mettre à jour"
        BtnUpdateAll = "Tout mettre à jour"
        BtnUninstall = "Désinstaller"
        BtnExit = "Quitter"
        BtnInstall = "Installer"
        BtnSearch = "Rechercher"
        BtnShowAll = "Tout afficher"
        BtnUpdatesOnly = "MAJ uniquement"

        # Labels
        LblSearch = "Recherche:"
        LblCommandLog = "Journal des commandes:"
        LblSilentInstall = "Installation silencieuse"
        LblTop100Desc = "Liste organisée des meilleures applications Windows"

        # Column headers
        ColName = "Nom"
        ColID = "ID"
        ColVersion = "Version"
        ColAvailable = "Disponible"
        ColSource = "Source"
        ColPublisher = "Éditeur"
        ColRank = "Rang"
        ColCategory = "Catégorie"
        ColDescription = "Description"

        # Status messages
        StatusRefreshing = "Actualisation de la liste des paquets..."
        StatusCheckingUpdates = "Vérification des mises à jour..."
        StatusInstalling = "Installation de"
        StatusUninstalling = "Désinstallation de"
        StatusUpdating = "Mise à jour de"
        StatusReady = "Prêt"
        StatusLoaded = "{0} paquets chargés"
        StatusUpdatesAvailable = "{0} mises à jour disponibles"
        StatusNoUpdates = "Tous les paquets sont à jour"
        StatusSearching = "Recherche en cours..."
        StatusNoResults = "Aucun résultat trouvé"
        StatusFoundResults = "{0} paquets trouvés"

        # Dialog messages
        DlgConfirmUninstall = "Êtes-vous sûr de vouloir désinstaller '{0}'?"
        DlgConfirmUninstallTitle = "Confirmer la désinstallation"
        DlgUninstallTip = "Conseil: Si la désinstallation échoue, fermez l'application ou exécutez en tant qu'administrateur."
        DlgForceUninstall = "La désinstallation standard a échoué. Voulez-vous forcer la désinstallation?"
        DlgForceUninstallTitle = "Échec - Forcer la désinstallation?"
        DlgSuccess = "Succès"
        DlgFailed = "Échec"
        DlgNoSelection = "Veuillez d'abord sélectionner un paquet."
        DlgNoSelectionTitle = "Aucune sélection"

        # About dialog
        AboutTitle = "À propos du Gestionnaire de paquets Winget"
        AboutText = "Gestionnaire de paquets Winget v{0}`n`nÉcrit par {1}`nEmail: {2}`n`nInterface graphique pour Windows Package Manager (winget)`n`nFonctionnalités:`n- Afficher et gérer les paquets installés`n- Rechercher et installer de nouveaux paquets`n- Vérifier et installer les mises à jour`n- Liste organisée de 100 meilleures applications`n`nDate: {3}"

        # Usage/Help dialog
        UsageTitle = "Guide d'utilisation - Gestionnaire de paquets Winget"
        UsageText = @"
GESTIONNAIRE DE PAQUETS WINGET - GUIDE D'UTILISATION

ONGLET PAQUETS INSTALLÉS
━━━━━━━━━━━━━━━━━━━━━━━━
• Affiche tous les paquets installés sur votre système
• Lignes jaunes = Mises à jour disponibles
• Lignes vertes = À jour
• Cliquez sur les en-têtes de colonnes pour trier
• Utilisez la zone de recherche pour filtrer par nom
• Double-cliquez sur un paquet avec mise à jour pour l'installer

BOUTONS:
• Actualiser - Recharger la liste des paquets
• Vérifier MAJ - Rechercher les mises à jour
• Mettre à jour - Mettre à jour le paquet sélectionné
• Tout mettre à jour - Mettre à jour tous les paquets
• Désinstaller - Supprimer le paquet sélectionné

ONGLET RECHERCHER & INSTALLER
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
• Rechercher de nouveaux paquets dans le dépôt winget
• Tapez un terme et appuyez sur Entrée ou cliquez sur Rechercher
• Sélectionnez un paquet et cliquez sur Installer
• Cochez "Installation silencieuse" pour une installation automatique

ONGLET TOP 100 APPS
━━━━━━━━━━━━━━━━━━━
• Liste organisée d'applications Windows populaires
• Codées par couleur selon la catégorie
• Gris/atténué = Déjà installé
• Double-cliquez ou sélectionnez et cliquez sur Installer

CONSEILS
━━━━━━━━
• Exécutez en tant qu'administrateur pour toutes les fonctionnalités
• Certains paquets nécessitent des privilèges élevés
• Utilisez le séparateur pour redimensionner le journal
"@

        # Info messages
        InfoStartingUninstall = "Démarrage de la désinstallation de '{0}'"
        InfoCurrentVersion = "Version actuelle: {0}"
        InfoAttemptingUninstall = "Tentative de désinstallation standard..."
        InfoAttemptingForce = "Tentative de désinstallation forcée..."
        InfoSuccess = "SUCCÈS"
        InfoFailed = "ÉCHEC"
        InfoMsixDetected = "Paquet MSIX détecté, utilisation de l'ID de base: {0}"
    }

    IT = @{
        # Window title
        WindowTitle = "Gestore pacchetti Winget"
        Administrator = "Amministratore"

        # Menu items
        MenuFile = "File"
        MenuExport = "Esporta lista pacchetti..."
        MenuImport = "Importa lista pacchetti..."
        MenuExit = "Esci"
        MenuHelp = "Aiuto"
        MenuAbout = "Informazioni"
        MenuUsage = "Guida all'uso"
        MenuLanguage = "Lingua"

        # Tab names
        TabInstalled = "Pacchetti installati"
        TabSearch = "Cerca && Installa"
        TabTop100 = "Top 100 App"

        # Buttons
        BtnRefresh = "Aggiorna"
        BtnCheckUpdates = "Verifica aggiornam."
        BtnUpdate = "Aggiorna"
        BtnUpdateAll = "Aggiorna tutti"
        BtnUninstall = "Disinstalla"
        BtnExit = "Esci"
        BtnInstall = "Installa"
        BtnSearch = "Cerca"
        BtnShowAll = "Mostra tutti"
        BtnUpdatesOnly = "Solo aggiornamenti"

        # Labels
        LblSearch = "Cerca:"
        LblCommandLog = "Registro comandi:"
        LblSilentInstall = "Installazione silenziosa"
        LblTop100Desc = "Lista curata delle migliori app Windows"

        # Column headers
        ColName = "Nome"
        ColID = "ID"
        ColVersion = "Versione"
        ColAvailable = "Disponibile"
        ColSource = "Fonte"
        ColPublisher = "Editore"
        ColRank = "Grado"
        ColCategory = "Categoria"
        ColDescription = "Descrizione"

        # Status messages
        StatusRefreshing = "Aggiornamento elenco pacchetti..."
        StatusCheckingUpdates = "Verifica aggiornamenti..."
        StatusInstalling = "Installazione di"
        StatusUninstalling = "Disinstallazione di"
        StatusUpdating = "Aggiornamento di"
        StatusReady = "Pronto"
        StatusLoaded = "{0} pacchetti caricati"
        StatusUpdatesAvailable = "{0} aggiornamenti disponibili"
        StatusNoUpdates = "Tutti i pacchetti sono aggiornati"
        StatusSearching = "Ricerca in corso..."
        StatusNoResults = "Nessun risultato trovato"
        StatusFoundResults = "{0} pacchetti trovati"

        # Dialog messages
        DlgConfirmUninstall = "Sei sicuro di voler disinstallare '{0}'?"
        DlgConfirmUninstallTitle = "Conferma disinstallazione"
        DlgUninstallTip = "Suggerimento: Se la disinstallazione fallisce, chiudi l'applicazione o esegui come amministratore."
        DlgForceUninstall = "Disinstallazione standard fallita. Vuoi forzare la disinstallazione?"
        DlgForceUninstallTitle = "Fallito - Forzare disinstallazione?"
        DlgSuccess = "Successo"
        DlgFailed = "Fallito"
        DlgNoSelection = "Seleziona prima un pacchetto."
        DlgNoSelectionTitle = "Nessuna selezione"

        # About dialog
        AboutTitle = "Informazioni su Gestore pacchetti Winget"
        AboutText = "Gestore pacchetti Winget v{0}`n`nScritto da {1}`nEmail: {2}`n`nInterfaccia grafica per Windows Package Manager (winget)`n`nFunzionalità:`n- Visualizza e gestisci pacchetti installati`n- Cerca e installa nuovi pacchetti`n- Verifica e installa aggiornamenti`n- Lista curata di 100 migliori app`n`nData: {3}"

        # Usage/Help dialog
        UsageTitle = "Guida all'uso - Gestore pacchetti Winget"
        UsageText = @"
GESTORE PACCHETTI WINGET - GUIDA ALL'USO

SCHEDA PACCHETTI INSTALLATI
━━━━━━━━━━━━━━━━━━━━━━━━━━━
• Mostra tutti i pacchetti installati sul sistema
• Righe gialle = Aggiornamenti disponibili
• Righe verdi = Aggiornato
• Clicca sulle intestazioni delle colonne per ordinare
• Usa la casella di ricerca per filtrare per nome
• Doppio clic su un pacchetto con aggiornamento per installarlo

PULSANTI:
• Aggiorna - Ricarica l'elenco dei pacchetti
• Verifica aggiornam. - Cerca aggiornamenti disponibili
• Aggiorna - Aggiorna il pacchetto selezionato
• Aggiorna tutti - Aggiorna tutti i pacchetti
• Disinstalla - Rimuovi il pacchetto selezionato

SCHEDA CERCA & INSTALLA
━━━━━━━━━━━━━━━━━━━━━━━
• Cerca nuovi pacchetti nel repository winget
• Digita il termine e premi Invio o clicca Cerca
• Seleziona un pacchetto e clicca Installa
• Seleziona "Installazione silenziosa" per installazione automatica

SCHEDA TOP 100 APP
━━━━━━━━━━━━━━━━━━
• Lista curata di applicazioni Windows popolari
• Colorate per categoria
• Grigio/attenuato = Già installato
• Doppio clic o seleziona e clicca Installa

SUGGERIMENTI
━━━━━━━━━━━━
• Esegui come amministratore per funzionalità complete
• Alcuni pacchetti richiedono privilegi elevati
• Usa il separatore trascinabile per ridimensionare il registro
"@

        # Info messages
        InfoStartingUninstall = "Avvio disinstallazione di '{0}'"
        InfoCurrentVersion = "Versione attuale: {0}"
        InfoAttemptingUninstall = "Tentativo di disinstallazione standard..."
        InfoAttemptingForce = "Tentativo di disinstallazione forzata..."
        InfoSuccess = "SUCCESSO"
        InfoFailed = "FALLITO"
        InfoMsixDetected = "Pacchetto MSIX rilevato, utilizzo ID base: {0}"
    }
}

# Helper function to get localized string
function Get-LocalizedString {
    param([string]$Key)
    $value = $script:Strings[$script:CurrentLanguage][$Key]
    if ($null -eq $value) {
        # Fallback to English
        $value = $script:Strings["EN"][$Key]
    }
    if ($null -eq $value) {
        return $Key
    }
    return $value
}

# Helper function to apply language to all UI elements
function Apply-Language {
    # Update window title
    $adminSuffix = if ($isAdmin) { " ($(Get-LocalizedString 'Administrator'))" } else { "" }
    $form.Text = "$(Get-LocalizedString 'WindowTitle') v$($script:Version)$adminSuffix"

    # Update menu items
    $fileMenu.Text = Get-LocalizedString 'MenuFile'
    $exportMenuItem.Text = Get-LocalizedString 'MenuExport'
    $importMenuItem.Text = Get-LocalizedString 'MenuImport'
    $exitMenuItem.Text = Get-LocalizedString 'MenuExit'
    $helpMenu.Text = Get-LocalizedString 'MenuHelp'
    $aboutMenuItem.Text = Get-LocalizedString 'MenuAbout'
    $usageMenuItem.Text = Get-LocalizedString 'MenuUsage'
    $languageMenu.Text = Get-LocalizedString 'MenuLanguage'

    # Update tab names
    $tabInstalled.Text = Get-LocalizedString 'TabInstalled'
    $tabSearch.Text = Get-LocalizedString 'TabSearch'
    $tabTop50.Text = Get-LocalizedString 'TabTop100'

    # Update buttons - Installed tab
    $refreshButton.Text = Get-LocalizedString 'BtnRefresh'
    $checkUpdatesButton.Text = Get-LocalizedString 'BtnCheckUpdates'
    $updateButton.Text = Get-LocalizedString 'BtnUpdate'
    $updateAllButton.Text = Get-LocalizedString 'BtnUpdateAll'
    $uninstallButton.Text = Get-LocalizedString 'BtnUninstall'
    $exitButton.Text = Get-LocalizedString 'BtnExit'
    $showAllButton.Text = Get-LocalizedString 'BtnShowAll'
    $showUpdatesButton.Text = Get-LocalizedString 'BtnUpdatesOnly'

    # Update buttons - Search tab
    $searchButton.Text = Get-LocalizedString 'BtnSearch'
    $installButton.Text = Get-LocalizedString 'BtnInstall'
    $searchSilentCheckbox.Text = Get-LocalizedString 'LblSilentInstall'

    # Update buttons - Top 100 tab
    $top50InstallButton.Text = Get-LocalizedString 'BtnInstall'
    $top50SilentCheckbox.Text = Get-LocalizedString 'LblSilentInstall'

    # Update labels
    $searchLabel.Text = Get-LocalizedString 'LblSearch'
    $terminalLabel.Text = Get-LocalizedString 'LblCommandLog'
    $searchInstallLabel.Text = Get-LocalizedString 'LblSearch'
    $top50Label.Text = "$(Get-LocalizedString 'LblTop100Desc') ($($script:VersionDate))"

    # Update column headers - Installed packages
    $listView.Columns[0].Text = Get-LocalizedString 'ColName'
    $listView.Columns[1].Text = Get-LocalizedString 'ColID'
    $listView.Columns[2].Text = Get-LocalizedString 'ColVersion'
    $listView.Columns[3].Text = Get-LocalizedString 'ColAvailable'
    $listView.Columns[4].Text = Get-LocalizedString 'ColSource'

    # Update column headers - Search results
    $searchListView.Columns[0].Text = Get-LocalizedString 'ColName'
    $searchListView.Columns[1].Text = Get-LocalizedString 'ColID'
    $searchListView.Columns[2].Text = Get-LocalizedString 'ColVersion'
    $searchListView.Columns[3].Text = Get-LocalizedString 'ColPublisher'
    $searchListView.Columns[4].Text = Get-LocalizedString 'ColSource'

    # Update column headers - Top 100
    $top50ListView.Columns[0].Text = Get-LocalizedString 'ColRank'
    $top50ListView.Columns[1].Text = Get-LocalizedString 'ColName'
    $top50ListView.Columns[2].Text = Get-LocalizedString 'ColID'
    $top50ListView.Columns[3].Text = Get-LocalizedString 'ColCategory'
    $top50ListView.Columns[4].Text = Get-LocalizedString 'ColDescription'

    # Update status
    $statusLabel.Text = Get-LocalizedString 'StatusReady'
}

# Cache file path for instant startup
$script:CacheFolder = Join-Path $env:LOCALAPPDATA "WingetManager"
$script:CacheFile = Join-Path $script:CacheFolder "packages_cache.json"

# Ensure cache folder exists
if (-not (Test-Path $script:CacheFolder)) {
    New-Item -ItemType Directory -Path $script:CacheFolder -Force | Out-Null
}

# Security validation helper functions
function Test-PackageIdSecurity {
    param([string]$packageId)

    if ([string]::IsNullOrWhiteSpace($packageId)) {
        return $false
    }

    # Package ID length validation (reasonable limits)
    if ($packageId.Length -gt 200) {
        return $false
    }

    # Check for potentially dangerous characters for command injection
    if ($packageId -match '[;&|`<>]') {
        return $false
    }

    return $true
}

function Test-InputSecurity {
    param([string]$input, [int]$maxLength = 200)

    if ([string]::IsNullOrWhiteSpace($input)) {
        return $false
    }

    if ($input.Length -gt $maxLength) {
        return $false
    }

    # Check for command injection patterns
    if ($input -match '[;&|`<>]') {
        return $false
    }

    return $true
}

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

# Create the main form
$form = New-Object System.Windows.Forms.Form
$form.Text = if ($isAdmin) { "Winget Package Manager v$($script:Version) (Administrator)" } else { "Winget Package Manager v$($script:Version)" }
$form.Size = New-Object System.Drawing.Size(1100, 900)
$form.StartPosition = "CenterScreen"
$form.MinimumSize = New-Object System.Drawing.Size(1000, 600)
$form.WindowState = [System.Windows.Forms.FormWindowState]::Maximized

# Create Menu Bar
$menuStrip = New-Object System.Windows.Forms.MenuStrip

# File menu
$fileMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$fileMenu.Text = Get-LocalizedString 'MenuFile'

$exportMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$exportMenuItem.Text = Get-LocalizedString 'MenuExport'
$exportMenuItem.Add_Click({ Export-PackageList })

$importMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$importMenuItem.Text = Get-LocalizedString 'MenuImport'
$importMenuItem.Add_Click({ Import-PackageList })

$exitMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$exitMenuItem.Text = Get-LocalizedString 'MenuExit'
$exitMenuItem.Add_Click({ $form.Close() })

$fileMenu.DropDownItems.Add($exportMenuItem) | Out-Null
$fileMenu.DropDownItems.Add($importMenuItem) | Out-Null
$fileMenu.DropDownItems.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null
$fileMenu.DropDownItems.Add($exitMenuItem) | Out-Null

# Language menu
$languageMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$languageMenu.Text = Get-LocalizedString 'MenuLanguage'

# Create language menu items
$langEN = New-Object System.Windows.Forms.ToolStripMenuItem
$langEN.Text = "English"
$langEN.Tag = "EN"
$langEN.Add_Click({
    $script:CurrentLanguage = "EN"
    Apply-Language
    # Update checkmarks
    foreach ($item in $languageMenu.DropDownItems) { $item.Checked = ($item.Tag -eq $script:CurrentLanguage) }
})

$langDE = New-Object System.Windows.Forms.ToolStripMenuItem
$langDE.Text = "Deutsch"
$langDE.Tag = "DE"
$langDE.Add_Click({
    $script:CurrentLanguage = "DE"
    Apply-Language
    foreach ($item in $languageMenu.DropDownItems) { $item.Checked = ($item.Tag -eq $script:CurrentLanguage) }
})

$langFR = New-Object System.Windows.Forms.ToolStripMenuItem
$langFR.Text = "Français"
$langFR.Tag = "FR"
$langFR.Add_Click({
    $script:CurrentLanguage = "FR"
    Apply-Language
    foreach ($item in $languageMenu.DropDownItems) { $item.Checked = ($item.Tag -eq $script:CurrentLanguage) }
})

$langIT = New-Object System.Windows.Forms.ToolStripMenuItem
$langIT.Text = "Italiano"
$langIT.Tag = "IT"
$langIT.Add_Click({
    $script:CurrentLanguage = "IT"
    Apply-Language
    foreach ($item in $languageMenu.DropDownItems) { $item.Checked = ($item.Tag -eq $script:CurrentLanguage) }
})

# Set initial checkmark based on detected language
$langEN.Checked = ($script:CurrentLanguage -eq "EN")
$langDE.Checked = ($script:CurrentLanguage -eq "DE")
$langFR.Checked = ($script:CurrentLanguage -eq "FR")
$langIT.Checked = ($script:CurrentLanguage -eq "IT")

$languageMenu.DropDownItems.Add($langEN) | Out-Null
$languageMenu.DropDownItems.Add($langDE) | Out-Null
$languageMenu.DropDownItems.Add($langFR) | Out-Null
$languageMenu.DropDownItems.Add($langIT) | Out-Null

# Help menu
$helpMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$helpMenu.Text = Get-LocalizedString 'MenuHelp'

# Usage Guide menu item
$usageMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$usageMenuItem.Text = Get-LocalizedString 'MenuUsage'
$usageMenuItem.Add_Click({
    # Create a form to display usage guide
    $usageForm = New-Object System.Windows.Forms.Form
    $usageForm.Text = Get-LocalizedString 'UsageTitle'
    $usageForm.Size = New-Object System.Drawing.Size(650, 550)
    $usageForm.StartPosition = "CenterScreen"
    $usageForm.MinimumSize = New-Object System.Drawing.Size(500, 400)
    $usageForm.BackColor = [System.Drawing.Color]::White

    $usageTextBox = New-Object System.Windows.Forms.RichTextBox
    $usageTextBox.ReadOnly = $true
    $usageTextBox.BorderStyle = [System.Windows.Forms.BorderStyle]::None
    $usageTextBox.Dock = [System.Windows.Forms.DockStyle]::Fill
    $usageTextBox.Font = New-Object System.Drawing.Font("Segoe UI", 10)
    $usageTextBox.Text = Get-LocalizedString 'UsageText'
    $usageTextBox.BackColor = [System.Drawing.Color]::White
    $usageTextBox.Padding = New-Object System.Windows.Forms.Padding(10)

    # Bottom panel for button
    $buttonPanel = New-Object System.Windows.Forms.Panel
    $buttonPanel.Height = 50
    $buttonPanel.Dock = [System.Windows.Forms.DockStyle]::Bottom
    $buttonPanel.BackColor = [System.Drawing.Color]::FromArgb(240, 240, 240)

    $closeButton = New-Object System.Windows.Forms.Button
    $closeButton.Text = "OK"
    $closeButton.Size = New-Object System.Drawing.Size(100, 35)
    $closeButton.Location = New-Object System.Drawing.Point(270, 8)
    $closeButton.Add_Click({ $usageForm.Close() })
    $closeButton.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 212)
    $closeButton.ForeColor = [System.Drawing.Color]::White
    $closeButton.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $buttonPanel.Controls.Add($closeButton)

    # Center button on panel resize
    $buttonPanel.Add_Resize({
        $closeButton.Location = New-Object System.Drawing.Point(([Math]::Floor(($buttonPanel.Width - $closeButton.Width) / 2)), 8)
    })

    $usageForm.Controls.Add($usageTextBox)
    $usageForm.Controls.Add($buttonPanel)
    $usageForm.ShowDialog() | Out-Null
})
$helpMenu.DropDownItems.Add($usageMenuItem) | Out-Null
$helpMenu.DropDownItems.Add((New-Object System.Windows.Forms.ToolStripSeparator)) | Out-Null

# About menu item
$aboutMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$aboutMenuItem.Text = Get-LocalizedString 'MenuAbout'
$aboutMenuItem.Add_Click({
    $aboutText = Get-LocalizedString 'AboutText'
    $aboutText = $aboutText -f $script:Version, $script:Author, $script:Email, $script:VersionDate
    [System.Windows.Forms.MessageBox]::Show(
        $aboutText,
        (Get-LocalizedString 'AboutTitle'),
        "OK",
        "Information"
    )
})
$helpMenu.DropDownItems.Add($aboutMenuItem) | Out-Null

# Author info (right-aligned)
$authorLabel = New-Object System.Windows.Forms.ToolStripLabel
$authorLabel.Text = "Written by $($script:Author) ($($script:Email))"
$authorLabel.Alignment = [System.Windows.Forms.ToolStripItemAlignment]::Right
$authorLabel.ForeColor = [System.Drawing.Color]::Gray

$menuStrip.Items.Add($fileMenu) | Out-Null
$menuStrip.Items.Add($languageMenu) | Out-Null
$menuStrip.Items.Add($helpMenu) | Out-Null
$menuStrip.Items.Add($authorLabel) | Out-Null
$form.MainMenuStrip = $menuStrip
# MenuStrip will be added to form later, after SplitContainer, to ensure proper dock order

# Create SplitContainer for draggable divider between tabs and console
$splitContainer = New-Object System.Windows.Forms.SplitContainer
$splitContainer.Dock = [System.Windows.Forms.DockStyle]::Fill
$splitContainer.Orientation = [System.Windows.Forms.Orientation]::Horizontal
$splitContainer.BorderStyle = [System.Windows.Forms.BorderStyle]::None
$splitContainer.SplitterWidth = 8
$splitContainer.BackColor = [System.Drawing.Color]::FromArgb(200, 200, 200)
# Panel1 (top) = tabs, Panel2 (bottom) = console
# SplitterDistance will be set after form is shown to use 80% for tabs

# Create TabControl
$tabControl = New-Object System.Windows.Forms.TabControl
$tabControl.Dock = [System.Windows.Forms.DockStyle]::Fill
$tabControl.SizeMode = [System.Windows.Forms.TabSizeMode]::Fixed
$tabControl.ItemSize = New-Object System.Drawing.Size(120, 40)  # Width, Height - doubled tab height
$tabControl.Font = New-Object System.Drawing.Font("Segoe UI", 10)

# Create panel for terminal/log with label
$terminalPanel = New-Object System.Windows.Forms.Panel
$terminalPanel.Dock = [System.Windows.Forms.DockStyle]::Fill

$terminalLabel = New-Object System.Windows.Forms.Label
$terminalLabel.Location = New-Object System.Drawing.Point(5, 5)
$terminalLabel.Size = New-Object System.Drawing.Size(100, 20)
$terminalLabel.Text = "Command Log:"
$terminalLabel.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left

$terminalBox = New-Object System.Windows.Forms.TextBox
$terminalBox.Location = New-Object System.Drawing.Point(5, 25)
$terminalBox.Multiline = $true
$terminalBox.ScrollBars = "Vertical"
$terminalBox.ReadOnly = $true
$terminalBox.BackColor = [System.Drawing.Color]::Black
$terminalBox.ForeColor = [System.Drawing.Color]::LightGreen
$terminalBox.Font = New-Object System.Drawing.Font("Consolas", 9)
$terminalBox.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Track if user is manually scrolling/selecting in terminal
$script:terminalUserScrolling = $false

# Helper function to scroll terminal only if user isn't actively selecting
function Scroll-TerminalIfNeeded {
    # Don't auto-scroll if user has text selected (they're copying)
    if ($terminalBox.SelectionLength -eq 0 -and -not $script:terminalUserScrolling) {
        $terminalBox.SelectionStart = $terminalBox.TextLength
        $terminalBox.ScrollToCaret()
    }
}

# Track when user clicks in terminal (starts manual interaction)
$terminalBox.Add_MouseDown({
    $script:terminalUserScrolling = $true
})

# Track when user releases mouse (ends selection)
$terminalBox.Add_MouseUp({
    # If no text is selected, resume auto-scroll behavior
    if ($terminalBox.SelectionLength -eq 0) {
        $script:terminalUserScrolling = $false
    }
})

# When terminal loses focus, resume auto-scroll
$terminalBox.Add_Leave({
    $script:terminalUserScrolling = $false
})

# Add controls to terminal panel
$terminalPanel.Controls.Add($terminalBox)
$terminalPanel.Controls.Add($terminalLabel)

# Handle terminal panel resize to adjust textbox
$terminalPanel.Add_Resize({
    $terminalBox.Size = New-Object System.Drawing.Size(($terminalPanel.ClientSize.Width - 10), ($terminalPanel.ClientSize.Height - 30))
})

# Function to clean text fields (remove corrupted Unicode characters like ellipsis)
function Clean-TextField {
    param([string]$text)
    if ([string]::IsNullOrEmpty($text)) { return "" }

    # Remove corrupted Unicode ellipsis and other problematic characters
    # Use character codes to avoid encoding issues in source file
    $cleaned = $text

    # Remove trailing non-ASCII characters (corrupted ellipsis shows as random chars at end)
    # Match any non-ASCII characters at the end of the string
    $cleaned = $cleaned -replace '[^\x00-\x7F]+$', ''

    # Remove leading non-ASCII characters (like ª before "winget")
    $cleaned = $cleaned -replace '^[^\x00-\x7F]+', ''

    # Remove common corrupted patterns in the middle too (2+ consecutive non-ASCII)
    $cleaned = $cleaned -replace '[^\x00-\x7F]{2,}', ' '

    # Remove isolated non-ASCII characters surrounded by spaces or at word boundaries
    $cleaned = $cleaned -replace '\s[^\x00-\x7F]\s', ' '
    $cleaned = $cleaned -replace '\s[^\x00-\x7F]$', ''
    $cleaned = $cleaned -replace '^[^\x00-\x7F]\s', ''

    $cleaned = $cleaned.Trim()
    return $cleaned
}

# Function to clean winget output (remove progress spinners and control characters)
function Clean-WingetOutput {
    param([string]$output)

    # Remove ANSI escape sequences
    $cleaned = $output -replace '\x1b\[[0-9;]*[a-zA-Z]', ''

    # Remove backspace characters and what they're erasing
    $cleaned = $cleaned -replace '.\x08', ''

    # Remove carriage returns that cause overwriting (progress indicators)
    # Split by CR, keep only the last non-empty segment of each line
    $lines = $cleaned -split "`n"
    $cleanedLines = @()

    foreach ($line in $lines) {
        if ($line -match "`r") {
            # Split by CR and find the last non-empty segment
            # This handles both CRLF endings (trailing empty segment) and progress overwrites
            $segments = $line -split "`r"
            $finalSegment = ""
            for ($i = $segments.Count - 1; $i -ge 0; $i--) {
                if ($segments[$i].Trim() -ne "") {
                    $finalSegment = $segments[$i]
                    break
                }
            }
            if ($finalSegment.Trim() -ne "") {
                $cleanedLines += $finalSegment
            }
        } else {
            if ($line.Trim() -ne "") {
                $cleanedLines += $line
            }
        }
    }

    # Remove only lines that are purely progress indicators (be less aggressive)
    $cleanedLines = $cleanedLines | Where-Object {
        $trimmed = $_.Trim()
        # Skip empty lines
        if ($trimmed -eq "") { return $false }
        # Skip lines that are just single spinner characters
        if ($trimmed -match '^[\-\\|/]$') { return $false }
        # Skip lines that are ONLY progress bar characters (very short lines)
        if ($trimmed.Length -lt 5 -and $trimmed -match '^[\s\-\\|/\[\]=#]+$') { return $false }
        # Skip lines with very high percentage of non-ASCII (likely Unicode progress bars)
        $nonAsciiCount = ([regex]::Matches($trimmed, '[^\x00-\x7F]')).Count
        if ($trimmed.Length -gt 0 -and $nonAsciiCount -gt ($trimmed.Length * 0.7)) { return $false }
        return $true
    }

    return ($cleanedLines -join "`r`n")
}

# Function to log to terminal
function Write-Log {
    param([string]$message, [switch]$NoClean)
    $timestamp = Get-Date -Format "HH:mm:ss"

    # Clean the message unless NoClean is specified
    if (-not $NoClean) {
        $message = Clean-WingetOutput $message
    }

    if ($message.Trim() -ne "") {
        $terminalBox.AppendText("[$timestamp] $message`r`n")
        Scroll-TerminalIfNeeded
        $form.Refresh()
    }
}

# Function to log informational messages
function Write-Info {
    param([string]$message)
    $timestamp = Get-Date -Format "HH:mm:ss"
    $terminalBox.AppendText("[$timestamp] INFO: $message`r`n")
    Scroll-TerminalIfNeeded
    $form.Refresh()
}

# Spinner animation for command log
$script:spinnerChars = @('|', '/', '-', '\')
$script:spinnerIndex = 0
$script:spinnerActive = $false
$script:spinnerLineStart = 0
$script:spinnerMessage = ""

# Timer for spinner animation
$script:spinnerTimer = New-Object System.Windows.Forms.Timer
$script:spinnerTimer.Interval = 250  # 250ms between frames (Performance optimized: reduced from 150ms)

$script:spinnerTimer.Add_Tick({
    if ($script:spinnerActive) {
        $script:spinnerIndex = ($script:spinnerIndex + 1) % 4
        $spinChar = $script:spinnerChars[$script:spinnerIndex]

        # Update the spinner line
        $newText = "[$spinChar] $($script:spinnerMessage)"

        # Remove the old spinner line and add new one
        $text = $terminalBox.Text
        if ($script:spinnerLineStart -lt $text.Length) {
            $terminalBox.Select($script:spinnerLineStart, $text.Length - $script:spinnerLineStart)
            $terminalBox.SelectedText = $newText
        }
        Scroll-TerminalIfNeeded
    }
})

# Function to start spinner
function Start-Spinner {
    param([string]$message)
    $script:spinnerMessage = $message
    $script:spinnerIndex = 0
    $script:spinnerLineStart = $terminalBox.TextLength
    $terminalBox.AppendText("[|] $message")
    Scroll-TerminalIfNeeded
    $script:spinnerActive = $true
    $script:spinnerTimer.Start()
    $form.Refresh()
}

# Function to stop spinner
function Stop-Spinner {
    param([string]$finalMessage = "Done")
    $script:spinnerTimer.Stop()
    $script:spinnerActive = $false

    # Replace spinner line with final message
    $text = $terminalBox.Text
    if ($script:spinnerLineStart -lt $text.Length) {
        $terminalBox.Select($script:spinnerLineStart, $text.Length - $script:spinnerLineStart)
        $timestamp = Get-Date -Format "HH:mm:ss"
        $terminalBox.SelectedText = "[$timestamp] $finalMessage`r`n"
    }
    Scroll-TerminalIfNeeded
    $form.Refresh()
}

# Function to update progress line in-place (for download progress)
$script:progressLineStart = -1

function Write-Progress-Line {
    param([string]$message)

    # If no progress line started, start one
    if ($script:progressLineStart -eq -1) {
        $script:progressLineStart = $terminalBox.TextLength
        $terminalBox.AppendText($message)
    } else {
        # Replace existing progress line
        $currentLength = $terminalBox.TextLength - $script:progressLineStart
        if ($currentLength -gt 0) {
            $terminalBox.Select($script:progressLineStart, $currentLength)
            $terminalBox.SelectedText = $message
        }
    }
    Scroll-TerminalIfNeeded
    $form.Refresh()
}

function End-Progress-Line {
    if ($script:progressLineStart -ne -1) {
        $terminalBox.AppendText("`r`n")
        $script:progressLineStart = -1
        Scroll-TerminalIfNeeded
        $form.Refresh()
    }
}

# Function to run winget with live progress output
function Invoke-WingetWithProgress {
    param(
        [string]$Arguments,
        [string]$Description
    )

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "winget"
    $psi.Arguments = $Arguments
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $psi

    $outputBuilder = New-Object System.Text.StringBuilder
    $lastProgressTime = Get-Date

    try {
        $process.Start() | Out-Null

        # Read output line by line
        while (-not $process.StandardOutput.EndOfStream) {
            $line = $process.StandardOutput.ReadLine()
            if ($line -ne $null) {
                # Check if it's a progress line (contains MB, KB, %, download speed indicators)
                if ($line -match '(\d+\.?\d*\s*(MB|KB|GB|B)|\d+\s*%|downloading|[0-9.]+\s*(MB|KB)/s)' -or $line -match '^\s*[-\\|/]') {
                    # Update progress in-place
                    $cleanLine = $line -replace '[\x00-\x1F\x7F]', '' -replace '\s+', ' '
                    $cleanLine = $cleanLine.Trim()
                    if ($cleanLine.Length -gt 0 -and $cleanLine -notmatch '^[-\\|/]+$') {
                        Write-Progress-Line "    $cleanLine"
                    }
                } else {
                    # Regular line - end any progress and write normally
                    End-Progress-Line
                    $cleanLine = Clean-WingetOutput $line
                    if ($cleanLine.Trim().Length -gt 0) {
                        $timestamp = Get-Date -Format "HH:mm:ss"
                        $terminalBox.AppendText("[$timestamp] $cleanLine`r`n")
                        Scroll-TerminalIfNeeded
                        $form.Refresh()
                    }
                }
                [void]$outputBuilder.AppendLine($line)
            }

            # Process UI events to keep responsive
            [System.Windows.Forms.Application]::DoEvents()
        }

        # Read any remaining stderr
        $stderr = $process.StandardError.ReadToEnd()
        if ($stderr.Trim().Length -gt 0) {
            [void]$outputBuilder.AppendLine($stderr)
        }

        $process.WaitForExit()
        End-Progress-Line

        return @{
            Output = $outputBuilder.ToString()
            ExitCode = $process.ExitCode
        }
    }
    catch {
        End-Progress-Line
        return @{
            Output = $_.Exception.Message
            ExitCode = -1
        }
    }
    finally {
        if ($process -ne $null) {
            $process.Dispose()
        }
    }
}

# Tab 1: Installed Packages
$tabInstalled = New-Object System.Windows.Forms.TabPage
$tabInstalled.Text = "Installed Packages"
$tabInstalled.UseVisualStyleBackColor = $true

# Tab 2: Search & Install
$tabSearch = New-Object System.Windows.Forms.TabPage
$tabSearch.Text = "Search & Install"
$tabSearch.UseVisualStyleBackColor = $true

# Tab 3: Top 100 Apps
$tabTop50 = New-Object System.Windows.Forms.TabPage
$tabTop50.Text = "Top 100 Apps"
$tabTop50.UseVisualStyleBackColor = $true

# Create a list view for installed packages
$listView = New-Object System.Windows.Forms.ListView
$listView.Location = New-Object System.Drawing.Point(10, 70)
$listView.Size = New-Object System.Drawing.Size(1030, 440)
$listView.View = [System.Windows.Forms.View]::Details
$listView.FullRowSelect = $true
$listView.GridLines = $true
$listView.MultiSelect = $false
$listView.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Add columns for installed packages
$listView.Columns.Add("Name", 250) | Out-Null
$listView.Columns.Add("ID", 220) | Out-Null
$listView.Columns.Add("Current Version", 120) | Out-Null
$listView.Columns.Add("Available Version", 120) | Out-Null
$listView.Columns.Add("Update Status", 100) | Out-Null
$listView.Columns.Add("Source", 80) | Out-Null

# Create buttons for Installed Packages tab - Row 1
$refreshButton = New-Object System.Windows.Forms.Button
$refreshButton.Location = New-Object System.Drawing.Point(10, 10)
$refreshButton.Size = New-Object System.Drawing.Size(100, 30)
$refreshButton.Text = "Refresh"
$refreshButton.UseVisualStyleBackColor = $true

$checkUpdatesButton = New-Object System.Windows.Forms.Button
$checkUpdatesButton.Location = New-Object System.Drawing.Point(120, 10)
$checkUpdatesButton.Size = New-Object System.Drawing.Size(120, 30)
$checkUpdatesButton.Text = "Check Updates"
$checkUpdatesButton.UseVisualStyleBackColor = $true

$updateButton = New-Object System.Windows.Forms.Button
$updateButton.Location = New-Object System.Drawing.Point(250, 10)
$updateButton.Size = New-Object System.Drawing.Size(100, 30)
$updateButton.Text = "Update"
$updateButton.UseVisualStyleBackColor = $true
$updateButton.Enabled = $false
$updateButton.BackColor = [System.Drawing.Color]::LightGreen

$updateAllButton = New-Object System.Windows.Forms.Button
$updateAllButton.Location = New-Object System.Drawing.Point(250, 10)
$updateAllButton.Size = New-Object System.Drawing.Size(100, 30)
$updateAllButton.Text = "Update All"
$updateAllButton.UseVisualStyleBackColor = $true
$updateAllButton.Enabled = $false
$updateAllButton.BackColor = [System.Drawing.Color]::LightBlue

$uninstallButton = New-Object System.Windows.Forms.Button
$uninstallButton.Location = New-Object System.Drawing.Point(360, 10)
$uninstallButton.Size = New-Object System.Drawing.Size(100, 30)
$uninstallButton.Text = "Uninstall"
$uninstallButton.UseVisualStyleBackColor = $true
$uninstallButton.Enabled = $false
$uninstallButton.BackColor = [System.Drawing.Color]::LightCoral

$exitButton = New-Object System.Windows.Forms.Button
$exitButton.Location = New-Object System.Drawing.Point(470, 10)
$exitButton.Size = New-Object System.Drawing.Size(80, 30)
$exitButton.Text = "Exit"
$exitButton.UseVisualStyleBackColor = $true
$exitButton.BackColor = [System.Drawing.Color]::Silver

# Create search controls for Installed Packages tab
$searchLabel = New-Object System.Windows.Forms.Label
$searchLabel.Location = New-Object System.Drawing.Point(690, 15)
$searchLabel.Size = New-Object System.Drawing.Size(50, 20)
$searchLabel.Text = "Filter:"

$searchBox = New-Object System.Windows.Forms.TextBox
$searchBox.Location = New-Object System.Drawing.Point(740, 12)
$searchBox.Size = New-Object System.Drawing.Size(200, 25)

# Create filter buttons - Row 2
$showAllButton = New-Object System.Windows.Forms.Button
$showAllButton.Location = New-Object System.Drawing.Point(10, 45)
$showAllButton.Size = New-Object System.Drawing.Size(80, 25)
$showAllButton.Text = "Show All"
$showAllButton.UseVisualStyleBackColor = $true

$showUpdatesButton = New-Object System.Windows.Forms.Button
$showUpdatesButton.Location = New-Object System.Drawing.Point(100, 45)
$showUpdatesButton.Size = New-Object System.Drawing.Size(100, 25)
$showUpdatesButton.Text = "Updates Only"
$showUpdatesButton.UseVisualStyleBackColor = $true


# Create progress bar (shared)
$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Location = New-Object System.Drawing.Point(10, 520)
$progressBar.Size = New-Object System.Drawing.Size(1030, 20)
$progressBar.Style = "Continuous"
$progressBar.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Create status label (shared)
$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Location = New-Object System.Drawing.Point(10, 545)
$statusLabel.Size = New-Object System.Drawing.Size(1030, 50)
$statusLabel.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$adminStatus = if ($isAdmin) { "Running as Administrator [OK]" } else { "[WARNING] Not running as Administrator - some uninstalls may fail" }
$statusLabel.Text = "$adminStatus`nReady. Click 'Refresh List' to load packages, then 'Check Updates' to see available updates."

# ===== SEARCH & INSTALL TAB CONTROLS =====

# Search box and button
$searchInstallLabel = New-Object System.Windows.Forms.Label
$searchInstallLabel.Location = New-Object System.Drawing.Point(10, 15)
$searchInstallLabel.Size = New-Object System.Drawing.Size(80, 20)
$searchInstallLabel.Text = "Search for:"

$searchInstallBox = New-Object System.Windows.Forms.TextBox
$searchInstallBox.Location = New-Object System.Drawing.Point(90, 12)
$searchInstallBox.Size = New-Object System.Drawing.Size(300, 25)

$searchButton = New-Object System.Windows.Forms.Button
$searchButton.Location = New-Object System.Drawing.Point(400, 10)
$searchButton.Size = New-Object System.Drawing.Size(100, 30)
$searchButton.Text = "Search"
$searchButton.UseVisualStyleBackColor = $true
$searchButton.BackColor = [System.Drawing.Color]::LightBlue

$searchSilentCheckbox = New-Object System.Windows.Forms.CheckBox
$searchSilentCheckbox.Size = New-Object System.Drawing.Size(100, 24)
$searchSilentCheckbox.Text = "Silent Install"
$searchSilentCheckbox.Checked = $true
# Position will be set by Update-TabControlLayout

$installButton = New-Object System.Windows.Forms.Button
$installButton.Size = New-Object System.Drawing.Size(100, 30)
$installButton.Text = "Install"
$installButton.UseVisualStyleBackColor = $true
$installButton.Enabled = $false
$installButton.BackColor = [System.Drawing.Color]::LightGreen
# Position will be set by Update-TabControlLayout

# List view for search results
$searchListView = New-Object System.Windows.Forms.ListView
$searchListView.Location = New-Object System.Drawing.Point(10, 50)
$searchListView.Size = New-Object System.Drawing.Size(1030, 460)
$searchListView.View = [System.Windows.Forms.View]::Details
$searchListView.FullRowSelect = $true
$searchListView.GridLines = $true
$searchListView.MultiSelect = $false
$searchListView.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Add columns for search results
$searchListView.Columns.Add("Name", 300) | Out-Null
$searchListView.Columns.Add("ID", 250) | Out-Null
$searchListView.Columns.Add("Version", 120) | Out-Null
$searchListView.Columns.Add("Publisher", 200) | Out-Null
$searchListView.Columns.Add("Source", 80) | Out-Null

# Top 100 Apps controls
$top50Label = New-Object System.Windows.Forms.Label
$top50Label.Location = New-Object System.Drawing.Point(10, 12)
$top50Label.Size = New-Object System.Drawing.Size(400, 20)
$top50Label.Text = "Curated list of top-rated Windows apps (2025-12-17)"
$top50Label.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Italic)

$top50SilentCheckbox = New-Object System.Windows.Forms.CheckBox
$top50SilentCheckbox.Size = New-Object System.Drawing.Size(100, 24)
$top50SilentCheckbox.Text = "Silent Install"
$top50SilentCheckbox.Checked = $true
# Position will be set by Update-TabControlLayout

$top50InstallButton = New-Object System.Windows.Forms.Button
$top50InstallButton.Size = New-Object System.Drawing.Size(100, 30)
$top50InstallButton.Text = "Install"
$top50InstallButton.UseVisualStyleBackColor = $true
$top50InstallButton.Enabled = $false
$top50InstallButton.BackColor = [System.Drawing.Color]::LightGreen
# Position will be set by Update-TabControlLayout

# List view for Top 100 apps
$top50ListView = New-Object System.Windows.Forms.ListView
$top50ListView.Location = New-Object System.Drawing.Point(10, 45)
$top50ListView.Size = New-Object System.Drawing.Size(1030, 465)
$top50ListView.View = [System.Windows.Forms.View]::Details
$top50ListView.FullRowSelect = $true
$top50ListView.GridLines = $true
$top50ListView.MultiSelect = $false
$top50ListView.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

# Add columns for Top 100 apps
$top50ListView.Columns.Add("Rank", 45) | Out-Null
$top50ListView.Columns.Add("Name", 180) | Out-Null
$top50ListView.Columns.Add("ID", 220) | Out-Null
$top50ListView.Columns.Add("Category", 100) | Out-Null
$top50ListView.Columns.Add("Description", 450) | Out-Null

# Top 100 Apps Data - Curated list based on research from 2025-12-17
# Sources: TechSpot, Geeky Gadgets, Neowin, MajorGeeks, BGR, Windows Forum
$script:top100Apps = @(
    # AI & Machine Learning (NEW CATEGORY)
    @{ Rank=1; Name="Claude"; ID="Anthropic.Claude"; Category="AI"; Description="Anthropic's AI assistant desktop app for intelligent conversations and coding help" }
    @{ Rank=2; Name="ChatGPT"; ID="lencx.ChatGPT"; Category="AI"; Description="OpenAI's ChatGPT desktop wrapper for AI-powered conversations" }
    @{ Rank=3; Name="Ollama"; ID="Ollama.Ollama"; Category="AI"; Description="Run large language models locally on your machine with simple CLI" }
    @{ Rank=4; Name="LM Studio"; ID="ElementLabs.LMStudio"; Category="AI"; Description="Discover, download, and run local LLMs with user-friendly interface" }
    @{ Rank=5; Name="Cursor"; ID="Anysphere.Cursor"; Category="AI"; Description="AI-first code editor built on VS Code with integrated AI assistance" }
    @{ Rank=6; Name="Jan"; ID="Jan.Jan"; Category="AI"; Description="Open-source ChatGPT alternative that runs 100% offline on your computer" }
    @{ Rank=7; Name="ComfyUI"; ID="Comfy.ComfyUI-Desktop"; Category="AI"; Description="Powerful modular Stable Diffusion GUI for AI image generation" }
    @{ Rank=8; Name="Chatbox"; ID="Bin-Huang.Chatbox"; Category="AI"; Description="Desktop client for ChatGPT, Claude, and other AI models" }
    @{ Rank=9; Name="Cherry Studio"; ID="kangfenmao.CherryStudio"; Category="AI"; Description="Multi-model AI chat client supporting GPT, Claude, Gemini, and local models" }
    @{ Rank=10; Name="Poe"; ID="Quora.Poe"; Category="AI"; Description="Access multiple AI chatbots including GPT-4, Claude, and others in one app" }
    @{ Rank=11; Name="Buzz"; ID="ChidiWilliams.Buzz"; Category="AI"; Description="Transcribe and translate audio using OpenAI Whisper locally" }
    @{ Rank=12; Name="Perplexity Comet"; ID="Perplexity.Comet"; Category="AI"; Description="AI-powered search and research assistant from Perplexity" }

    # Browsers
    @{ Rank=13; Name="Google Chrome"; ID="Google.Chrome"; Category="Browser"; Description="World's most popular web browser with extensive extension ecosystem" }
    @{ Rank=14; Name="Mozilla Firefox"; ID="Mozilla.Firefox"; Category="Browser"; Description="Privacy-focused open-source browser with strong customization options" }
    @{ Rank=15; Name="Brave Browser"; ID="Brave.Brave"; Category="Browser"; Description="Privacy-first browser with built-in ad blocker and crypto rewards" }
    @{ Rank=16; Name="Vivaldi"; ID="Vivaldi.Vivaldi"; Category="Browser"; Description="Highly customizable browser with built-in productivity tools" }

    # Development Tools
    @{ Rank=17; Name="Visual Studio Code"; ID="Microsoft.VisualStudioCode"; Category="Development"; Description="Lightweight but powerful code editor with extensive extension marketplace" }
    @{ Rank=18; Name="Git"; ID="Git.Git"; Category="Development"; Description="Distributed version control system, essential for modern development" }
    @{ Rank=19; Name="Windows Terminal"; ID="Microsoft.WindowsTerminal"; Category="Development"; Description="Modern terminal app with tabs, themes, and GPU-accelerated rendering" }
    @{ Rank=20; Name="Node.js LTS"; ID="OpenJS.NodeJS.LTS"; Category="Development"; Description="JavaScript runtime for server-side development and tooling" }
    @{ Rank=21; Name="Python 3"; ID="Python.Python.3.12"; Category="Development"; Description="Versatile programming language for scripting, AI, and web development" }
    @{ Rank=22; Name="Docker Desktop"; ID="Docker.DockerDesktop"; Category="Development"; Description="Container platform for building and deploying applications" }
    @{ Rank=23; Name="Notepad++"; ID="Notepad++.Notepad++"; Category="Development"; Description="Fast and feature-rich text editor with syntax highlighting" }
    @{ Rank=24; Name="Sublime Text 4"; ID="SublimeHQ.SublimeText.4"; Category="Development"; Description="Sophisticated text editor with lightning-fast performance" }
    @{ Rank=25; Name="Postman"; ID="Postman.Postman"; Category="Development"; Description="API development platform for building and testing APIs" }
    @{ Rank=26; Name="IntelliJ IDEA Community"; ID="JetBrains.IntelliJIDEA.Community"; Category="Development"; Description="Powerful Java IDE with smart code completion and refactoring" }
    @{ Rank=27; Name="PyCharm Community"; ID="JetBrains.PyCharm.Community"; Category="Development"; Description="Python IDE with intelligent code assistance and debugging" }
    @{ Rank=28; Name="Wireshark"; ID="WiresharkFoundation.Wireshark"; Category="Development"; Description="Network protocol analyzer for troubleshooting and analysis" }

    # Productivity & Utilities
    @{ Rank=29; Name="PowerToys"; ID="Microsoft.PowerToys"; Category="Utilities"; Description="Microsoft's power user toolkit with FancyZones, PowerRename, and more" }
    @{ Rank=30; Name="Everything Search"; ID="voidtools.Everything"; Category="Utilities"; Description="Blazingly fast file search that indexes your entire drive instantly" }
    @{ Rank=31; Name="7-Zip"; ID="7zip.7zip"; Category="Utilities"; Description="Free file archiver with high compression ratio and wide format support" }
    @{ Rank=32; Name="WinRAR"; ID="RARLab.WinRAR"; Category="Utilities"; Description="Popular archive manager with RAR and ZIP support" }
    @{ Rank=33; Name="ShareX"; ID="ShareX.ShareX"; Category="Utilities"; Description="Powerful screenshot and screen recording tool with annotation features" }
    @{ Rank=34; Name="Greenshot"; ID="Greenshot.Greenshot"; Category="Utilities"; Description="Lightweight screenshot tool with built-in editor" }
    @{ Rank=35; Name="WizTree"; ID="AntibodySoftware.WizTree"; Category="Utilities"; Description="Fastest disk space analyzer that shows what files use your space" }
    @{ Rank=36; Name="TreeSize Free"; ID="JAMSoftware.TreeSize.Free"; Category="Utilities"; Description="Disk space manager showing folder sizes in tree view" }

    # Security
    @{ Rank=37; Name="Bitwarden"; ID="Bitwarden.Bitwarden"; Category="Security"; Description="Open-source password manager with cross-platform sync" }
    @{ Rank=38; Name="KeePassXC"; ID="KeePassXCTeam.KeePassXC"; Category="Security"; Description="Cross-platform community fork of the popular KeePass password manager" }
    @{ Rank=39; Name="ProtonVPN"; ID="Proton.ProtonVPN"; Category="Security"; Description="Secure VPN from the makers of ProtonMail with no-logs policy" }
    @{ Rank=40; Name="Mullvad VPN"; ID="MullvadVPN.MullvadVPN"; Category="Security"; Description="Privacy-focused VPN with anonymous accounts and no logging" }

    # Media Players & Editors
    @{ Rank=41; Name="VLC Media Player"; ID="VideoLAN.VLC"; Category="Media"; Description="Universal media player that plays virtually any audio/video format" }
    @{ Rank=42; Name="Spotify"; ID="Spotify.Spotify"; Category="Media"; Description="Popular music streaming service with massive song library" }
    @{ Rank=43; Name="foobar2000"; ID="PeterPawlowski.foobar2000"; Category="Media"; Description="Lightweight and highly customizable audio player" }
    @{ Rank=44; Name="Audacity"; ID="Audacity.Audacity"; Category="Media"; Description="Free open-source audio editor for recording and editing sounds" }
    @{ Rank=45; Name="HandBrake"; ID="HandBrake.HandBrake"; Category="Media"; Description="Open-source video transcoder for converting video formats" }
    @{ Rank=46; Name="Kdenlive"; ID="KDE.Kdenlive"; Category="Media"; Description="Powerful open-source video editor for professional editing" }
    @{ Rank=47; Name="Shotcut"; ID="Meltytech.Shotcut"; Category="Media"; Description="Free cross-platform video editor with wide format support" }

    # Communication
    @{ Rank=48; Name="Discord"; ID="Discord.Discord"; Category="Communication"; Description="Voice, video, and text chat platform popular with gamers and communities" }
    @{ Rank=49; Name="Slack"; ID="SlackTechnologies.Slack"; Category="Communication"; Description="Team collaboration and messaging platform for businesses" }
    @{ Rank=50; Name="Zoom"; ID="Zoom.Zoom"; Category="Communication"; Description="Video conferencing platform for meetings and webinars" }
    @{ Rank=51; Name="Microsoft Teams"; ID="Microsoft.Teams"; Category="Communication"; Description="Microsoft's collaboration platform with chat, video, and Office integration" }
    @{ Rank=52; Name="Signal"; ID="OpenWhisperSystems.Signal"; Category="Communication"; Description="Privacy-focused encrypted messaging app" }
    @{ Rank=53; Name="Telegram Desktop"; ID="Telegram.TelegramDesktop"; Category="Communication"; Description="Fast and secure cloud-based messaging app" }

    # Office & Documents
    @{ Rank=54; Name="LibreOffice"; ID="TheDocumentFoundation.LibreOffice"; Category="Office"; Description="Free and powerful office suite compatible with Microsoft Office formats" }
    @{ Rank=55; Name="Obsidian"; ID="Obsidian.Obsidian"; Category="Office"; Description="Knowledge base and note-taking app using local Markdown files" }
    @{ Rank=56; Name="Notion"; ID="Notion.Notion"; Category="Office"; Description="All-in-one workspace for notes, docs, wikis, and project management" }
    @{ Rank=57; Name="SumatraPDF"; ID="SumatraPDF.SumatraPDF"; Category="Office"; Description="Fast and lightweight PDF, eBook, and comic reader" }
    @{ Rank=58; Name="Adobe Acrobat Reader"; ID="Adobe.Acrobat.Reader.64-bit"; Category="Office"; Description="Industry-standard PDF viewer with annotation features" }
    @{ Rank=59; Name="Canva"; ID="Canva.Canva"; Category="Office"; Description="Design platform for creating graphics, presentations, and social media content" }

    # Graphics & Design
    @{ Rank=60; Name="GIMP"; ID="GIMP.GIMP.3"; Category="Graphics"; Description="Free open-source image editor, alternative to Photoshop" }
    @{ Rank=61; Name="Paint.NET"; ID="dotPDN.PaintDotNet"; Category="Graphics"; Description="Intuitive image editor balancing simplicity with powerful features" }
    @{ Rank=62; Name="Inkscape"; ID="Inkscape.Inkscape"; Category="Graphics"; Description="Professional vector graphics editor, alternative to Illustrator" }
    @{ Rank=63; Name="Blender"; ID="BlenderFoundation.Blender"; Category="Graphics"; Description="Professional 3D creation suite for modeling, animation, and rendering" }
    @{ Rank=64; Name="OBS Studio"; ID="OBSProject.OBSStudio"; Category="Graphics"; Description="Free streaming and recording software used by content creators" }
    @{ Rank=65; Name="Krita"; ID="KDE.Krita"; Category="Graphics"; Description="Free digital painting program for concept art and illustrations" }
    @{ Rank=66; Name="IrfanView"; ID="IrfanSkiljan.IrfanView"; Category="Graphics"; Description="Fast and compact image viewer with editing capabilities" }

    # System & Maintenance
    @{ Rank=67; Name="CCleaner"; ID="Piriform.CCleaner"; Category="System"; Description="System optimization tool for cleaning junk files and registry" }
    @{ Rank=68; Name="Revo Uninstaller"; ID="VS.Revo.Uninstaller"; Category="System"; Description="Advanced uninstaller that removes leftover files and registry entries" }
    @{ Rank=69; Name="CrystalDiskInfo"; ID="CrystalDewWorld.CrystalDiskInfo"; Category="System"; Description="Disk health monitoring utility showing S.M.A.R.T. data" }
    @{ Rank=70; Name="HWiNFO"; ID="REALiX.HWiNFO"; Category="System"; Description="Comprehensive hardware analysis and monitoring tool" }
    @{ Rank=71; Name="CPU-Z"; ID="CPUID.CPU-Z"; Category="System"; Description="System information utility focused on CPU and memory details" }

    # File Management & Transfer
    @{ Rank=72; Name="WinSCP"; ID="WinSCP.WinSCP"; Category="File Transfer"; Description="Free SFTP, FTP, and SCP client for secure file transfers" }
    @{ Rank=73; Name="Cyberduck"; ID="Iterate.Cyberduck"; Category="File Transfer"; Description="Libre FTP, SFTP, WebDAV, and cloud storage browser" }
    @{ Rank=74; Name="qBittorrent"; ID="qBittorrent.qBittorrent"; Category="File Transfer"; Description="Free open-source BitTorrent client, alternative to uTorrent" }
    @{ Rank=75; Name="LocalSend"; ID="LocalSend.LocalSend"; Category="File Transfer"; Description="Share files to nearby devices like AirDrop, works cross-platform" }
    @{ Rank=76; Name="Syncthing"; ID="Syncthing.Syncthing"; Category="File Transfer"; Description="Continuous file synchronization between devices without cloud" }

    # Gaming
    @{ Rank=77; Name="Steam"; ID="Valve.Steam"; Category="Gaming"; Description="World's largest PC gaming platform and store" }
    @{ Rank=78; Name="Epic Games Launcher"; ID="EpicGames.EpicGamesLauncher"; Category="Gaming"; Description="Game store with weekly free games and Unreal Engine access" }
    @{ Rank=79; Name="GOG Galaxy"; ID="GOG.Galaxy"; Category="Gaming"; Description="DRM-free game platform with library management across stores" }

    # Runtime & Frameworks
    @{ Rank=80; Name=".NET Desktop Runtime 8"; ID="Microsoft.DotNet.DesktopRuntime.8"; Category="Runtime"; Description="Required runtime for many modern Windows desktop applications" }
    @{ Rank=81; Name="Visual C++ Redistributable"; ID="Microsoft.VCRedist.2015+.x64"; Category="Runtime"; Description="Required runtime for many Windows applications and games" }
    @{ Rank=82; Name="Java Runtime (Adoptium)"; ID="EclipseAdoptium.Temurin.21.JRE"; Category="Runtime"; Description="Open-source Java runtime for running Java applications" }

    # More AI Tools
    @{ Rank=83; Name="Claude Code"; ID="Anthropic.ClaudeCode"; Category="AI"; Description="Anthropic's official CLI tool for Claude AI coding assistance" }
    @{ Rank=84; Name="Witsy"; ID="NicolasBonamy.Witsy"; Category="AI"; Description="Multi-model AI assistant supporting GPT, Claude, Ollama, and more" }
    @{ Rank=85; Name="LobeHub"; ID="LobeHub.LobeHub"; Category="AI"; Description="Open-source ChatGPT UI with plugin system and local model support" }
    @{ Rank=86; Name="Msty"; ID="CloudStack.Msty"; Category="AI"; Description="Run local AI models with easy-to-use interface" }
    @{ Rank=87; Name="AI Shell"; ID="Microsoft.AIShell"; Category="AI"; Description="Microsoft's AI-powered shell assistant for command line" }
    @{ Rank=88; Name="Khoj"; ID="Khoj.Khoj"; Category="AI"; Description="Self-hosted AI assistant that learns from your notes and documents" }

    # Additional Popular Apps
    @{ Rank=89; Name="Oh My Posh"; ID="JanDeDobbeleer.OhMyPosh"; Category="Development"; Description="Prompt theme engine for any shell with customizable themes" }
    @{ Rank=90; Name="GitHub Desktop"; ID="GitHub.GitHubDesktop"; Category="Development"; Description="Official GitHub client for simplified Git workflow" }
    @{ Rank=91; Name="JetBrains Toolbox"; ID="JetBrains.Toolbox"; Category="Development"; Description="Manage all JetBrains tools and projects from one place" }
    @{ Rank=92; Name="PuTTY"; ID="PuTTY.PuTTY"; Category="Development"; Description="Free SSH and telnet client for remote server access" }
    @{ Rank=93; Name="HeidiSQL"; ID="HeidiSQL.HeidiSQL"; Category="Development"; Description="Lightweight SQL client for MySQL, MariaDB, PostgreSQL, and SQLite" }
    @{ Rank=94; Name="DBeaver Community"; ID="dbeaver.dbeaver"; Category="Development"; Description="Universal database tool for developers and database administrators" }
    @{ Rank=95; Name="Balena Etcher"; ID="Balena.Etcher"; Category="Utilities"; Description="Flash OS images to SD cards and USB drives safely" }
    @{ Rank=96; Name="Rufus"; ID="Rufus.Rufus"; Category="Utilities"; Description="Create bootable USB drives from ISOs quickly and reliably" }
    @{ Rank=97; Name="AutoHotkey"; ID="AutoHotkey.AutoHotkey"; Category="Utilities"; Description="Automation scripting language for Windows hotkeys and macros" }
    @{ Rank=98; Name="f.lux"; ID="flux.flux"; Category="Utilities"; Description="Adjusts screen color temperature to reduce eye strain at night" }
    @{ Rank=99; Name="Stardock Fences"; ID="Stardock.Fences"; Category="Utilities"; Description="Organize desktop icons into resizable shaded areas" }
    @{ Rank=100; Name="Microsoft PC Manager"; ID="9PM860492SZD"; Category="System"; Description="Official Microsoft tool for PC cleanup and optimization" }
)

# Sorting state for Top 100 ListView
$script:top50SortColumn = -1
$script:top50SortAscending = $true

# Global variables
$script:allPackages = New-Object System.Collections.ArrayList
$script:currentFilter = "all"
$script:searchResults = @()
$script:isBackgroundRefreshing = $false
$script:lastUpdateCheck = $null  # Timestamp of last update check
$script:updateCheckInterval = 10  # Minutes between automatic update checks

# Performance: Debounce timer for filtering to prevent excessive UI updates
$script:filterDebounceTimer = $null

# ===== INSTALLATION QUEUE SYSTEM =====
# Queue can hold up to 5 items
$script:installQueue = [System.Collections.ArrayList]::new()
$script:maxQueueSize = 5
$script:currentInstallJob = $null
$script:currentInstallItem = $null
$script:isInstalling = $false

# Queue timer - processes queue items
$script:queueTimer = New-Object System.Windows.Forms.Timer
$script:queueTimer.Interval = 1000  # Check every 1000ms (Performance optimized: reduced from 500ms)

# Function to add item to install queue
function Add-ToInstallQueue {
    param(
        [string]$Name,
        [string]$ID,
        [bool]$Silent = $true,
        [string]$Source = "Search"  # "Search" or "Top100"
    )

    if ($script:installQueue.Count -ge $script:maxQueueSize) {
        [System.Windows.Forms.MessageBox]::Show(
            "Installation queue is full (max $($script:maxQueueSize) items).`nPlease wait for some installations to complete.",
            "Queue Full",
            "OK",
            "Warning"
        )
        return $false
    }

    # Check if already in queue
    $existing = $script:installQueue | Where-Object { $_.ID -eq $ID }
    if ($existing) {
        [System.Windows.Forms.MessageBox]::Show(
            "'$Name' is already in the installation queue.",
            "Already Queued",
            "OK",
            "Information"
        )
        return $false
    }

    $queueItem = @{
        Name = $Name
        ID = $ID
        Silent = $Silent
        Source = $Source
        Status = "Pending"
        AddedTime = Get-Date
    }

    [void]$script:installQueue.Add($queueItem)
    Update-QueueDisplay
    Write-Info "Added '$Name' to installation queue (Position: $($script:installQueue.Count))"

    # Start queue processing if not already running
    if (-not $script:queueTimer.Enabled) {
        $script:queueTimer.Start()
    }

    return $true
}

# Function to update queue display in status
function Update-QueueDisplay {
    $queueCount = $script:installQueue.Count
    $currentItem = $script:currentInstallItem

    if ($currentItem) {
        $queueText = "Installing: $($currentItem.Name)"
        if ($queueCount -gt 0) {
            $queueText += " | Queue: $queueCount waiting"
        }
    } elseif ($queueCount -gt 0) {
        $queueText = "Queue: $queueCount item(s) waiting"
    } else {
        $queueText = ""
    }

    if ($queueText -ne "") {
        $statusLabel.Text = $queueText
    }
}

# Function to process next item in queue
function Process-NextQueueItem {
    if ($script:isInstalling) {
        return  # Already installing something
    }

    if ($script:installQueue.Count -eq 0) {
        $script:queueTimer.Stop()
        $statusLabel.Text = "All installations complete."
        Populate-Top100Apps  # Refresh to show installed status
        return
    }

    # Get next item from queue
    $script:currentInstallItem = $script:installQueue[0]
    $script:installQueue.RemoveAt(0)
    $script:isInstalling = $true

    $item = $script:currentInstallItem
    Update-QueueDisplay

    Write-Info "Starting queued installation: $($item.Name) (ID: $($item.ID))"

    # Build arguments - no longer needed as string since we're using proper argument arrays
    $silentMode = $item.Silent

    # Start the installation job
    $script:currentInstallJob = Start-Job -ScriptBlock {
        param($packageId, $silentMode)
        # Security fix: Use proper argument array instead of string splitting to prevent command injection
        $args = @('install', $packageId, '--accept-source-agreements', '--accept-package-agreements')
        if ($silentMode) {
            $args += '--silent'
        }
        $output = & winget $args 2>&1 | Out-String
        return @{
            Output = $output
            ExitCode = $LASTEXITCODE
        }
    } -ArgumentList $item.ID, $silentMode
}

# Queue timer tick handler
$script:queueTimer.Add_Tick({
    # Check if current job is complete
    if ($script:currentInstallJob -ne $null) {
        if ($script:currentInstallJob.State -eq 'Completed') {
            $result = Receive-Job -Job $script:currentInstallJob
            Remove-Job -Job $script:currentInstallJob
            $script:currentInstallJob = $null

            $item = $script:currentInstallItem
            $output = $result.Output
            $exitCode = $result.ExitCode

            # Log the output
            $cleanOutput = Clean-WingetOutput $output
            if ($cleanOutput.Trim().Length -gt 0) {
                Write-Log $cleanOutput
            }

            if ($exitCode -eq 0) {
                Write-Info "SUCCESS: '$($item.Name)' installed successfully"
                $progressBar.Value = 100

                # Add to installed packages list so Top 100 shows it as installed
                $newPackage = [PSCustomObject]@{
                    Name = $item.Name
                    ID = $item.ID
                    CurrentVersion = "Installed"
                    AvailableVersion = ""
                    UpdateStatus = "Up to date"
                    Source = "winget"
                    HasUpdate = $false
                }
                # Performance fix: Use ArrayList.Add() instead of array concatenation
                if ($null -eq $script:allPackages) {
                    $script:allPackages = New-Object System.Collections.ArrayList
                }
                $script:allPackages.Add($newPackage) | Out-Null

                # Refresh Top 100 to show installed status and update Installed Packages list
                Populate-Top100Apps
                Update-ListView
            } else {
                Write-Info "FAILED: Installation of '$($item.Name)' failed (exit code: $exitCode)"
                $progressBar.Value = 0
            }

            $script:currentInstallItem = $null
            $script:isInstalling = $false

            # Process next item
            Process-NextQueueItem
        }
        elseif ($script:currentInstallJob.State -eq 'Failed') {
            Write-Info "ERROR: Installation job failed for '$($script:currentInstallItem.Name)'"
            Remove-Job -Job $script:currentInstallJob -Force
            $script:currentInstallJob = $null
            $script:currentInstallItem = $null
            $script:isInstalling = $false
            Process-NextQueueItem
        }
    } else {
        # No current job, try to start next item
        Process-NextQueueItem
    }

    Update-QueueDisplay
})

# Background refresh timer
$script:backgroundTimer = New-Object System.Windows.Forms.Timer
$script:backgroundTimer.Interval = 200  # Check every 200ms (Performance optimized: reduced from 100ms)

# Function to save package cache to file
function Save-PackageCache {
    try {
        $cacheData = @{
            Timestamp = (Get-Date).ToString("o")
            Packages = $script:allPackages | ForEach-Object {
                @{
                    Name = $_.Name
                    ID = $_.ID
                    CurrentVersion = $_.CurrentVersion
                    AvailableVersion = $_.AvailableVersion
                    UpdateStatus = $_.UpdateStatus
                    Source = $_.Source
                    HasUpdate = $_.HasUpdate
                }
            }
        }
        $cacheData | ConvertTo-Json -Depth 3 | Set-Content -Path $script:CacheFile -Encoding UTF8
    }
    catch {
        # Silently fail - cache is optional
    }
}

# Function to load package cache from file
function Load-PackageCache {
    try {
        if (Test-Path $script:CacheFile) {
            $cacheData = Get-Content -Path $script:CacheFile -Raw | ConvertFrom-Json

            # Convert back to PSCustomObjects
            $script:allPackages = New-Object System.Collections.ArrayList
            foreach ($pkg in $cacheData.Packages) {
                $package = [PSCustomObject]@{
                    Name = $pkg.Name
                    ID = $pkg.ID
                    CurrentVersion = $pkg.CurrentVersion
                    AvailableVersion = $pkg.AvailableVersion
                    UpdateStatus = $pkg.UpdateStatus
                    Source = $pkg.Source
                    HasUpdate = $pkg.HasUpdate
                }
                $script:allPackages.Add($package) | Out-Null
            }

            # Calculate cache age
            $cacheTime = [DateTime]::Parse($cacheData.Timestamp)
            $cacheAge = (Get-Date) - $cacheTime
            return $cacheAge
        }
    }
    catch {
        # Silently fail - will do fresh load
    }
    return $null
}

# Function to export package list
function Export-PackageList {
    $saveFileDialog = New-Object System.Windows.Forms.SaveFileDialog
    $saveFileDialog.Filter = "JSON Files (*.json)|*.json|All Files (*.*)|*.*"
    $saveFileDialog.Title = Get-LocalizedString 'MenuExport'
    $saveFileDialog.FileName = "winget-packages.json"

    if ($saveFileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $exportData = @{
                Created = (Get-Date).ToString("o")
                Packages = $script:allPackages | Select-Object Name, ID, Source
            }
            $exportData | ConvertTo-Json -Depth 2 | Set-Content -Path $saveFileDialog.FileName -Encoding UTF8
            [System.Windows.Forms.MessageBox]::Show("Export successful!", "Export", "OK", "Information")
        } catch {
            [System.Windows.Forms.MessageBox]::Show("Export failed: $($_.Exception.Message)", "Error", "OK", "Error")
        }
    }
}

# Function to import package list
function Import-PackageList {
    $openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
    $openFileDialog.Filter = "JSON Files (*.json)|*.json|All Files (*.*)|*.*"
    $openFileDialog.Title = Get-LocalizedString 'MenuImport'

    if ($openFileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $json = Get-Content -Path $openFileDialog.FileName -Raw | ConvertFrom-Json
            $count = 0
            foreach ($pkg in $json.Packages) {
                # Check if already installed
                $existing = $script:allPackages | Where-Object { $_.ID -eq $pkg.ID }
                if (-not $existing) {
                    Add-ToInstallQueue -Name $pkg.Name -ID $pkg.ID -Silent $true -Source "Import"
                    $count++
                }
            }
            if ($count -gt 0) {
                 [System.Windows.Forms.MessageBox]::Show("Added $count packages to installation queue.", "Import", "OK", "Information")
            } else {
                 [System.Windows.Forms.MessageBox]::Show("No new packages to install. All packages in the list are already installed.", "Import", "OK", "Information")
            }
        } catch {
            [System.Windows.Forms.MessageBox]::Show("Import failed: $($_.Exception.Message)", "Error", "OK", "Error")
        }
    }
}

# Sorting state for ListViews
# Default: Name column (0) sorted ascending (A-Z) for both Installed and Search
$script:installedSortColumn = 0
$script:installedSortAscending = $true
$script:searchSortColumn = 0
$script:searchSortAscending = $true

# Function to compare ListView items for sorting
function Compare-ListViewItems {
    param(
        [System.Windows.Forms.ListViewItem]$item1,
        [System.Windows.Forms.ListViewItem]$item2,
        [int]$column,
        [bool]$ascending
    )

    $text1 = if ($column -eq 0) { $item1.Text } else { $item1.SubItems[$column].Text }
    $text2 = if ($column -eq 0) { $item2.Text } else { $item2.SubItems[$column].Text }

    # Try numeric comparison for version columns
    $num1 = $null
    $num2 = $null
    $isNumeric = [double]::TryParse($text1 -replace '[^\d.]', '', [ref]$num1) -and [double]::TryParse($text2 -replace '[^\d.]', '', [ref]$num2)

    if ($isNumeric) {
        $result = $num1.CompareTo($num2)
    } else {
        $result = [string]::Compare($text1, $text2, $true)
    }

    if (-not $ascending) { $result = -$result }
    return $result
}

# Function to sort a ListView by column
function Sort-ListView {
    param(
        [System.Windows.Forms.ListView]$lv,
        [int]$column,
        [ref]$sortColumn,
        [ref]$sortAscending
    )

    # Toggle sort direction if same column, otherwise default to ascending
    if ($sortColumn.Value -eq $column) {
        $sortAscending.Value = -not $sortAscending.Value
    } else {
        $sortColumn.Value = $column
        $sortAscending.Value = $true
    }

    $ascending = $sortAscending.Value

    # Get all items
    $items = @($lv.Items | ForEach-Object { $_ })

    # Sort items
    $sorted = $items | Sort-Object -Property @{
        Expression = {
            $text = if ($column -eq 0) { $_.Text } else { $_.SubItems[$column].Text }
            # For version-like columns, try to extract numeric parts for better sorting
            if ($text -match '^[\d.]+') {
                # Pad version numbers for proper sorting (e.g., "1.2.3" -> "00001.00002.00003")
                $parts = $text -split '\.'
                $padded = ($parts | ForEach-Object {
                    $num = 0
                    if ([int]::TryParse($_, [ref]$num)) { $num.ToString("D5") } else { $_ }
                }) -join '.'
                $padded
            } else {
                $text
            }
        }
        Ascending = $ascending
    }

    # Rebuild ListView
    $lv.BeginUpdate()
    $lv.Items.Clear()
    foreach ($item in $sorted) {
        $lv.Items.Add($item) | Out-Null
    }
    $lv.EndUpdate()

    # Update column header to show sort direction (using ASCII arrows)
    for ($i = 0; $i -lt $lv.Columns.Count; $i++) {
        $header = $lv.Columns[$i].Text -replace ' [\^v]$', ''
        if ($i -eq $column) {
            $arrow = if ($ascending) { ' ^' } else { ' v' }
            $lv.Columns[$i].Text = $header + $arrow
        } else {
            $lv.Columns[$i].Text = $header
        }
    }
}

# Function to apply current sort state without toggling (for use after populating)
function Apply-CurrentSort {
    param(
        [System.Windows.Forms.ListView]$lv,
        [int]$column,
        [bool]$ascending
    )

    if ($column -lt 0) { return }  # No sort set

    # Get all items
    $items = @($lv.Items | ForEach-Object { $_ })
    if ($items.Count -eq 0) { return }

    # Sort items
    $sorted = $items | Sort-Object -Property @{
        Expression = {
            $text = if ($column -eq 0) { $_.Text } else { $_.SubItems[$column].Text }
            if ($text -match '^[\d.]+') {
                $parts = $text -split '\.'
                $padded = ($parts | ForEach-Object {
                    $num = 0
                    if ([int]::TryParse($_, [ref]$num)) { $num.ToString("D5") } else { $_ }
                }) -join '.'
                $padded
            } else {
                $text
            }
        }
        Ascending = $ascending
    }

    # Rebuild ListView
    $lv.BeginUpdate()
    $lv.Items.Clear()
    foreach ($item in $sorted) {
        $lv.Items.Add($item) | Out-Null
    }
    $lv.EndUpdate()

    # Update column header to show sort direction
    for ($i = 0; $i -lt $lv.Columns.Count; $i++) {
        $header = $lv.Columns[$i].Text -replace ' [\^v]$', ''
        if ($i -eq $column) {
            $arrow = if ($ascending) { ' ^' } else { ' v' }
            $lv.Columns[$i].Text = $header + $arrow
        } else {
            $lv.Columns[$i].Text = $header
        }
    }
}

# Add column click handlers for sorting
$listView.Add_ColumnClick({
    param($sender, $e)
    Sort-ListView -lv $listView -column $e.Column -sortColumn ([ref]$script:installedSortColumn) -sortAscending ([ref]$script:installedSortAscending)
})

$searchListView.Add_ColumnClick({
    param($sender, $e)
    Sort-ListView -lv $searchListView -column $e.Column -sortColumn ([ref]$script:searchSortColumn) -sortAscending ([ref]$script:searchSortAscending)
})

$top50ListView.Add_ColumnClick({
    param($sender, $e)
    Sort-ListView -lv $top50ListView -column $e.Column -sortColumn ([ref]$script:top50SortColumn) -sortAscending ([ref]$script:top50SortAscending)
})

# Function to populate Top 100 Apps ListView
function Populate-Top100Apps {
    $top50ListView.Items.Clear()

    # Build a hashtable of installed package IDs for fast lookup (case-insensitive)
    $installedIds = @{}
    if ($script:allPackages -and $script:allPackages.Count -gt 0) {
        foreach ($pkg in $script:allPackages) {
            if ($pkg.ID) {
                $installedIds[$pkg.ID.ToLower()] = $true
            }
        }
    }

    foreach ($app in $script:top100Apps) {
        $item = New-Object System.Windows.Forms.ListViewItem($app.Rank.ToString())
        $item.SubItems.Add($app.Name) | Out-Null
        $item.SubItems.Add($app.ID) | Out-Null
        $item.SubItems.Add($app.Category) | Out-Null

        # Check if already installed using hashtable lookup
        $isInstalled = $installedIds.ContainsKey($app.ID.ToLower())

        if ($isInstalled) {
            $item.SubItems.Add("[INSTALLED] $($app.Description)") | Out-Null
            $item.BackColor = [System.Drawing.Color]::FromArgb(200, 200, 200)  # Grey
            $item.ForeColor = [System.Drawing.Color]::FromArgb(128, 128, 128)  # Grey text
            $item.Tag = @{ App = $app; Installed = $true }
        } else {
            $item.SubItems.Add($app.Description) | Out-Null
            $item.Tag = @{ App = $app; Installed = $false }

            # Color code by category
            switch ($app.Category) {
                "AI"            { $item.BackColor = [System.Drawing.Color]::FromArgb(255, 230, 250) }  # Light magenta/pink
                "Browser"       { $item.BackColor = [System.Drawing.Color]::FromArgb(230, 245, 255) }  # Light blue
                "Development"   { $item.BackColor = [System.Drawing.Color]::FromArgb(230, 255, 230) }  # Light green
                "Utilities"     { $item.BackColor = [System.Drawing.Color]::FromArgb(255, 255, 230) }  # Light yellow
                "Security"      { $item.BackColor = [System.Drawing.Color]::FromArgb(255, 230, 230) }  # Light red
                "Media"         { $item.BackColor = [System.Drawing.Color]::FromArgb(245, 230, 255) }  # Light purple
                "Communication" { $item.BackColor = [System.Drawing.Color]::FromArgb(255, 240, 230) }  # Light orange
                "Office"        { $item.BackColor = [System.Drawing.Color]::FromArgb(240, 240, 240) }  # Light gray
                "Graphics"      { $item.BackColor = [System.Drawing.Color]::FromArgb(230, 255, 245) }  # Light teal
                "System"        { $item.BackColor = [System.Drawing.Color]::FromArgb(255, 245, 230) }  # Light peach
                "File Transfer" { $item.BackColor = [System.Drawing.Color]::FromArgb(245, 245, 230) }  # Light cream
                "Gaming"        { $item.BackColor = [System.Drawing.Color]::FromArgb(230, 240, 255) }  # Light sky blue
                "Runtime"       { $item.BackColor = [System.Drawing.Color]::FromArgb(240, 235, 230) }  # Light brown
            }
        }

        $top50ListView.Items.Add($item) | Out-Null
    }
}

# Function to install app from Top 100 list
function Install-Top100App {
    if ($top50ListView.SelectedItems.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select an app to install.", "No Selection", "OK", "Warning")
        return
    }

    $selectedItem = $top50ListView.SelectedItems[0]
    $tagData = $selectedItem.Tag

    # Check if already installed
    if ($tagData.Installed) {
        [System.Windows.Forms.MessageBox]::Show("'$($tagData.App.Name)' is already installed.", "Already Installed", "OK", "Information")
        return
    }

    $app = $tagData.App
    $silentMode = $top50SilentCheckbox.Checked

    # Add to queue (non-blocking)
    $added = Add-ToInstallQueue -Name $app.Name -ID $app.ID -Silent $silentMode -Source "Top100"

    if ($added) {
        # Mark as pending in UI
        $selectedItem.SubItems[4].Text = "[QUEUED] $($app.Description)"
        $selectedItem.BackColor = [System.Drawing.Color]::FromArgb(255, 255, 200)  # Light yellow for queued
    }
}

# Function to parse winget list output using column positions
function Parse-WingetOutput {
    param([string]$output)

    $lines = $output -split "`n" | Where-Object { $_.Trim() -ne "" }
    $packages = @()

    $dataStarted = $false
    $columnPositions = @{}
    $lastPackage = $null

    foreach ($line in $lines) {
        # Find the header line to determine column positions
        if ($line -match "^Name\s+Id\s+Version") {
            $dataStarted = $true

            # Parse column positions from header
            $columnPositions['Name'] = 0
            $columnPositions['Id'] = $line.IndexOf('Id')
            $columnPositions['Version'] = $line.IndexOf('Version')

            # Check if 'Available' column exists (present when updates are available)
            $availablePos = $line.IndexOf('Available')
            if ($availablePos -gt 0) {
                $columnPositions['Available'] = $availablePos
            }

            # Find Source column position
            $sourcePos = $line.IndexOf('Source')
            if ($sourcePos -gt 0) {
                $columnPositions['Source'] = $sourcePos
            }

            continue
        }

        # Skip separator line
        if ($line -match "^-+") {
            continue
        }

        if ($dataStarted -and $line.Trim() -ne "") {
            $trimmedLine = $line.Trim()

            # Check if this is a continuation line (just contains source like "winget" or "msstore")
            if ($trimmedLine -match "^(winget|msstore)$" -and $lastPackage -ne $null) {
                # This is a wrapped line, update the last package's source
                $lastPackage.Source = $trimmedLine
                continue
            }

            # Use column positions for accurate parsing
            $name = ""
            $id = ""
            $version = ""
            $available = ""
            $source = "winget"

            # Extract each field based on column positions
            if ($columnPositions['Id'] -gt 0 -and $line.Length -gt $columnPositions['Id']) {
                $name = $line.Substring(0, [Math]::Min($columnPositions['Id'], $line.Length)).Trim()
            }

            if ($columnPositions['Version'] -gt 0 -and $line.Length -gt $columnPositions['Id']) {
                $idLength = $columnPositions['Version'] - $columnPositions['Id']
                $id = $line.Substring($columnPositions['Id'], [Math]::Min($idLength, $line.Length - $columnPositions['Id'])).Trim()
            }

            # Determine version column end position
            $versionEndPos = if ($columnPositions.ContainsKey('Available')) {
                $columnPositions['Available']
            } elseif ($columnPositions.ContainsKey('Source')) {
                $columnPositions['Source']
            } else {
                $line.Length
            }

            if ($line.Length -gt $columnPositions['Version']) {
                $versionLength = $versionEndPos - $columnPositions['Version']
                $version = $line.Substring($columnPositions['Version'], [Math]::Min($versionLength, $line.Length - $columnPositions['Version'])).Trim()
            }

            # Extract Available version if column exists
            if ($columnPositions.ContainsKey('Available') -and $line.Length -gt $columnPositions['Available']) {
                $availableEndPos = if ($columnPositions.ContainsKey('Source')) { $columnPositions['Source'] } else { $line.Length }
                $availableLength = $availableEndPos - $columnPositions['Available']
                $available = $line.Substring($columnPositions['Available'], [Math]::Min($availableLength, $line.Length - $columnPositions['Available'])).Trim()
            }

            # Extract Source if column exists
            if ($columnPositions.ContainsKey('Source') -and $line.Length -gt $columnPositions['Source']) {
                $source = $line.Substring($columnPositions['Source']).Trim()
            }

            # Clean up fields
            $name = Clean-TextField $name
            $id = Clean-TextField $id
            $version = Clean-TextField $version
            $available = Clean-TextField $available
            $source = Clean-TextField $source

            # Only add if we have at least name and id
            if ($name -ne "" -and $id -ne "") {
                $hasUpdate = $available -ne "" -and $available -ne "Unknown" -and $available -ne $version
                $package = [PSCustomObject]@{
                    Name = $name
                    ID = $id
                    CurrentVersion = $version
                    AvailableVersion = $available
                    UpdateStatus = if ($hasUpdate) { "Available" } else { "Unknown" }
                    Source = if ($source -ne "") { $source } else { "winget" }
                    HasUpdate = $hasUpdate
                }
                $packages += $package
                $lastPackage = $package
            }
        }
    }

    return $packages
}

# Function to parse winget upgrade output
function Parse-WingetUpgradeOutput {
    param([string]$output)
    
    $lines = $output -split "`n" | Where-Object { $_.Trim() -ne "" }
    $upgrades = @{}
    
    $dataStarted = $false
    
    foreach ($line in $lines) {
        if ($line -match "^Name\s+Id\s+Version\s+Available") {
            $dataStarted = $true
            continue
        }
        
        if ($dataStarted -and $line.Trim() -ne "" -and $line -notmatch "^-+") {
            $parts = $line -split '\s{2,}' | Where-Object { $_.Trim() -ne "" }
            
            if ($parts.Count -ge 4) {
                $id = Clean-TextField $parts[1].Trim()
                $availableVersion = Clean-TextField $parts[3].Trim()
                $upgrades[$id] = $availableVersion
            }
        }
    }
    
    return $upgrades
}

# Function to parse winget search output
function Parse-WingetSearchOutput {
    param([string]$output)

    # Clean the output first to remove progress characters
    $output = Clean-WingetOutput $output

    $lines = $output -split "`n" | Where-Object { $_.Trim() -ne "" }
    $packages = @()

    $dataStarted = $false
    $headerPositions = @{}

    foreach ($line in $lines) {
        # Match header line - winget may include optional "Match" column
        # Format: Name  Id  Version  [Match]  Source
        if ($line -match "^Name\s+Id\s+Version") {
            $dataStarted = $true

            # Find column positions from header for more accurate parsing
            $headerPositions['Name'] = 0
            $headerPositions['Id'] = $line.IndexOf('Id')
            $headerPositions['Version'] = $line.IndexOf('Version')
            if ($line -match "Match") {
                $headerPositions['Match'] = $line.IndexOf('Match')
            }
            $headerPositions['Source'] = $line.IndexOf('Source')
            continue
        }

        # Skip separator line
        if ($line -match "^-+") {
            continue
        }

        if ($dataStarted -and $line.Trim() -ne "") {
            # Use column positions if available, otherwise fall back to split
            if ($headerPositions['Source'] -gt 0 -and $line.Length -ge $headerPositions['Source']) {
                $name = $line.Substring(0, [Math]::Min($headerPositions['Id'], $line.Length)).Trim()
                $id = ""
                $version = ""
                $source = ""

                if ($line.Length -gt $headerPositions['Id']) {
                    $idEnd = if ($headerPositions['Version'] -gt 0) { $headerPositions['Version'] } else { $line.Length }
                    $id = $line.Substring($headerPositions['Id'], [Math]::Min($idEnd - $headerPositions['Id'], $line.Length - $headerPositions['Id'])).Trim()
                }

                if ($line.Length -gt $headerPositions['Version']) {
                    $versionEnd = if ($headerPositions.ContainsKey('Match')) { $headerPositions['Match'] } elseif ($headerPositions['Source'] -gt 0) { $headerPositions['Source'] } else { $line.Length }
                    $version = $line.Substring($headerPositions['Version'], [Math]::Min($versionEnd - $headerPositions['Version'], $line.Length - $headerPositions['Version'])).Trim()
                }

                if ($line.Length -gt $headerPositions['Source']) {
                    $source = $line.Substring($headerPositions['Source']).Trim()
                }

                if ($name -ne "" -and $id -ne "") {
                    $package = [PSCustomObject]@{
                        Name = Clean-TextField $name
                        ID = Clean-TextField $id
                        Version = Clean-TextField $version
                        Publisher = ""
                        Source = if ($source -ne "") { Clean-TextField $source } else { "winget" }
                    }
                    $packages += $package
                }
            } else {
                # Fallback: split on 2+ whitespace
                $parts = $line -split '\s{2,}' | Where-Object { $_.Trim() -ne "" }

                if ($parts.Count -ge 3) {
                    $package = [PSCustomObject]@{
                        Name = Clean-TextField $parts[0].Trim()
                        ID = Clean-TextField $parts[1].Trim()
                        Version = Clean-TextField $parts[2].Trim()
                        Publisher = ""
                        Source = if ($parts.Count -gt 3) { Clean-TextField $parts[-1].Trim() } else { "winget" }
                    }
                    $packages += $package
                }
            }
        }
    }

    return $packages
}

# Function to search for packages
function Search-Packages {
    $searchTerm = $searchInstallBox.Text.Trim()
    
    if ([string]::IsNullOrWhiteSpace($searchTerm)) {
        [System.Windows.Forms.MessageBox]::Show("Please enter a search term.", "No Search Term", "OK", "Warning")
        return
    }

    # Security: Input validation to prevent malicious input
    if ($searchTerm.Length -gt 200) {
        [System.Windows.Forms.MessageBox]::Show("Search term is too long (max 200 characters).", "Invalid Search Term", "OK", "Warning")
        return
    }

    # Check for potentially dangerous characters that could be used for injection
    if ($searchTerm -match '[;&|`<>]') {
        [System.Windows.Forms.MessageBox]::Show("Search term contains invalid characters. Please use alphanumeric characters, spaces, periods, and hyphens only.", "Invalid Search Term", "OK", "Warning")
        return
    }
    
    $statusLabel.Text = "Searching for '$searchTerm'... Please wait."
    $progressBar.Value = 10
    $form.Refresh()

    try {
        Write-Info "Starting search for '$searchTerm'..."
        Write-Log "Executing: winget search `"$searchTerm`" --accept-source-agreements" -NoClean
        Start-Spinner "Searching winget repository..."
        # Security fix: Use proper argument array to prevent command injection
        $args = @('search', $searchTerm, '--accept-source-agreements')
        $output = & winget $args 2>&1 | Out-String
        Stop-Spinner "Search completed"
        Write-Log $output
        $progressBar.Value = 70

        if ($LASTEXITCODE -eq 0) {
            $script:searchResults = Parse-WingetSearchOutput $output
            $progressBar.Value = 90
            
            # Update search results list view
            $searchListView.Items.Clear()
            
            foreach ($package in $script:searchResults) {
                $item = New-Object System.Windows.Forms.ListViewItem($package.Name)
                $item.SubItems.Add($package.ID) | Out-Null
                $item.SubItems.Add($package.Version) | Out-Null
                $item.SubItems.Add($package.Publisher) | Out-Null
                $item.SubItems.Add($package.Source) | Out-Null
                $item.Tag = $package
                
                $searchListView.Items.Add($item) | Out-Null
            }

            # Apply current sort order
            Apply-CurrentSort -lv $searchListView -column $script:searchSortColumn -ascending $script:searchSortAscending

            $progressBar.Value = 100
            $statusLabel.Text = "Found $($script:searchResults.Count) package(s) matching '$searchTerm'."
        } else {
            $progressBar.Value = 0
            $statusLabel.Text = "Search failed or no results found."
            $searchListView.Items.Clear()
            $script:searchResults = @()
        }
    }
    catch {
        $progressBar.Value = 0
        $statusLabel.Text = "Error during search: $($_.Exception.Message)"
        $searchListView.Items.Clear()
        $script:searchResults = @()
    }
}

# Function to install selected package
function Install-SelectedPackage {
    if ($searchListView.SelectedItems.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select a package to install.", "No Selection", "OK", "Warning")
        return
    }

    $selectedItem = $searchListView.SelectedItems[0]
    $package = $selectedItem.Tag
    $silentMode = $searchSilentCheckbox.Checked

    # Add to queue (non-blocking)
    $added = Add-ToInstallQueue -Name $package.Name -ID $package.ID -Silent $silentMode -Source "Search"

    if ($added) {
        # Update UI to show queued status
        $selectedItem.BackColor = [System.Drawing.Color]::FromArgb(255, 255, 200)  # Light yellow for queued
    }
}

# Function to refresh package list
function Refresh-PackageList {
    param([switch]$Silent)

    if (-not $Silent) {
        $statusLabel.Text = "Loading packages... Please wait."
        $progressBar.Value = 20
        $form.Refresh()
    }

    try {
        if (-not $Silent) {
            Write-Info "Retrieving list of installed packages..."
            Write-Log "Executing: winget list --accept-source-agreements" -NoClean
            Start-Spinner "Loading installed packages..."
        }

        $output = & winget list --accept-source-agreements 2>&1 | Out-String

        if (-not $Silent) {
            Stop-Spinner "Package list loaded"
            Write-Log $output
        }

        if ($LASTEXITCODE -eq 0) {
            $newPackages = Parse-WingetOutput $output

            # Preserve update status from existing packages when doing silent refresh
            if ($Silent -and $script:allPackages -and $script:allPackages.Count -gt 0) {
                # Build lookup of existing update info (case-insensitive)
                $existingStatus = @{}
                foreach ($pkg in $script:allPackages) {
                    if ($pkg.ID -and $pkg.UpdateStatus -ne "Unknown") {
                        $existingStatus[$pkg.ID.ToLower()] = @{
                            AvailableVersion = $pkg.AvailableVersion
                            UpdateStatus = $pkg.UpdateStatus
                            HasUpdate = $pkg.HasUpdate
                        }
                    }
                }

                # Apply existing update info to new packages
                foreach ($pkg in $newPackages) {
                    if ($pkg.ID) {
                        $key = $pkg.ID.ToLower()
                        if ($existingStatus.ContainsKey($key)) {
                            $pkg.AvailableVersion = $existingStatus[$key].AvailableVersion
                            $pkg.UpdateStatus = $existingStatus[$key].UpdateStatus
                            $pkg.HasUpdate = $existingStatus[$key].HasUpdate
                        }
                    }
                }
            }

            $script:allPackages = $newPackages
            Save-PackageCache  # Save to cache for next startup

            if (-not $Silent) {
                $progressBar.Value = 100
            }
            Update-ListView

            if (-not $Silent) {
                Write-Info "Found $($script:allPackages.Count) installed packages."
                $statusLabel.Text = "Loaded $($script:allPackages.Count) packages. Click 'Check Updates' to see available updates."
            }
        } else {
            if (-not $Silent) {
                $progressBar.Value = 0
                Write-Info "ERROR: Failed to retrieve package list. Exit code: $LASTEXITCODE"
                $statusLabel.Text = "Error loading packages. Make sure winget is installed and accessible."
            }
        }
    }
    catch {
        if (-not $Silent) {
            $progressBar.Value = 0
            Write-Info "ERROR: $($_.Exception.Message)"
            $statusLabel.Text = "Error: $($_.Exception.Message)"
        }
    }
}

# Function to check for updates
function Check-Updates {
    param([switch]$Silent, [switch]$Force)

    if ($script:allPackages.Count -eq 0) {
        if (-not $Silent) {
            [System.Windows.Forms.MessageBox]::Show("Please wait for the package list to load.", "No Packages", "OK", "Warning")
        }
        return
    }

    # Check if we should skip (within 10 minute interval) unless forced
    if (-not $Force -and $script:lastUpdateCheck -ne $null) {
        $timeSinceLastCheck = (Get-Date) - $script:lastUpdateCheck
        if ($timeSinceLastCheck.TotalMinutes -lt $script:updateCheckInterval) {
            $remainingMins = [math]::Ceiling($script:updateCheckInterval - $timeSinceLastCheck.TotalMinutes)
            if (-not $Silent) {
                $statusLabel.Text = "Update check cached. Next check available in $remainingMins minute(s). Click 'Check Updates' to force."
            }
            return
        }
    }

    if (-not $Silent) {
        $statusLabel.Text = "Checking for updates... This may take a moment."
        $progressBar.Value = 10
        $form.Refresh()
    }

    try {
        if (-not $Silent) {
            Write-Info "Checking for available updates..."
            Write-Log "Executing: winget upgrade --accept-source-agreements" -NoClean
            Start-Spinner "Checking for updates..."
        }

        $output = & winget upgrade --accept-source-agreements 2>&1 | Out-String

        if (-not $Silent) {
            Stop-Spinner "Update check completed"
            Write-Log $output
            $progressBar.Value = 70
        }

        if ($LASTEXITCODE -eq 0) {
            $upgrades = Parse-WingetUpgradeOutput $output

            if (-not $Silent) {
                Write-Info "Found $($upgrades.Count) package(s) with available updates."
                $progressBar.Value = 90
            }

            # Build case-insensitive lookup for upgrades
            $upgradesLower = @{}
            foreach ($key in $upgrades.Keys) {
                $upgradesLower[$key.ToLower()] = $upgrades[$key]
            }

            # Update package objects with available versions
            $updatesCount = 0
            foreach ($package in $script:allPackages) {
                $packageIdLower = $package.ID.ToLower()
                if ($upgradesLower.ContainsKey($packageIdLower)) {
                    $package.AvailableVersion = $upgradesLower[$packageIdLower]
                    $package.UpdateStatus = "Available"
                    $package.HasUpdate = $true
                    $updatesCount++
                } else {
                    $package.AvailableVersion = $package.CurrentVersion
                    $package.UpdateStatus = "Up to date"
                    $package.HasUpdate = $false
                }
            }

            # Record the time of this update check
            $script:lastUpdateCheck = Get-Date

            Save-PackageCache  # Save updated info to cache

            if (-not $Silent) {
                $progressBar.Value = 100
            }
            Update-ListView

            $updateAllButton.Enabled = $updatesCount -gt 0

            if (-not $Silent) {
                $statusLabel.Text = "Update check complete. Found $updatesCount package(s) with available updates."
            }
        } else {
            if (-not $Silent) {
                $progressBar.Value = 0
                $statusLabel.Text = "Error checking for updates."
            }
        }
    }
    catch {
        if (-not $Silent) {
            $progressBar.Value = 0
            $statusLabel.Text = "Error checking updates: $($_.Exception.Message)"
        }
    }
}

# Function to update ListView based on current filter
function Update-ListView {
    # Performance optimization: Use BeginUpdate/EndUpdate to prevent flicker and improve performance
    $listView.BeginUpdate()
    try {
        $listView.Items.Clear()

        $filteredPackages = switch ($script:currentFilter) {
            "updates" { $script:allPackages | Where-Object { $_.HasUpdate } }
            "no-updates" { $script:allPackages | Where-Object { -not $_.HasUpdate -and $_.UpdateStatus -ne "Unknown" } }
            default { $script:allPackages }
        }

        # Pre-allocate array for better performance with large datasets
        $itemsToAdd = @()

        foreach ($package in $filteredPackages) {
            $item = New-Object System.Windows.Forms.ListViewItem($package.Name)
            $item.SubItems.Add($package.ID) | Out-Null
            $item.SubItems.Add($package.CurrentVersion) | Out-Null
            $item.SubItems.Add($package.AvailableVersion) | Out-Null
            $item.SubItems.Add($package.UpdateStatus) | Out-Null
            $item.SubItems.Add($package.Source) | Out-Null
            $item.Tag = $package

            # Color coding
            if ($package.HasUpdate) {
                $item.BackColor = [System.Drawing.Color]::LightYellow
            } elseif ($package.UpdateStatus -eq "Up to date") {
                $item.BackColor = [System.Drawing.Color]::LightGreen
            }

            $itemsToAdd += $item
        }

        # Batch add all items for better performance
        if ($itemsToAdd.Count -gt 0) {
            $listView.Items.AddRange($itemsToAdd)
        }
    } finally {
        $listView.EndUpdate()
    }

    # Apply current sort order
    Apply-CurrentSort -lv $listView -column $script:installedSortColumn -ascending $script:installedSortAscending

    Filter-Packages
}

# Performance: Debounced filtering to reduce excessive UI updates on fast typing
function Start-FilterDebounce {
    if ($script:filterDebounceTimer -ne $null) {
        $script:filterDebounceTimer.Stop()
        $script:filterDebounceTimer.Dispose()
    }

    $script:filterDebounceTimer = New-Object System.Windows.Forms.Timer
    $script:filterDebounceTimer.Interval = 300  # 300ms delay
    $script:filterDebounceTimer.Add_Tick({
        $script:filterDebounceTimer.Stop()
        $script:filterDebounceTimer.Dispose()
        $script:filterDebounceTimer = $null
        Filter-Packages
    })
    $script:filterDebounceTimer.Start()
}

# Function to filter packages based on search
function Filter-Packages {
    $searchTerm = $searchBox.Text.ToLower()

    # Performance optimization: Use BeginUpdate/EndUpdate to prevent flicker during filtering
    $listView.BeginUpdate()
    try {
        foreach ($item in $listView.Items) {
            $package = $item.Tag
            $visible = $searchTerm -eq "" -or
                      $package.Name.ToLower().Contains($searchTerm) -or
                      $package.ID.ToLower().Contains($searchTerm)

            if (-not $visible) {
                $item.BackColor = [System.Drawing.Color]::LightGray
                $item.ForeColor = [System.Drawing.Color]::Gray
            } else {
                $item.ForeColor = [System.Drawing.Color]::Black
                # Restore original background color based on update status
                if ($package.HasUpdate) {
                    $item.BackColor = [System.Drawing.Color]::LightYellow
                } elseif ($package.UpdateStatus -eq "Up to date") {
                    $item.BackColor = [System.Drawing.Color]::LightGreen
                }
                # Leave default color for Unknown status (don't set to white)
            }
        }
    } finally {
        $listView.EndUpdate()
    }
}

# Function to update selected package
function Update-SelectedPackage {
    if ($listView.SelectedItems.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select a package to update.", "No Selection", "OK", "Warning")
        return
    }
    
    $selectedItem = $listView.SelectedItems[0]
    $package = $selectedItem.Tag

    # Security: Validate package ID before processing
    if (-not (Test-PackageIdSecurity $package.ID)) {
        [System.Windows.Forms.MessageBox]::Show("Invalid package ID detected. Operation cancelled for security.", "Security Error", "OK", "Error")
        Write-Info "ERROR: Security validation failed for package ID: $($package.ID)"
        return
    }

    if (-not $package.HasUpdate) {
        [System.Windows.Forms.MessageBox]::Show("The selected package is already up to date.", "No Update Available", "OK", "Information")
        return
    }
    
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Update '$($package.Name)' from version $($package.CurrentVersion) to $($package.AvailableVersion)?",
        "Confirm Update",
        "YesNo",
        "Question"
    )
    
    if ($result -eq "Yes") {
        Write-Info "Starting update for '$($package.Name)' (ID: $($package.ID))"
        Write-Info "Upgrading from version $($package.CurrentVersion) to $($package.AvailableVersion)"
        $statusLabel.Text = "Updating $($package.Name)... Please wait."
        $progressBar.Value = 0
        $form.Refresh()

        try {
            Write-Log "Executing: winget upgrade `"$($package.ID)`" --accept-source-agreements --accept-package-agreements" -NoClean
            Start-Spinner "Updating $($package.Name)..."
            # Security fix: Use proper argument array to prevent command injection
            $args = @('upgrade', $package.ID, '--accept-source-agreements', '--accept-package-agreements')
            $output = & winget $args 2>&1 | Out-String
            Stop-Spinner "Update completed"
            Write-Log $output

            if ($LASTEXITCODE -eq 0) {
                $package.CurrentVersion = $package.AvailableVersion
                $package.UpdateStatus = "Up to date"
                $package.HasUpdate = $false

                $selectedItem.SubItems[2].Text = $package.CurrentVersion
                $selectedItem.SubItems[4].Text = $package.UpdateStatus
                $selectedItem.BackColor = [System.Drawing.Color]::LightGreen

                $progressBar.Value = 100
                $statusLabel.Text = "Successfully updated $($package.Name) to version $($package.CurrentVersion)."
                Write-Info "SUCCESS: Updated '$($package.Name)' to version $($package.CurrentVersion)"
            } else {
                $progressBar.Value = 0
                $statusLabel.Text = "Failed to update $($package.Name)."
                Write-Info "FAILED: Update failed for '$($package.Name)' (exit code: $LASTEXITCODE)"
                [System.Windows.Forms.MessageBox]::Show("Update failed. Check if the package requires administrator privileges or if it's currently in use.", "Update Failed", "OK", "Error")
            }
        }
        catch {
            $progressBar.Value = 0
            $statusLabel.Text = "Error during update: $($_.Exception.Message)"
            Write-Info "ERROR: Update failed for '$($package.Name)' - $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show("Error: $($_.Exception.Message)", "Update Error", "OK", "Error")
        }
    }
}

# Function to update all packages
function Update-AllPackages {
    $packagesWithUpdates = $script:allPackages | Where-Object { $_.HasUpdate }
    
    if ($packagesWithUpdates.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("No packages have available updates.", "No Updates", "OK", "Information")
        return
    }
    
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Update all $($packagesWithUpdates.Count) package(s) with available updates?",
        "Confirm Update All",
        "YesNo",
        "Question"
    )
    
    if ($result -eq "Yes") {
        Write-Info "Starting bulk update for $($packagesWithUpdates.Count) package(s)"
        foreach ($pkg in $packagesWithUpdates) {
            Write-Info "  - $($pkg.Name) ($($pkg.CurrentVersion) -> $($pkg.AvailableVersion))"
        }
        $statusLabel.Text = "Updating all packages... This may take several minutes."
        $progressBar.Value = 0
        $form.Refresh()

        try {
            Write-Log "Executing: winget upgrade --all --accept-source-agreements --accept-package-agreements" -NoClean
            Start-Spinner "Updating all packages..."
            $output = & winget upgrade --all --accept-source-agreements --accept-package-agreements 2>&1 | Out-String
            Stop-Spinner "Bulk update completed"
            Write-Log $output

            if ($LASTEXITCODE -eq 0) {
                $progressBar.Value = 100
                $statusLabel.Text = "Successfully updated all packages. Refreshing list..."
                Write-Info "SUCCESS: Bulk update completed successfully"

                # Refresh the package list to get updated versions
                Start-Sleep -Seconds 2
                Check-Updates
            } else {
                $progressBar.Value = 0
                $statusLabel.Text = "Some packages failed to update. Check the output for details."
                Write-Info "WARNING: Some packages failed to update (exit code: $LASTEXITCODE)"
                [System.Windows.Forms.MessageBox]::Show("Some updates failed. This may be due to packages in use or requiring administrator privileges.", "Partial Update", "OK", "Warning")
            }
        }
        catch {
            $progressBar.Value = 0
            $statusLabel.Text = "Error during bulk update: $($_.Exception.Message)"
            Write-Info "ERROR: Bulk update failed - $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show("Error: $($_.Exception.Message)", "Update Error", "OK", "Error")
        }
    }
}

# Function to uninstall selected package
function Uninstall-SelectedPackage {
    if ($listView.SelectedItems.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select a package to uninstall.", "No Selection", "OK", "Warning")
        return
    }
    
    $selectedItem = $listView.SelectedItems[0]
    $package = $selectedItem.Tag

    # Security: Validate package ID before processing
    if (-not (Test-PackageIdSecurity $package.ID)) {
        [System.Windows.Forms.MessageBox]::Show("Invalid package ID detected. Operation cancelled for security.", "Security Error", "OK", "Error")
        Write-Info "ERROR: Security validation failed for package ID: $($package.ID)"
        return
    }

    # Security: Validate package name for fallback uninstall
    if (-not (Test-InputSecurity $package.Name)) {
        [System.Windows.Forms.MessageBox]::Show("Invalid package name detected. Operation cancelled for security.", "Security Error", "OK", "Error")
        Write-Info "ERROR: Security validation failed for package name: $($package.Name)"
        return
    }

    # Enhanced uninstall dialog with options
    $dialogResult = [System.Windows.Forms.MessageBox]::Show(
        "Are you sure you want to uninstall '$($package.Name)'?`n`nTip: If uninstall fails, close the application first or run as Administrator.",
        "Confirm Uninstall",
        "YesNo",
        "Question"
    )
    
    if ($dialogResult -eq "Yes") {
        Write-Info "Starting uninstall for '$($package.Name)' (ID: $($package.ID))"
        Write-Info "Current version: $($package.CurrentVersion)"
        $statusLabel.Text = "Uninstalling $($package.Name)... Please wait."
        $progressBar.Value = 20
        $form.Refresh()

        try {
            # Determine the best uninstall approach based on package ID format
            $uninstallId = $package.ID
            $isMsixPackage = $package.ID -match "^MSIX\\" -or $package.Source -eq "msstore"

            if ($isMsixPackage) {
                # For MSIX packages, extract the base package name (without version suffix)
                if ($package.ID -match "^MSIX\\([^_]+)") {
                    $uninstallId = $matches[1]
                    Write-Info "MSIX package detected, using base ID: $uninstallId"
                }
            }

            # Try standard uninstall first (by ID)
            Write-Info "Attempting standard uninstall by ID..."
            Write-Log "Executing: winget uninstall `"$uninstallId`" --accept-source-agreements --silent" -NoClean
            Start-Spinner "Uninstalling $($package.Name)..."
            # Security fix: Use proper argument array to prevent command injection
            $args = @('uninstall', $uninstallId, '--accept-source-agreements', '--silent')
            $output = & winget $args 2>&1 | Out-String
            Stop-Spinner "Uninstall completed"

            # If ID-based uninstall failed for MSIX, try by name
            if ($LASTEXITCODE -ne 0 -and $isMsixPackage) {
                Write-Log $output
                Write-Info "ID-based uninstall failed, trying by name..."
                Write-Log "Executing: winget uninstall --name `"$($package.Name)`" --accept-source-agreements --silent" -NoClean
                Start-Spinner "Uninstalling by name..."
                # Security fix: Use proper argument array to prevent command injection
                $args = @('uninstall', '--name', $package.Name, '--accept-source-agreements', '--silent')
                $output = & winget $args 2>&1 | Out-String
                Stop-Spinner "Uninstall by name completed"
            }

            Write-Log $output
            $progressBar.Value = 80

            if ($LASTEXITCODE -eq 0) {
                $progressBar.Value = 100
                $statusLabel.Text = "Successfully uninstalled $($package.Name)."
                Write-Info "SUCCESS: Uninstalled '$($package.Name)'"
                $listView.Items.Remove($selectedItem)
                $script:allPackages = $script:allPackages | Where-Object { $_.ID -ne $package.ID }
            } else {
                # If standard uninstall fails, offer force options
                $progressBar.Value = 0
                $statusLabel.Text = "Standard uninstall failed for $($package.Name)."
                Write-Info "FAILED: Standard uninstall failed for '$($package.Name)' (exit code: $LASTEXITCODE)"
                
                $retryResult = [System.Windows.Forms.MessageBox]::Show(
                    "Standard uninstall failed. This usually happens when:`n" +
                    "- The application is currently running`n" +
                    "- Administrator privileges are required`n" +
                    "- The package is a system component`n`n" +
                    "Would you like to try a force uninstall?`n" +
                    "(This may require Administrator privileges)",
                    "Uninstall Failed - Try Force?",
                    "YesNo",
                    "Warning"
                )
                
                if ($retryResult -eq "Yes") {
                    Write-Info "Attempting force uninstall..."
                    $statusLabel.Text = "Attempting force uninstall of $($package.Name)..."
                    $progressBar.Value = 20
                    $form.Refresh()

                    # Try force uninstall with same cleaned ID
                    Write-Log "Executing: winget uninstall `"$uninstallId`" --force --accept-source-agreements --silent" -NoClean
                    Start-Spinner "Force uninstalling $($package.Name)..."
                    # Security fix: Use proper argument array to prevent command injection
                    $args = @('uninstall', $uninstallId, '--force', '--accept-source-agreements', '--silent')
                    $forceOutput = & winget $args 2>&1 | Out-String
                    Stop-Spinner "Force uninstall completed"
                    Write-Log $forceOutput
                    $progressBar.Value = 80

                    if ($LASTEXITCODE -eq 0) {
                        $progressBar.Value = 100
                        $statusLabel.Text = "Successfully force-uninstalled $($package.Name)."
                        Write-Info "SUCCESS: Force-uninstalled '$($package.Name)'"
                        $listView.Items.Remove($selectedItem)
                        $script:allPackages = $script:allPackages | Where-Object { $_.ID -ne $package.ID }
                    } else {
                        $progressBar.Value = 0
                        $statusLabel.Text = "Force uninstall also failed for $($package.Name)."
                        Write-Info "FAILED: Force uninstall also failed for '$($package.Name)' (exit code: $LASTEXITCODE)"
                        
                        # Show detailed troubleshooting
                        [System.Windows.Forms.MessageBox]::Show(
                            "Force uninstall failed. Try these solutions:`n`n" +
                            "1. Close '$($package.Name)' completely (check Task Manager)`n" +
                            "2. Run this tool as Administrator:`n" +
                            "   Right-click PowerShell -> 'Run as Administrator'`n" +
                            "3. Manually uninstall through Windows Settings:`n" +
                            "   Settings -> Apps -> Find '$($package.Name)' -> Uninstall`n" +
                            "4. Some system packages cannot be uninstalled`n`n" +
                            "Package ID: $($package.ID)",
                            "Uninstall Troubleshooting",
                            "OK",
                            "Information"
                        )
                    }
                }
            }
        }
        catch {
            $progressBar.Value = 0
            $statusLabel.Text = "Error during uninstall: $($_.Exception.Message)"
            Write-Info "ERROR: Uninstall failed for '$($package.Name)' - $($_.Exception.Message)"
            [System.Windows.Forms.MessageBox]::Show(
                "Uninstall error: $($_.Exception.Message)`n`n" +
                "Try running PowerShell as Administrator.",
                "Uninstall Error",
                "OK",
                "Error"
            )
        }
    }
}

# Event handlers for Installed Packages tab
$refreshButton.Add_Click({ Refresh-PackageList })
$checkUpdatesButton.Add_Click({ Check-Updates -Force })
$updateButton.Add_Click({ Update-SelectedPackage })
$updateAllButton.Add_Click({ Update-AllPackages })
$uninstallButton.Add_Click({ Uninstall-SelectedPackage })
$exitButton.Add_Click({ $form.Close() })
$searchBox.Add_TextChanged({ Start-FilterDebounce })

$showAllButton.Add_Click({ 
    $script:currentFilter = "all"
    Update-ListView 
})
$showUpdatesButton.Add_Click({ 
    $script:currentFilter = "updates"
    Update-ListView 
})

$listView.Add_SelectedIndexChanged({
    $hasSelection = $listView.SelectedItems.Count -gt 0
    $uninstallButton.Enabled = $hasSelection
    
    if ($hasSelection) {
        $package = $listView.SelectedItems[0].Tag
        $updateButton.Enabled = $package.HasUpdate
    } else {
        $updateButton.Enabled = $false
    }
})

# Add double-click to update if available, otherwise show details
$listView.Add_DoubleClick({ 
    if ($listView.SelectedItems.Count -gt 0) {
        $package = $listView.SelectedItems[0].Tag
        if ($package.HasUpdate) {
            Update-SelectedPackage
        } else {
            [System.Windows.Forms.MessageBox]::Show(
                "Package: $($package.Name)`nID: $($package.ID)`nVersion: $($package.CurrentVersion)`nStatus: $($package.UpdateStatus)`nSource: $($package.Source)",
                "Package Details",
                "OK",
                "Information"
            )
        }
    }
})

# Event handlers for Search & Install tab
$searchButton.Add_Click({ Search-Packages })
$installButton.Add_Click({ Install-SelectedPackage })

# Allow Enter key to trigger search
$searchInstallBox.Add_KeyDown({
    if ($_.KeyCode -eq "Enter") {
        Search-Packages
    }
})

$searchListView.Add_SelectedIndexChanged({
    $hasSelection = $searchListView.SelectedItems.Count -gt 0
    $installButton.Enabled = $hasSelection
})

# Add double-click to install
$searchListView.Add_DoubleClick({
    if ($searchListView.SelectedItems.Count -gt 0) {
        Install-SelectedPackage
    }
})

# Event handlers for Top 100 Apps tab
$top50InstallButton.Add_Click({ Install-Top100App })

$top50ListView.Add_SelectedIndexChanged({
    $hasSelection = $top50ListView.SelectedItems.Count -gt 0
    if ($hasSelection) {
        $tagData = $top50ListView.SelectedItems[0].Tag
        # Disable install button if app is already installed
        $top50InstallButton.Enabled = -not $tagData.Installed
    } else {
        $top50InstallButton.Enabled = $false
    }
})

# Add double-click to install from Top 100
$top50ListView.Add_DoubleClick({
    if ($top50ListView.SelectedItems.Count -gt 0) {
        Install-Top100App
    }
})

# Add controls to Installed Packages tab
$tabInstalled.Controls.Add($listView)
$tabInstalled.Controls.Add($refreshButton)
$tabInstalled.Controls.Add($checkUpdatesButton)
$tabInstalled.Controls.Add($updateButton)
$tabInstalled.Controls.Add($updateAllButton)
$tabInstalled.Controls.Add($uninstallButton)
$tabInstalled.Controls.Add($exitButton)
$tabInstalled.Controls.Add($searchLabel)
$tabInstalled.Controls.Add($searchBox)
$tabInstalled.Controls.Add($showAllButton)
$tabInstalled.Controls.Add($showUpdatesButton)
$tabInstalled.Controls.Add($progressBar)
$tabInstalled.Controls.Add($statusLabel)

# Add controls to Search & Install tab
$tabSearch.Controls.Add($searchInstallLabel)
$tabSearch.Controls.Add($searchInstallBox)
$tabSearch.Controls.Add($searchButton)
$tabSearch.Controls.Add($installButton)
$tabSearch.Controls.Add($searchSilentCheckbox)
$tabSearch.Controls.Add($searchListView)
# Progress bar and status label are shared - add them to this tab too
$tabSearch.Controls.Add($progressBar)
$tabSearch.Controls.Add($statusLabel)

# Add controls to Top 100 Apps tab
$tabTop50.Controls.Add($top50Label)
$tabTop50.Controls.Add($top50InstallButton)
$tabTop50.Controls.Add($top50SilentCheckbox)
$tabTop50.Controls.Add($top50ListView)
$tabTop50.Controls.Add($progressBar)
$tabTop50.Controls.Add($statusLabel)

# Add tabs to tab control
$tabControl.TabPages.Add($tabInstalled)
$tabControl.TabPages.Add($tabSearch)
$tabControl.TabPages.Add($tabTop50)

# Auto-refresh when Installed Packages tab is selected
$tabControl.Add_SelectedIndexChanged({
    if ($tabControl.SelectedTab -eq $tabInstalled) {
        # Refresh the package list
        Refresh-PackageList -Silent
        # Check updates only if interval has passed
        Check-Updates -Silent
    }
})

# Assemble the SplitContainer
$splitContainer.Panel1.Controls.Add($tabControl)
$splitContainer.Panel2.Controls.Add($terminalPanel)

# Add controls to form in correct order for proper docking
# In WinForms, controls added last are processed first for docking
# So we add SplitContainer first (fills remaining space), then MenuStrip (docks to top)
$form.Controls.Add($splitContainer)
$form.Controls.Add($menuStrip)

# Function to auto-size ListView columns to fill available width
function Update-ListViewColumns {
    param(
        [System.Windows.Forms.ListView]$lv,
        [int[]]$proportions  # Relative widths for each column
    )

    if ($lv.Width -lt 100) { return }  # Avoid division issues when minimized

    # Calculate available width (subtract scrollbar width and a small margin)
    $availableWidth = $lv.ClientSize.Width - 5

    # Calculate total proportion units
    $totalProportions = ($proportions | Measure-Object -Sum).Sum

    # Set each column width proportionally
    for ($i = 0; $i -lt $lv.Columns.Count -and $i -lt $proportions.Count; $i++) {
        $colWidth = [Math]::Floor($availableWidth * $proportions[$i] / $totalProportions)
        $lv.Columns[$i].Width = $colWidth
    }
}

# Column proportions for each ListView
# Installed: Name(25%), ID(22%), Current(12%), Available(12%), Status(12%), Source(8%)
$script:installedColumnProportions = @(25, 22, 13, 13, 12, 8)
# Search: Name(30%), ID(25%), Version(15%), Publisher(20%), Source(10%)
$script:searchColumnProportions = @(30, 25, 15, 20, 10)
# Top 100: Rank(5%), Name(18%), ID(22%), Category(10%), Description(45%)
$script:top50ColumnProportions = @(5, 18, 22, 10, 45)

# Function to update internal control positions when tab panel resizes
function Update-TabControlLayout {
    $panelWidth = $splitContainer.Panel1.ClientSize.Width
    $panelHeight = $splitContainer.Panel1.ClientSize.Height

    # Account for tab header height (40px) - usable height inside TabPage is less
    $tabContentHeight = $panelHeight - 45  # Tab headers + padding

    # Update progress bar and status label positions for all tabs
    # These are positioned relative to the TabPage content area
    $progressBar.Location = New-Object System.Drawing.Point(10, ($tabContentHeight - 75))
    $progressBar.Size = New-Object System.Drawing.Size(($panelWidth - 30), 20)
    $statusLabel.Location = New-Object System.Drawing.Point(10, ($tabContentHeight - 50))
    $statusLabel.Size = New-Object System.Drawing.Size(($panelWidth - 30), 45)

    # Update list views - use full available height
    # Progress bar and status label will overlay when needed during operations
    $listView.Location = New-Object System.Drawing.Point(10, 75)
    $listView.Size = New-Object System.Drawing.Size(($panelWidth - 30), ($tabContentHeight - 75))
    $searchListView.Location = New-Object System.Drawing.Point(10, 50)
    $searchListView.Size = New-Object System.Drawing.Size(($panelWidth - 30), ($tabContentHeight - 55))
    $top50ListView.Location = New-Object System.Drawing.Point(10, 45)
    $top50ListView.Size = New-Object System.Drawing.Size(($panelWidth - 30), ($tabContentHeight - 50))

    # Update search box positions
    $searchBox.Location = New-Object System.Drawing.Point(($panelWidth - 220), 12)
    $searchLabel.Location = New-Object System.Drawing.Point(($panelWidth - 270), 15)

    # Update Install button and checkbox positions (centered) - same position on both tabs
    # Install button at center, Silent checkbox to its right
    $centerX = [Math]::Floor($panelWidth / 2)
    $top50InstallButton.Location = New-Object System.Drawing.Point(($centerX - 110), 8)
    $top50SilentCheckbox.Location = New-Object System.Drawing.Point(($centerX + 5), 12)
    $installButton.Location = New-Object System.Drawing.Point(($centerX - 110), 8)
    $searchSilentCheckbox.Location = New-Object System.Drawing.Point(($centerX + 5), 12)

    # Auto-size columns to fill available width
    Update-ListViewColumns -lv $listView -proportions $script:installedColumnProportions
    Update-ListViewColumns -lv $searchListView -proportions $script:searchColumnProportions
    Update-ListViewColumns -lv $top50ListView -proportions $script:top50ColumnProportions
}

# Handle splitter moved event to update layout
$splitContainer.Add_SplitterMoved({
    Update-TabControlLayout
})

# Show the form
[System.Windows.Forms.Application]::EnableVisualStyles()

# Background refresh state
$script:backgroundRefreshStage = 0
$script:backgroundOutput = ""

# Background timer tick handler - runs winget commands without blocking UI
$script:backgroundTimer.Add_Tick({
    if ($script:backgroundRefreshStage -eq 1) {
        # Stage 1: Start package list refresh
        $script:backgroundRefreshStage = 2
        $statusLabel.Text = "Refreshing package list in background..."

        # Run winget list in a job
        $script:bgJob = Start-Job -ScriptBlock {
            & winget list --accept-source-agreements 2>&1 | Out-String
        }
    }
    elseif ($script:backgroundRefreshStage -eq 2) {
        # Stage 2: Check if package list job is done
        if ($script:bgJob.State -eq 'Completed') {
            $output = Receive-Job -Job $script:bgJob
            Remove-Job -Job $script:bgJob

            $newPackages = Parse-WingetOutput $output
            if ($newPackages.Count -gt 0) {
                $script:allPackages = $newPackages
                Update-ListView
                Populate-Top100Apps  # Refresh to show installed status
            }

            $script:backgroundRefreshStage = 3
            $statusLabel.Text = "Checking for updates in background..."

            # Start update check job
            $script:bgJob = Start-Job -ScriptBlock {
                & winget upgrade --accept-source-agreements 2>&1 | Out-String
            }
        }
    }
    elseif ($script:backgroundRefreshStage -eq 3) {
        # Stage 3: Check if update check job is done
        if ($script:bgJob.State -eq 'Completed') {
            $output = Receive-Job -Job $script:bgJob
            Remove-Job -Job $script:bgJob

            $upgrades = Parse-WingetUpgradeOutput $output

            # Update package objects with available versions
            $updatesCount = 0
            foreach ($package in $script:allPackages) {
                if ($upgrades.ContainsKey($package.ID)) {
                    $package.AvailableVersion = $upgrades[$package.ID]
                    $package.UpdateStatus = "Available"
                    $package.HasUpdate = $true
                    $updatesCount++
                } else {
                    $package.AvailableVersion = $package.CurrentVersion
                    $package.UpdateStatus = "Up to date"
                    $package.HasUpdate = $false
                }
            }

            Save-PackageCache  # Save to cache
            Update-ListView
            Populate-Top100Apps  # Refresh installed status

            $updateAllButton.Enabled = $updatesCount -gt 0
            $statusLabel.Text = "Ready. $($script:allPackages.Count) packages, $updatesCount update(s) available."

            # Stop the timer - background refresh complete
            $script:backgroundTimer.Stop()
            $script:backgroundRefreshStage = 0
            $script:isBackgroundRefreshing = $false
        }
    }
})

# Auto-refresh and check updates on form load
$form.Add_Shown({
    # Apply localized language strings to all UI elements
    Apply-Language

    # Set splitter to give 80% to tabs, 20% to console (smaller command log)
    $splitContainer.SplitterDistance = [Math]::Floor($splitContainer.Height * 0.80)

    # Initial layout update - call twice to ensure proper positioning
    Update-TabControlLayout
    $form.Refresh()
    Update-TabControlLayout

    # Try to load from cache for instant startup
    $cacheAge = Load-PackageCache

    if ($cacheAge -ne $null -and $script:allPackages.Count -gt 0) {
        # Cache exists - display immediately
        Update-ListView
        Populate-Top100Apps

        $ageMinutes = [Math]::Round($cacheAge.TotalMinutes)
        $statusLabel.Text = "Loaded $($script:allPackages.Count) packages from cache ($ageMinutes min old). Refreshing in background..."

        # Start background refresh
        $script:isBackgroundRefreshing = $true
        $script:backgroundRefreshStage = 1
        $script:backgroundTimer.Start()
    } else {
        # No cache - do synchronous load (first run)
        $form.Refresh()
        Refresh-PackageList
        Check-Updates
        Populate-Top100Apps  # Call AFTER packages are loaded so installed status is correct
    }
})

# Handle form resize to update layout
$form.Add_Resize({
    if ($form.WindowState -ne [System.Windows.Forms.FormWindowState]::Minimized) {
        Update-TabControlLayout
    }
})

$form.ShowDialog() | Out-Null