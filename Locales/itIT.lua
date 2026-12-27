-- itIT.lua : Italiano
-- Key = the English text used in the code, value = the Italian text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Texts that sit on buttons / tabs / table headers are kept SHORT on purpose (the buttons are only ~54 px wide);
-- anything that is still too wide is shrunk automatically by GT.FitText (UI/Style.lua).
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.itIT = {
    -- ===== main window / buttons =====
    ["Timers"] = "Timer",
    ["Nodes"] = "Punti",
    ["Nav"] = "Nav",
    ["Timing"] = "Tempi",
    ["Settings"] = "Opzioni",
    ["Help"] = "Aiuto",
    ["Minimap HUD"] = "HUD minimappa",
    ["How to use GatherTimes"] = "Come usare GatherTimes",
    ["All checked"] = "Tutti i selezionati",
    ["Click again!"] = "Clicca ancora!",

    -- ===== main table =====
    ["Group"] = "Gruppo",
    ["Status"] = "Stato",
    ["Timer"] = "Timer",
    ["Idle"] = "Inattivo",
    ["Ready"] = "Pronto",
    ["Waiting"] = "Attesa",
    ["up"] = "pronti",
    ["%d items, %d groups, %d spots"] = "%d ogg., %d gr., %d pos.",
    ["%d groups, %d spots"] = "%d gr., %d pos.",
    ["No %s spots learned in this zone yet."] = "Nessuna posizione %s appresa in questa zona.",
    ["No spots learned in this zone yet - gather something."] = "Nessuna posizione appresa - raccogli qualcosa.",
    ["scroll for more"] = "scorri per altro",
    ["In bags: |cffffd100%d|r"] = "Nelle borse: |cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   In banca: |cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "PRONTO",
    ["%d yd"] = "%d yd",
    ["Next: nothing in range"] = "Prossimo: niente in raggio",
    ["Next: %s%s - %s - %d yd"] = "Prossimo: %s%s - %s - %d yd",
    ["Left-click: TomTom waypoint"] = "Clic sx: waypoint TomTom",
    ["Grp"] = "Gr.",
    ["Node"] = "Punto",
    ["Time"] = "Tempo",
    ["No active timers - go gather something"] = "Nessun timer - vai a raccogliere",
    ["Clear waypoint"] = "Canc. waypoint",
    ["Reset session"] = "Reset sessione",
    ["Waypoint cleared."] = "Waypoint cancellato.",
    ["Session: %dh %02dm"] = "Sessione: %dh %02dm",
    ["%s: %d  (%.0f/hr)"] = "%s: %d  (%.0f/h)",
    ["Total: %d  (%.0f/hr)"] = "Totale: %d  (%.0f/h)",
    ["LOW HEALTH %d%%"] = "POCA SALUTE %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "Predef.",
    ["Raid Warning"] = "Avviso raid",
    ["Raid W"] = "Raid",
    ["Ready Check"] = "Appello",
    ["Ready C"] = "Appello",
    ["Alarm"] = "Allarme",
    ["Level Up"] = "Livello",
    ["Map Ping"] = "Ping",
    ["None"] = "Nessuno",
    ["Left / right click to change colour"] = "Clic sx/dx: cambia colore",
    ["All"] = "Tutti",
    ["Herbs"] = "Erbe",
    ["Ore"] = "Minerali",
    ["Ores"] = "Minerali",
    ["All nodes"] = "Tutti",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "Scegli Erbe o Minerali sopra per impostare i gruppi.",
    ["On"] = "On",
    ["Min"] = "Min",
    ["Col"] = "Col",
    ["Sound"] = "Suono",
    ["all zones"] = "tutte",
    ["all zones (no data here yet)"] = "tutte (nessun dato qui)",
    ["this zone"] = "qui",
    ["This zone only"] = "Solo questa zona",
    ["List all"] = "Mostra tutti",
    ["Nodes per group: %s"] = "Punti/gruppo: %s",
    ["Nodes up per group (at least): %s"] = "Pronti/gruppo (min): %s",
    ["Item tooltip on hover"] = "Tooltip oggetto al passaggio",
    ["Select All"] = "Sel. tutti",
    ["Select None"] = "Sel. nessuno",
    ["Reset"] = "Reset",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "%d punto/i reimpostato/i: tempo, colore e suono predefiniti.",

    -- ===== Nav panel =====
    ["Route"] = "Percorso",
    ["Markers"] = "Marker",
    ["Arrow"] = "Freccia",
    ["Only include ready nodes"] = "Solo punti pronti",
    ["Draw route on map"] = "Traccia percorso su mappa",
    ["Max route nodes: %s"] = "Punti max: %s",
    ["Time window: %s sec"] = "Finestra: %s sec",
    ["Build route"] = "Crea percorso",
    ["Next step"] = "Prossimo",
    ["Clear route"] = "Cancella",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "Scegli una risorsa o tutte quelle attive. Crea un percorso tra i timer attivi. La freccia automatica richiede TomTom.",
    ["Show spawn pins on map and minimap"] = "Marker su mappa e minimappa",
    ["Show group labels (G1, G2...)"] = "Etichette gruppo (G1, G2...)",
    ["Refresh pins"] = "Aggiorna",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "I marker indicano le posizioni memorizzate. Il numero G corrisponde alla lista Timer.",
    ["Use TomTom integration"] = "Usa TomTom",
    ["Auto-set waypoint to nearest node"] = "Waypoint auto al più vicino",
    ["Arrow distance threshold: %s yd"] = "Distanza freccia: %s yd",
    ["Waypoint to nearest"] = "Al più vicino",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "Richiede TomTom. Indica il punto attivo più vicino a portata e segue il percorso.",
    ["Route:"] = "Percorso:",
    ["No node in range."] = "Nessun punto nel raggio.",
    ["TomTom waypoint set to %s (%d yd)"] = "Waypoint TomTom impostato su %s (%d yd)",
    ["Map / minimap pins refreshed."] = "Marker di mappa / minimappa aggiornati.",
    ["No route planned"] = "Nessun percorso",
    ["Step %d/%d, %.0f yd total"] = "Passo %d/%d, %.0f yd",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "Ottimizzatore: servono almeno 2 punti. Trovati: %d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "Percorso creato: %d punti, distanza totale %.0f yd",
    ["Route step %d/%d: %s (%d yd)"] = "Passo %d/%d: %s (%d yd)",
    ["No route planned. Use Nav > Build route"] = "Nessun percorso. Usa Nav > Crea percorso",
    ["Route complete! Use Nav > Build route for a new route."] = "Percorso completato! Usa Nav > Crea percorso per uno nuovo.",
    ["Route cleared."] = "Percorso cancellato.",
    ["TomTom is not installed, or the TomTom option is off."] = "TomTom non è installato o l'opzione TomTom è disattivata.",
    ["unchecked"] = "non verificato",

    -- ===== Timing panel =====
    ["Now"] = "Ora",
    ["Learned (n)"] = "Appreso (n)",
    ["Taken"] = "Vuoto",
    ["%.1f min"] = "%.1f min",
    ["One shared timer per group"] = "Un timer per gruppo",
    ["Detect empty nodes (taken by someone)"] = "Rileva punti vuoti (presi)",
    ["Use game messages (\"someone is using that\")"] = "Usa messaggi di gioco (\"in uso\")",
    ["Auto-adjust learned times"] = "Regola automaticamente i tempi appresi",
    ["Learned times:"] = "Tempi appresi:",
    ["Per item"] = "Per oggetto",
    ["Per zone"] = "Per zona",
    ["Apply all faster"] = "Applica i più veloci",
    ["%d respawn time(s) updated."] = "%d tempo/i di respawn aggiornato/i.",
    ["Learned timing data cleared."] = "Dati di tempo appresi cancellati.",

    -- ===== Settings panel =====
    ["General"] = "Generale",
    ["Display"] = "Aspetto",
    ["Tools"] = "Strumenti",
    ["Alerts"] = "Avvisi",
    ["World map"] = "Mappa mondo",
    ["On-screen alert when ready"] = "Avviso a schermo quando pronto",
    ["Alert range: %s"] = "Raggio avviso: %s",
    ["any distance"] = "illimitato",
    ["off"] = "off",
    ["Low health warning (Hardcore)"] = "Avviso poca salute (Hardcore)",
    ["Warn below: %s"] = "Avvisa sotto: %s",
    ["Node offset while gathering: %s"] = "Scarto punto in raccolta: %s",
    ["Ready status lasts: %s"] = "Durata Pronto: %s",
    ["%d sec"] = "%d sec",
    ["%d min"] = "%d min",
    ["%d min %d sec"] = "%d min %d sec",
    ["Right-click a spot: group menu"] = "Clic dx su posizione: menu gruppo",
    ["Test alert"] = "Prova avviso",
    ["Reset timers"] = "Reset timer",
    ["Timer data wiped (your settings are kept)."] = "Dati timer cancellati (impostazioni mantenute).",
    ["Map text size (all nodes, minimap + world map): %s"] = "Testo mappe (minimappa + mondo): %s",
    ["Window size: %s"] = "Dimensione finestra: %s",
    ["See-through while moving"] = "Trasparente in movimento",
    ["Window visibility while moving: %s"] = "Visibilità in movimento: %s",
    ["Keep windows visible"] = "Mantieni finestre visibili",
    ["Alert when chat announces maintenance"] = "Avviso su annuncio manutenzione",
    ["Maintenance flash colour: %s"] = "Colore flash manutenz.: %s",
    ["Alert time: %s"] = "Durata avviso: %s",
    ["Red"] = "Rosso",
    ["Blue"] = "Blu",
    ["Green"] = "Verde",
    ["Yellow"] = "Giallo",
    ["Magenta"] = "Magenta",
    ["Cyan"] = "Ciano",
    ["Orange"] = "Arancio",
    ["Language:"] = "Lingua:",
    ["Import is already running."] = "L'importazione è già in corso.",
    ["Import started... (this runs in the background, the game stays usable)"] = "Importazione avviata... (procede in background, il gioco resta utilizzabile)",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "La libreria %s è stata caricata dopo GatherTimes. Digita /reload perché distanze e segnaposto della mappa funzionino.",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "Libreria mancante: %s. Senza di essa distanze, suggerimenti di percorso, avvisi \"parti ora\" e segnaposto della mappa non funzionano. Installa l'addon HereBeDragons (o un addon che lo include) e digita /reload.",
    ["ERROR in %s (details: Settings > Tools)"] = "ERRORE in %s (dettagli: Impostazioni > Strumenti)",
    ["HUD module not loaded"] = "Modulo HUD non caricato",
    ["Loot debug ON"] = "Debug del bottino ATTIVO",
    ["Loot debug OFF"] = "Debug del bottino DISATTIVO",
    ["Left-click"] = "Clic sinistro",
    ["Right-click"] = "Clic destro",
    ["Toggle the HUD"] = "Attiva/disattiva l'HUD",
    ["HUD settings"] = "Impostazioni HUD",
    ["HUD is on"] = "L'HUD è attivo",
    ["HUD is off"] = "L'HUD è disattivato",
    ["Open / close the guide"] = "Apri / chiudi la guida",
    ["Import GatherMate2"] = "Importa GatherMate2",
    ["Clear learned spawns"] = "Canc. posizioni",
    ["Learned spawn points cleared."] = "Punti di spawn appresi cancellati.",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "Log errori (clic, Ctrl+A, Ctrl+C)",
    ["(no errors)"] = "(nessun errore)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (caricato %d volte)",
    ["Map pins: %s   Distance lib: %s"] = "Marker: %s   Lib distanza: %s",
    ["MISSING"] = "MANCA",
    ["found"] = "trovato",
    ["not found"] = "non trovato",
    ["Spawn points: %d (%d imported)"] = "Punti spawn: %d (%d importati)",
    ["Timers: %d running, %d ready"] = "Timer: %d attivi, %d pronti",
    ["This zone:"] = "Questa zona:",
    ["unknown"] = "sconosciuta",
    ["  %s: %d spots, %d groups"] = "  %s: %d pos., %d gr.",
    ["  ... and %d more"] = "  ... e altri %d",
    ["  no learned spots here yet"] = "  nessuna posizione appresa",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "Parti ora: %s%s pronto tra %d:%02d",
    ["%s%s - spot nearby"] = "%s%s - posizione vicina",
    ["SERVER MAINTENANCE"] = "MANUTENZIONE SERVER",

    -- ===== item tooltip =====
    ["Item ID"] = "ID oggetto",
    ["Icon ID"] = "ID icona",
    ["Stack size"] = "Dim. pila",
    ["In bags"] = "Nelle borse",
    ["In bank"] = "In banca",
    ["Vendor price"] = "Prezzo venditore",
    ["Auction price"] = "Prezzo asta",
    ["Auction"] = "Asta",
    ["Gathering"] = "Raccolta",
    ["Skill-ups"] = "Aumenti abilità",
    ["Your skill"] = "La tua abilità",
    ["Respawn"] = "Ricomparsa",
    ["Spots known"] = "Posizioni note",
    ["Gathered this session"] = "Raccolti (sessione)",
    ["loading..."] = "carico...",
    ["none"] = "nessuno",
    ["no price addon"] = "nessun addon prezzi",
    ["not learned"] = "non appreso",
    ["learned"] = "appreso",
    ["%d  (%d here, %d groups)"] = "%d  (%d qui, %d gruppi)",
    ["Alchemy"] = "Alchimia",
    ["Smelts into"] = "Fonde in",
    ["  +%d more"] = "  +%d altri",
    ["Mining"] = "Estrazione",
    ["Herbalism"] = "Erboristeria",
    ["red"] = "rosso",
    ["orange"] = "arancio",
    ["yellow"] = "giallo",
    ["green"] = "verde",
    ["grey"] = "grigio",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "Tempo di respawn di %s aggiornato a %.1f min (appreso).",
    ["%s: someone else took the node here - timer started."] = "%s: qualcuno ha preso il punto - timer avviato.",
    ["%s spot looks empty - estimated timer started (~)."] = "La posizione di %s sembra vuota - timer stimato avviato (~).",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d: controllate %d/%d posizioni, nessun punto per ora.",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d: %d punti erano pronti insieme - ora il gruppo segue %d timer.",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2 non è caricato. Installa e attiva prima GatherMate2 (Classic) e GatherMate2_Data.",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "Nessun dato GatherMate2 trovato. Installa GatherMate2_Data, apri /gathermate, vai su Import e importa i dati di erboristeria ed estrazione.",
    ["no map here"] = "nessuna mappa qui",
    ["%s: %d added, %d already known"] = "%s: %d aggiunti, %d già noti",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "Nessun punto corrispondente. Verifica che i dati siano importati in /gathermate.",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "Nessun punto corrispondente per questa zona. Verifica che i dati siano importati in /gathermate.",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "Import completato: %d nuovi punti di spawn, %d tue vecchie posizioni unite a posizioni esatte.",
    ["This spot is empty"] = "Questa posizione è vuota",
    ["Group taken by someone"] = "Gruppo preso da qualcuno",
    ["Move this spot to group:"] = "Sposta posizione nel gruppo:",
    ["New"] = "Nuovo",
    ["This group already has a running timer."] = "Questo gruppo ha già un timer attivo.",
    ["No learned spot here to edit."] = "Nessuna posizione appresa da modificare.",
    ["%s spot moved from G%s to G%d."] = "Posizione di %s spostata da G%s a G%d.",
    ["no active timers"] = "nessun timer attivo",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "Mappa",
    ["Overlay"] = "Anelli",
    ["Track"] = "Ricerca",
    ["Options"] = "Opzioni",
    ["Profile"] = "Profilo",
    ["Minimap"] = "Minimappa",
    ["Keybinding"] = "Tasto",
    ["Rings"] = "Anelli",
    ["Compass"] = "Bussola",
    ["While the HUD is on"] = "HUD attivo",
    ["While the HUD is off"] = "HUD spento",
    ["Behaviour"] = "Comportam.",
    ["Minimap addons"] = "Addon minimappa",
    ["Diagnostics (chat output)"] = "Diagnostica (chat)",
    ["Profiles"] = "Profili",
    ["HUD size: %s"] = "Dimensione HUD: %s",
    ["Map opacity: %s"] = "Opacità mappa: %s",
    ["Minimap zoom: %s"] = "Zoom minimappa: %s",
    ["Offset X: %s"] = "Scarto X: %s",
    ["Offset Y: %s"] = "Scarto Y: %s",
    ["Ring radius: %s"] = "Raggio anello: %s",
    ["Second ring: %s"] = "Secondo anello: %s",
    ["Ring thickness: %s"] = "Spessore anello: %s",
    ["Ring smoothness: %s"] = "Levigatura anello: %s",
    ["Button size: %s"] = "Dimensione pulsante: %s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "Clicca un profilo per sceglierlo o scrivi un nuovo nome (un nuovo profilo copia quello attuale). Il profilo in uso e «Default» non si possono eliminare. I profili sono condivisi da tutti i personaggi; ognuno ricorda il suo.",
    ["Ring colour..."] = "Colore...",
    ["Ring colour"] = "Colore anello",
    ["Ring 1"] = "Anello 1",
    ["Ring 2"] = "Anello 2",
    ["Clear"] = "Svuota",
    ["Auto"] = "Auto",
    ["HUD button"] = "Pulsante HUD",
    ["Blizzard"] = "Blizzard",
    ["Info"] = "Info",
    ["Frames"] = "Frame",
    ["Switch / new"] = "Cambia",
    ["Delete profile"] = "Elim. profilo",
    ["Reset profile"] = "Reset profilo",
    ["OK"] = "OK",
    ["Cancel"] = "Annulla",
    ["Red: %s"] = "Rosso: %s",
    ["Green: %s"] = "Verde: %s",
    ["Blue: %s"] = "Blu: %s",
    ["Opacity: %s"] = "Opacità: %s",
    ["Compass letters (N E S W)"] = "Lettere bussola (N E S O)",
    ["Heading readout"] = "Indicatore rotta",
    ["Ready-first gathering readout"] = "Raccolta: prima i nodi pronti",
    ["Show tracking button"] = "Mostra pulsante ricerca",
    ["Rotate map with player"] = "Ruota mappa col giocatore",
    ["Show player arrow"] = "Mostra freccia giocatore",
    ["Hide HUD while mounted"] = "Nascondi HUD in sella",
    ["Auto-enable with gathering tracking"] = "Auto-attiva con ricerca raccolta",
    ["Hide minimap addon skins / buttons"] = "Nascondi skin addon minimappa",
    ["Deep scan for other minimap addons"] = "Scansione addon minimappa",
    ["Debug messages"] = "Messaggi debug",
    ["Not bound"] = "Non assegnato",
    ["Press a key...  (Esc = cancel)"] = "Premi un tasto... (Esc = annulla)",
    ["Cannot change key bindings in combat."] = "Impossibile cambiare i tasti in combattimento.",
    ["Key %s was bound to another action; it now toggles the HUD."] = "Il tasto %s era assegnato ad altro; ora attiva/disattiva l'HUD.",
    ["That key cannot be bound."] = "Questo tasto non può essere assegnato.",
    ["Detected: %s"] = "Rilevato: %s",
    ["Current profile: |cffffff00%s|r"] = "Profilo attuale: |cffffff00%s|r",
    ["Created and switched to profile %s"] = "Profilo %s creato e attivato",
    ["Switched to profile %s"] = "Profilo %s attivato",
    ["Select the profile to delete first."] = "Scegli prima il profilo da eliminare.",
    ["Deleted profile %s"] = "Profilo %s eliminato",
    ["Cannot delete: %s"] = "Impossibile eliminare: %s",
    ["The settings panel is unavailable (it failed to build)."] = "Pannello opzioni non disponibile (creazione fallita).",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "Profilo: |cffffff00%s|r. Disponibili: %s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <nome> cambia (un nuovo nome copia il profilo attuale); /gthud profile delete <nome>",
    ["Usage: /gthud profile delete <name>"] = "Uso: /gthud profile delete <nome>",
    ["Click to choose tracking - drag to move"] = "Clic: scegli ricerca - trascina: sposta",
    ["Click to choose tracking"] = "Clic: scegli ricerca",
    ["Random Name"] = "Nome casuale",
    ["Disguise names"] = "Nascondi nomi",
    ["Fake player name"] = "Nome falso del giocatore",
    ["Fake pet name"] = "Nome falso del pet",
    ["Randomize Names"] = "Randomizza nomi",
    ["Apply"] = "Applica",
    ["Open / close Random Name"] = "Apri / chiudi Nome casuale",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "Ancora nessun dato di resa per zona. Raccogli prima alcuni punti.",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "Rese delle zone: %d zone su %d (ordinate per raccolte registrate)",
    ["Value: %s  (%s/hr)"] = "Valore: %s  (%s/h)",
    ["%d item type(s) without a price, not in Value"] = "%d tipo/i di oggetto senza prezzo, non inclusi nel valore",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "Ancora nulla di conteggiato. Saccheggia un'erba o un minerale, poi digita /gt debug per vedere cosa rileva l'addon.",
    ["Spot note"] = "Nota del punto",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "Il limite di punti (%d) è stato raggiunto: %d vecchi punti importati mai visitati sono stati eliminati.",
    ["Import spots"] = "Importa punti",
    ["Left-click to open or close"] = "Clic sinistro per aprire o chiudere",
    ["Configure GatherTimes"] = "Configura GatherTimes",
    ["Open / close Settings"] = "Apri / chiudi Impostazioni",
    ["Minimize"] = "Riduci",
    ["Shrink to a small info bar"] = "Riduci a una piccola barra info",
    ["+%d more"] = "+%d altri",
    ["Restore"] = "Ripristina",
    ["Minimized"] = "Ridotto",
    ["Session summary"] = "Riepilogo sessione",
    ["Select all"] = "Seleziona tutto",
    ["Ctrl+C copies"] = "Ctrl+C copia",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "Minuti. Campioni: arancione <5, giallo 5-9, verde 10+. Tempo appreso verde = più veloce.",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "Aggiorna i timer di respawn quando la stima appresa è almeno il 5% più veloce del timer attuale.",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "Cancella i campioni di respawn appresi e i conteggi dei punti vuoti per tutte le risorse. Le impostazioni attuali dei timer non cambiano.",
    ["Changing the interface language reloads the UI."] = "Cambiare la lingua dell'interfaccia ricarica la UI.",
    ["Frame skin:"] = "Tema finestra:",
    ["Font:"] = "Carattere:",
    ["All enabled resources"] = "Tutte le risorse abilitate",
    ["Ready alerts enabled for this resource"] = "Avvisi di pronto attivi per questa risorsa",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "Se attivo, passare sul nome di una risorsa mostra tutti i dettagli dell'oggetto. Disattiva per mostrare solo nome e abilità di raccolta richiesta.",
    ["Debug report"] = "Rapporto di debug",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "Clicca nel testo, premi Ctrl+A, poi Ctrl+C, e incollalo nel tuo rapporto di bug.",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (finestra)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (totali bottino per zona)   /gt yield current  (solo zona attuale)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (HUD minimappa, /gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (riduce la finestra a una barra in alto, o la ripristina)   /gt dock  (la barra spinge giù i riquadri del gioco: on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (condividi i tuoi punti con un amico)   /gt report  (rapporto di debug)",
    ["Random colour"] = "Colore casuale",
    ["Copy debug report"] = "Copia rapporto di debug",
    ["Export my spots"] = "Esporta i miei punti",
    ["Other items: %d  (%d types)"] = "Altri oggetti: %d  (%d tipi)",
    ["  +%d more item types"] = "  +%d tipi di oggetti aggiuntivi",
    ["Checked items listed; Value counts all loot"] = "Sono elencati gli oggetti selezionati; il valore include tutto il bottino",
}

-- Translation review: texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.itIT
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "Tempo di avviso")
    set("All default", "Tutto predefinito")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "Tutte le erbe e i minerali: abilità richiesta, zone migliori e apri una zona sulla mappa. Clicca di nuovo per tornare.")
    set("Always show", "Mostra sempre")
    set("Applies after /reload", "Si applica dopo /reload")
    set("Arrow, performance, compact map and hover", "Freccia, prestazioni, mappa compatta e passaggio del mouse")
    set("Auto-fit zoom", "Zoom automatico")
    set("Auto-fit zoom to the nearest ready node", "Zoom automatico sul nodo pronto più vicino")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Zoom automatico sul nodo pronto più vicino sulla mappa Eagle")
    set("Bag items: this zone only", "Oggetti nella borsa: solo questa zona")
    set("Best zones (click to open the map)", "Zone migliori (clicca per aprire la mappa)")
    set("Change HUD behaviour.", "Cambia il comportamento dell'HUD.")
    set("Chips per line: %d", "Chip per riga: %d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "Scegli i tipi di risorsa con punti noti nella zona attuale. L'elenco si aggiorna quando cambi zona.")
    set("Clear timers and alerts when I change zone", "Cancella timer e avvisi quando cambio zona")
    set("Click a herb or ore for its best zones.", "Clicca su un'erba o un minerale per le sue zone migliori.")
    set("Click again to reset", "Clicca di nuovo per reimpostare")
    set("Click: next page", "Clic: pagina successiva")
    set("Close the card after a click on a chip", "Chiudi la scheda dopo un clic su un chip")
    set("Competition detector", "Rilevatore di concorrenza")
    set("Competition warning OFF", "Avviso di concorrenza DISATTIVATO")
    set("Competition warning ON", "Avviso di concorrenza ATTIVATO")
    set("Drag to move, mouse wheel to resize", "Trascina per spostare, rotella del mouse per ridimensionare")
    set("Drag to move, right-click to reset", "Trascina per spostare, clic destro per reimpostare")
    set("Distance scale (yards) on the Eagle map", "Scala di distanza (yard) sulla mappa Eagle")
    set("Eagle map rotates with the camera", "La mappa Eagle ruota con la telecamera")
    set("Eagle map size", "Dimensione della mappa Eagle")
    set("Eagle map zoom", "Zoom della mappa Eagle")
    set("Export and import your spots as text", "Esporta e importa i tuoi punti come testo")
    set("Fade when idle", "Dissolvenza in inattività")
    set("Farm next", "Raccogli dopo")
    set("Farm this", "Raccogli questo")
    set("Friend and guild online alerts", "Avvisi di amici e gilda online")
    set("Friend/Guild Notifier (Settings > Look)", "Notifiche Amici/Gilda (Impostazioni > Aspetto)")
    set("Game default", "Predefinito del gioco")
    set("Goals (on the minimized bar)", "Obiettivi (sulla barra ridotta)")
    set("Graphics quality", "Qualità grafica")
    set("Hide names on screen", "Nascondi i nomi sullo schermo")
    set("Hover tooltips on the Eagle map", "Suggerimenti al passaggio del mouse sulla mappa Eagle")
    set("Hover tooltips on the HUD map", "Suggerimenti al passaggio del mouse sulla mappa HUD")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "Quanto tempo senza cambiamenti sulla barra prima della dissolvenza. Usato solo con «Dissolvenza in inattività».")
    set("Idle time: %s", "Tempo di inattività: %s")
    set("Inventory and session summary", "Riepilogo dell'inventario e della sessione")
    set("Item icon on chips", "Icona oggetto sui chip")
    set("Item tooltip", "Suggerimento oggetto")
    set("Items looted", "Oggetti raccolti")
    set("Keep window visible", "Mantieni la finestra visibile")
    set("Layer 1", "Livello 1")
    set("Leave now", "Esci ora")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "Clic sinistro: suono successivo. Clic destro: suono precedente. Ogni clic riproduce il suono.")
    set("Likely ready", "Probabilmente pronto")
    set("Look preset", "Preset di aspetto")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "Unisci i punti vicini della stessa risorsa in un unico segnaposto sulla mappa e mostra la dimensione del gruppo.")
    set("Minimize settings (right-click the - button in the main window)", "Impostazioni di riduzione (clic destro sul pulsante - nella finestra principale)")
    set("Mob and NPC tooltip hides after a delay", "Il suggerimento di mob e PNG scompare dopo un ritardo")
    set("Mobs killed", "Mob uccisi")
    set("Move soft-target indicator", "Sposta l'indicatore di bersaglio morbido")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "Silenzia o riattiva il suono di ping e la voce Amici / Gilda")
    set("N ready", "N pronti")
    set("Name is online", "Il nome è online")
    set("Nodes per group", "Nodi per gruppo")
    set("Nothing new or changed since the mark.", "Niente di nuovo o modificato dal segnalibro.")
    set("Notifications and sounds", "Notifiche e suoni")
    set("Open map", "Apri mappa")
    set("Open or close the friends' health window.", "Apri o chiudi la finestra della salute degli amici.")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "Apri le impostazioni di GTMouse: visuale con il mouse, sensibilità e aiuti del cursore.")
    set("Page %d of %d", "Pagina %d di %d")
    set("Player arrow", "Freccia del giocatore")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "Riproduce un suono quando ricevi un sussurro. Il suono si sceglie in Aspetto")
    set("Pop-up and sound when someone signs on or off", "Finestra e suono quando qualcuno entra o esce")
    set("Pulse ready nodes", "Fai pulsare i nodi pronti")
    set("Ready nodes only", "Solo nodi pronti")
    set("Ready-node markers", "Segnalini dei nodi pronti")
    set("Repeat every", "Ripeti ogni")
    set("Reset position", "Reimposta posizione")
    set("Reset this tab", "Reimposta questa scheda")
    set("Route skill-ups", "Percorso di avanzamento abilità")
    set("Ring segments", "Segmenti dell'anello")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "La linea del percorso è disattivata. Attiva Navigazione > Percorso > Disegna percorso sulla mappa.")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "Percorso solo verso luoghi con almeno sei raccolte osservate. I luoghi importati non visitati non sono verificati.")
    set("Show circles for all tracked items", "Mostra cerchi per tutti gli oggetti tracciati")
    set("Show each item's icon in its map pin label.", "Mostra l'icona di ogni oggetto nell'etichetta del segnaposto.")
    set("Show item icons on pins", "Mostra icone degli oggetti sui segnaposto")
    set("Show my arrow on the map", "Mostra la mia freccia sulla mappa")
    set("Show or hide all ready-node circles on the HUD map.", "Mostra o nascondi tutti i cerchi dei nodi pronti sulla mappa HUD.")
    set("Show or hide the main window", "Mostra o nascondi la finestra principale")
    set("Show ready-node circles", "Mostra cerchi dei nodi pronti")
    set("Shows a map during Eagle Eye and similar spells", "Mostra una mappa durante Occhio d'aquila e incantesimi simili")
    set("Size: %s", "Dimensione: %s")
    set("Skill-up colours:", "Colori di avanzamento abilità:")
    set("Slash commands", "Comandi slash")
    set("Smart nearby clusters", "Gruppi vicini intelligenti")
    set("Soft-target indicator", "Indicatore di bersaglio morbido")
    set("Sort by urgency", "Ordina per urgenza")
    set("Summary frame opacity: %s", "Opacità del riquadro riepilogo: %s")
    set("Switch to the Groups frame", "Passa al riquadro dei gruppi")
    set("Switch to the normal bar", "Passa alla barra normale")
    set("The main window", "La finestra principale")
    set("There is no loot", "Nessun bottino")
    set("There is no loot.", "Nessun bottino.")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "Segui l'abilità Erboristeria o Minatura, trova le zone note e sfoglia la guida di erbe / minerali.")
    set("Tracking button on HUD", "Pulsante di tracciamento sull'HUD")
    set("Tracking button size", "Dimensione del pulsante di tracciamento")
    set("Turn it on / off", "Attiva / disattiva")
    set("Unit tooltip timer", "Timer del suggerimento dell'unità")
    set("Use confirmed locations only", "Usa solo luoghi confermati")
    set("Welcome to GatherTimes", "Benvenuto in GatherTimes")
    set("What's new", "Novità")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "Quando cambi zona, o entri in una città, un paese o una locanda, tutti i timer e i suoni/avvisi di pronto in sospeso vengono cancellati. I tempi appresi vengono mantenuti. Disattivato di default.")
    set("Whisper sound", "Suono dei sussurri")
    set("Your arrow (body position) on the Eagle map", "La tua freccia (posizione del corpo) sulla mappa Eagle")
    set("Zone level %d-%d", "Livello zona %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "Quale tasto fa usare il mouse alla mappa HUD per i suggerimenti. Clicca per scorrere: auto, ctrl, shift, always.")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "Attivo: nella scheda Gruppi (pulsante G), un clic sinistro su un chip chiude la scheda e mostra la barra normale. Disattivo: la scheda resta aperta.")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "Attivo: la barra ridotta sfuma quando nessun gruppo cambia stato (pronto, in attesa, inattivo) per il tempo indicato sotto. Un cambiamento sulla barra o il mouse sopra la riporta visibile.")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "Attivo: un suono viene riprodotto quando un ping di casa o del mondo mostrato diventa rosso (500 ms o più), poi si ripete dopo il tempo indicato sotto.")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "Attivo: quando vengono mostrati più oggetti, ogni chip inizia con l'icona dell'oggetto, es. [icona] G1. Disattivo: i chip mostrano solo Gx.")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "Attivo: i nodi pronti ricevono un anello che cresce e sfuma nel colore dell'oggetto. Disattivo: un piccolo cerchio fisso.")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "Attivo: mostra i cerchi dei nodi pronti per ogni erba e minerale attivo, anche quando la finestra principale è filtrata sugli oggetti scelti. Disattivo: segue la selezione attuale.")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "Attivo: la tua freccia resta al centro della mappa Eagle, così vedi dove si trova il corpo e in quale direzione guarda mentre l'aquila esplora. Nodi e anelli sono misurati da questo punto.")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "Quanto è opaco lo sfondo del riquadro riepilogo XP (pulsante XP attivo, poi pulsante G). Abbassalo per vedere il gioco attraverso. Il testo resta completamente leggibile.")
    set("Reset", "Reimposta")
    set("Popup", "Popup")
    set("Pet", "Famiglio")
    set("pet", "famiglio")
    set("Ring 1", "Anello 1")
    set("Ring 2", "Anello 2")
end
