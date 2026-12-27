-- deDE.lua : Deutsch
-- Key = the English text used in the code, value = the German text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Texts that sit on buttons / tabs / table headers are kept SHORT on purpose (the buttons are only ~54 px wide);
-- anything that is still too wide is shrunk automatically by GT.FitText (UI/Style.lua).
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.deDE = {
    -- ===== main window / buttons =====
    ["Timers"] = "Timer",
    ["Nodes"] = "Punkte",
    ["Nav"] = "Nav",
    ["Timing"] = "Zeiten",
    ["Settings"] = "Optionen",
    ["Help"] = "Hilfe",
    ["Minimap HUD"] = "Minimap-HUD",
    ["How to use GatherTimes"] = "GatherTimes verwenden",
    ["All checked"] = "Alle markierten",
    ["Click again!"] = "Nochmal klicken!",

    -- ===== main table =====
    ["Group"] = "Gruppe",
    ["Status"] = "Status",
    ["Timer"] = "Timer",
    ["Idle"] = "Inaktiv",
    ["Ready"] = "Bereit",
    ["Waiting"] = "Warten",
    ["up"] = "bereit",
    ["%d items, %d groups, %d spots"] = "%d Obj., %d Grp., %d Stellen",
    ["%d groups, %d spots"] = "%d Grp., %d Stellen",
    ["No %s spots learned in this zone yet."] = "Noch keine %s-Stellen in dieser Zone.",
    ["No spots learned in this zone yet - gather something."] = "Noch keine Stellen hier - sammle etwas.",
    ["scroll for more"] = "scrollen für mehr",
    ["In bags: |cffffd100%d|r"] = "In Taschen: |cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   Bank: |cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "BEREIT",
    ["%d yd"] = "%d yd",
    ["Next: nothing in range"] = "Nächster: nichts in Reichweite",
    ["Next: %s%s - %s - %d yd"] = "Nächster: %s%s - %s - %d yd",
    ["Left-click: TomTom waypoint"] = "Linksklick: TomTom-Wegpunkt",
    ["Grp"] = "Grp",
    ["Node"] = "Punkt",
    ["Time"] = "Zeit",
    ["No active timers - go gather something"] = "Keine Timer - sammle etwas",
    ["Clear waypoint"] = "Wegpunkt löschen",
    ["Reset session"] = "Sitzung reset",
    ["Waypoint cleared."] = "Wegpunkt gelöscht.",
    ["Session: %dh %02dm"] = "Sitzung: %dh %02dm",
    ["%s: %d  (%.0f/hr)"] = "%s: %d  (%.0f/Std)",
    ["Total: %d  (%.0f/hr)"] = "Gesamt: %d  (%.0f/Std)",
    ["LOW HEALTH %d%%"] = "WENIG LEBEN %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "Standard",
    ["Raid Warning"] = "Raidwarnung",
    ["Raid W"] = "Raid",
    ["Ready Check"] = "Bereitschaft",
    ["Ready C"] = "Bereit",
    ["Alarm"] = "Alarm",
    ["Level Up"] = "Stufe",
    ["Map Ping"] = "Ping",
    ["None"] = "Kein",
    ["Left / right click to change colour"] = "Links-/Rechtsklick: Farbe ändern",
    ["All"] = "Alle",
    ["Herbs"] = "Kräuter",
    ["Ore"] = "Erz",
    ["Ores"] = "Erze",
    ["All nodes"] = "Alle",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "Wähle oben Kräuter oder Erz, um die Gruppen einzustellen.",
    ["On"] = "An",
    ["Min"] = "Min",
    ["Col"] = "Far",
    ["Sound"] = "Ton",
    ["all zones"] = "alle",
    ["all zones (no data here yet)"] = "alle (hier noch keine Daten)",
    ["this zone"] = "hier",
    ["This zone only"] = "Nur diese Zone",
    ["List all"] = "Alle zeigen",
    ["Nodes per group: %s"] = "Punkte/Gruppe: %s",
    ["Nodes up per group (at least): %s"] = "Bereit/Gruppe (min.): %s",
    ["Item tooltip on hover"] = "Item-Tooltip beim Überfahren",
    ["Select All"] = "Alle wählen",
    ["Select None"] = "Keine wählen",
    ["Reset"] = "Reset",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "%d Punkt(e) zurückgesetzt: Zeit, Farbe, Ton = Standard.",

    -- ===== Nav panel =====
    ["Route"] = "Route",
    ["Markers"] = "Marker",
    ["Arrow"] = "Pfeil",
    ["Only include ready nodes"] = "Nur bereite Punkte",
    ["Draw route on map"] = "Route auf Karte zeichnen",
    ["Max route nodes: %s"] = "Max. Punkte: %s",
    ["Time window: %s sec"] = "Zeitfenster: %s Sek.",
    ["Build route"] = "Route planen",
    ["Next step"] = "Nächster",
    ["Clear route"] = "Löschen",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "Wähle eine Ressource oder alle aktivierten. Erstellt eine Route durch aktive Timer. Auto-Pfeil benötigt TomTom.",
    ["Show spawn pins on map and minimap"] = "Marker auf Karte und Minimap",
    ["Show group labels (G1, G2...)"] = "Gruppennamen zeigen (G1, G2...)",
    ["Refresh pins"] = "Marker aktual.",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "Marker zeigen gemerkte Stellen. Die G-Nummer entspricht der Timer-Liste.",
    ["Use TomTom integration"] = "TomTom verwenden",
    ["Auto-set waypoint to nearest node"] = "Wegpunkt auto zum nächsten",
    ["Arrow distance threshold: %s yd"] = "Pfeil-Distanz: %s yd",
    ["Waypoint to nearest"] = "Zum nächsten",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "Benötigt TomTom. Zeigt auf den nächsten aktiven Punkt in Reichweite und folgt der Route.",
    ["Route:"] = "Route:",
    ["No node in range."] = "Kein Punkt in Reichweite.",
    ["TomTom waypoint set to %s (%d yd)"] = "TomTom-Wegpunkt gesetzt auf %s (%d yd)",
    ["Map / minimap pins refreshed."] = "Karten-/Minimap-Marker aktualisiert.",
    ["No route planned"] = "Keine Route",
    ["Step %d/%d, %.0f yd total"] = "Schritt %d/%d, %.0f yd",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "Routenplaner: mindestens 2 Punkte nötig. Gefunden: %d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "Route geplant: %d Punkte, Gesamtstrecke %.0f yd",
    ["Route step %d/%d: %s (%d yd)"] = "Routenschritt %d/%d: %s (%d yd)",
    ["No route planned. Use Nav > Build route"] = "Keine Route geplant. Nutze Nav > Route planen",
    ["Route complete! Use Nav > Build route for a new route."] = "Route fertig! Nutze Nav > Route planen für eine neue.",
    ["Route cleared."] = "Route gelöscht.",
    ["TomTom is not installed, or the TomTom option is off."] = "TomTom ist nicht installiert oder die TomTom-Option ist aus.",
    ["unchecked"] = "ungeprüft",

    -- ===== Timing panel =====
    ["Now"] = "Jetzt",
    ["Learned (n)"] = "Gelernt (n)",
    ["Taken"] = "Leer",
    ["%.1f min"] = "%.1f Min.",
    ["One shared timer per group"] = "Ein Timer pro Gruppe",
    ["Detect empty nodes (taken by someone)"] = "Leere Punkte erkennen (genommen)",
    ["Use game messages (\"someone is using that\")"] = "Spielmeldungen nutzen (\"wird benutzt\")",
    ["Auto-adjust learned times"] = "Gelernte Zeiten automatisch anpassen",
    ["Learned times:"] = "Gelernte Zeiten:",
    ["Per item"] = "Pro Item",
    ["Per zone"] = "Pro Zone",
    ["Apply all faster"] = "Alle schnelleren",
    ["%d respawn time(s) updated."] = "%d Respawn-Zeit(en) aktualisiert.",
    ["Learned timing data cleared."] = "Gelernte Zeitdaten gelöscht.",

    -- ===== Settings panel =====
    ["General"] = "Allgemein",
    ["Display"] = "Anzeige",
    ["Tools"] = "Tools",
    ["Alerts"] = "Alarme",
    ["World map"] = "Weltkarte",
    ["On-screen alert when ready"] = "Bildschirm-Alarm wenn bereit",
    ["Alert range: %s"] = "Alarm-Reichweite: %s",
    ["any distance"] = "unbegrenzt",
    ["off"] = "aus",
    ["Low health warning (Hardcore)"] = "Warnung bei wenig Leben (Hardcore)",
    ["Warn below: %s"] = "Warnen unter: %s",
    ["Node offset while gathering: %s"] = "Punkt-Versatz beim Sammeln: %s",
    ["Ready status lasts: %s"] = "Status Bereit dauert: %s",
    ["%d sec"] = "%d Sek.",
    ["%d min"] = "%d Min.",
    ["%d min %d sec"] = "%d Min. %d Sek.",
    ["Right-click a spot: group menu"] = "Rechtsklick auf Stelle: Gruppenmenü",
    ["Test alert"] = "Alarm testen",
    ["Reset timers"] = "Timer reset",
    ["Timer data wiped (your settings are kept)."] = "Timerdaten gelöscht (Einstellungen bleiben).",
    ["Map text size (all nodes, minimap + world map): %s"] = "Kartentext-Größe (Minimap + Weltkarte): %s",
    ["Window size: %s"] = "Fenstergröße: %s",
    ["See-through while moving"] = "Durchsichtig in Bewegung",
    ["Window visibility while moving: %s"] = "Fenster-Sichtbarkeit in Bewegung: %s",
    ["Keep windows visible"] = "Fenster sichtbar halten",
    ["Alert when chat announces maintenance"] = "Alarm bei Wartungsankündigung",
    ["Maintenance flash colour: %s"] = "Wartungs-Blitzfarbe: %s",
    ["Alert time: %s"] = "Alarmdauer: %s",
    ["Red"] = "Rot",
    ["Blue"] = "Blau",
    ["Green"] = "Grün",
    ["Yellow"] = "Gelb",
    ["Magenta"] = "Magenta",
    ["Cyan"] = "Cyan",
    ["Orange"] = "Orange",
    ["Language:"] = "Sprache:",
    ["Import is already running."] = "Der Import läuft bereits.",
    ["Import started... (this runs in the background, the game stays usable)"] = "Import gestartet... (läuft im Hintergrund, das Spiel bleibt benutzbar)",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "Bibliothek %s wurde nach GatherTimes geladen. Tippe /reload, damit Entfernungen und Kartenmarkierungen funktionieren.",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "Fehlende Bibliothek: %s. Ohne sie funktionieren Entfernungen, Routenvorschläge, \"Jetzt los\"-Warnungen und Kartenmarkierungen nicht. Installiere das Addon HereBeDragons (oder ein Addon, das es enthält) und tippe /reload.",
    ["ERROR in %s (details: Settings > Tools)"] = "FEHLER in %s (Details: Einstellungen > Tools)",
    ["HUD module not loaded"] = "HUD-Modul nicht geladen",
    ["Loot debug ON"] = "Beute-Debug AN",
    ["Loot debug OFF"] = "Beute-Debug AUS",
    ["Left-click"] = "Linksklick",
    ["Right-click"] = "Rechtsklick",
    ["Toggle the HUD"] = "HUD umschalten",
    ["HUD settings"] = "HUD-Einstellungen",
    ["HUD is on"] = "HUD ist an",
    ["HUD is off"] = "HUD ist aus",
    ["Open / close the guide"] = "Anleitung öffnen / schließen",
    ["Import GatherMate2"] = "GatherMate2 import.",
    ["Clear learned spawns"] = "Stellen löschen",
    ["Learned spawn points cleared."] = "Gelernte Spawnpunkte gelöscht.",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "Fehlerlog (Klick, Strg+A, Strg+C)",
    ["(no errors)"] = "(keine Fehler)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (%d-mal geladen)",
    ["Map pins: %s   Distance lib: %s"] = "Marker: %s   Distanz-Lib: %s",
    ["MISSING"] = "FEHLT",
    ["found"] = "gefunden",
    ["not found"] = "nicht gefunden",
    ["Spawn points: %d (%d imported)"] = "Spawnpunkte: %d (%d importiert)",
    ["Timers: %d running, %d ready"] = "Timer: %d aktiv, %d bereit",
    ["This zone:"] = "Diese Zone:",
    ["unknown"] = "unbekannt",
    ["  %s: %d spots, %d groups"] = "  %s: %d Stellen, %d Grp.",
    ["  ... and %d more"] = "  ... und %d weitere",
    ["  no learned spots here yet"] = "  hier noch keine Stellen",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "Jetzt los: %s%s bereit in %d:%02d",
    ["%s%s - spot nearby"] = "%s%s - Stelle in der Nähe",
    ["SERVER MAINTENANCE"] = "SERVERWARTUNG",

    -- ===== item tooltip =====
    ["Item ID"] = "Item-ID",
    ["Icon ID"] = "Icon-ID",
    ["Stack size"] = "Stapelgröße",
    ["In bags"] = "In Taschen",
    ["In bank"] = "In der Bank",
    ["Vendor price"] = "Händlerpreis",
    ["Auction price"] = "AH-Preis",
    ["Auction"] = "AH",
    ["Gathering"] = "Sammeln",
    ["Skill-ups"] = "Skill-Ups",
    ["Your skill"] = "Dein Skill",
    ["Respawn"] = "Wiedererscheinung",
    ["Spots known"] = "Bekannte Stellen",
    ["Gathered this session"] = "Gesammelt (Sitzung)",
    ["loading..."] = "lädt...",
    ["none"] = "keine",
    ["no price addon"] = "kein Preis-Addon",
    ["not learned"] = "nicht gelernt",
    ["learned"] = "gelernt",
    ["%d  (%d here, %d groups)"] = "%d  (%d hier, %d Gruppen)",
    ["Alchemy"] = "Alchemie",
    ["Smelts into"] = "Schmilzt zu",
    ["  +%d more"] = "  +%d weitere",
    ["Mining"] = "Bergbau",
    ["Herbalism"] = "Kräuterkunde",
    ["red"] = "rot",
    ["orange"] = "orange",
    ["yellow"] = "gelb",
    ["green"] = "grün",
    ["grey"] = "grau",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "%s Respawn-Zeit auf %.1f Min. aktualisiert (gelernt).",
    ["%s: someone else took the node here - timer started."] = "%s: Jemand anders hat den Punkt genommen - Timer gestartet.",
    ["%s spot looks empty - estimated timer started (~)."] = "%s-Stelle wirkt leer - geschätzter Timer gestartet (~).",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d: %d/%d Stellen geprüft, noch kein Punkt.",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d: %d Punkte waren gleichzeitig bereit - diese Gruppe verfolgt jetzt %d Timer.",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2 ist nicht geladen. Installiere und aktiviere zuerst GatherMate2 (Classic) und GatherMate2_Data.",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "Keine GatherMate2-Daten gefunden. Installiere GatherMate2_Data, öffne /gathermate, gehe zu Import und importiere die Kräuter- und Bergbaudaten.",
    ["no map here"] = "hier keine Karte",
    ["%s: %d added, %d already known"] = "%s: %d hinzugefügt, %d bereits bekannt",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "Keine passenden Punkte gefunden. Stelle sicher, dass die Daten in /gathermate importiert sind.",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "Keine passenden Punkte für diese Zone gefunden. Stelle sicher, dass die Daten in /gathermate importiert sind.",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "Import fertig: %d neue Spawnpunkte, %d deiner alten Stellen auf exakte Positionen zusammengeführt.",
    ["This spot is empty"] = "Diese Stelle ist leer",
    ["Group taken by someone"] = "Gruppe von jemandem genommen",
    ["Move this spot to group:"] = "Stelle verschieben in Gruppe:",
    ["New"] = "Neu",
    ["This group already has a running timer."] = "Diese Gruppe hat schon einen laufenden Timer.",
    ["No learned spot here to edit."] = "Hier keine gelernte Stelle zum Bearbeiten.",
    ["%s spot moved from G%s to G%d."] = "%s-Stelle von G%s nach G%d verschoben.",
    ["no active timers"] = "keine aktiven Timer",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "Karte",
    ["Overlay"] = "Ringe",
    ["Track"] = "Suche",
    ["Options"] = "Optionen",
    ["Profile"] = "Profil",
    ["Minimap"] = "Minikarte",
    ["Keybinding"] = "Taste",
    ["Rings"] = "Ringe",
    ["Compass"] = "Kompass",
    ["While the HUD is on"] = "HUD an",
    ["While the HUD is off"] = "HUD aus",
    ["Behaviour"] = "Verhalten",
    ["Minimap addons"] = "Minimap-Addons",
    ["Diagnostics (chat output)"] = "Diagnose (Chat)",
    ["Profiles"] = "Profile",
    ["HUD size: %s"] = "HUD-Größe: %s",
    ["Map opacity: %s"] = "Kartendeckkraft: %s",
    ["Minimap zoom: %s"] = "Minimap-Zoom: %s",
    ["Offset X: %s"] = "Versatz X: %s",
    ["Offset Y: %s"] = "Versatz Y: %s",
    ["Ring radius: %s"] = "Ringradius: %s",
    ["Second ring: %s"] = "Zweiter Ring: %s",
    ["Ring thickness: %s"] = "Ringdicke: %s",
    ["Ring smoothness: %s"] = "Ringglättung: %s",
    ["Button size: %s"] = "Buttongröße: %s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "Klicke ein Profil zum Wählen oder tippe einen neuen Namen (ein neues Profil kopiert das aktuelle). Das aktive Profil und „Default“ können nicht gelöscht werden. Profile gelten für alle Charaktere; jeder Charakter merkt sich sein eigenes.",
    ["Ring colour..."] = "Farbe...",
    ["Ring colour"] = "Ringfarbe",
    ["Ring 1"] = "Ring 1",
    ["Ring 2"] = "Ring 2",
    ["Clear"] = "Leeren",
    ["Auto"] = "Auto",
    ["HUD button"] = "HUD-Button",
    ["Blizzard"] = "Blizzard",
    ["Info"] = "Info",
    ["Frames"] = "Frames",
    ["Switch / new"] = "Wechseln",
    ["Delete profile"] = "Profil löschen",
    ["Reset profile"] = "Profil reset",
    ["OK"] = "OK",
    ["Cancel"] = "Abbr.",
    ["Red: %s"] = "Rot: %s",
    ["Green: %s"] = "Grün: %s",
    ["Blue: %s"] = "Blau: %s",
    ["Opacity: %s"] = "Deckkraft: %s",
    ["Compass letters (N E S W)"] = "Kompassbuchstaben (N O S W)",
    ["Heading readout"] = "Kursanzeige",
    ["Ready-first gathering readout"] = "Bereit zuerst: Sammelanzeige",
    ["Show tracking button"] = "Suchen-Button zeigen",
    ["Rotate map with player"] = "Karte mit Spieler drehen",
    ["Show player arrow"] = "Spielerpfeil zeigen",
    ["Hide HUD while mounted"] = "HUD beim Reiten ausblenden",
    ["Auto-enable with gathering tracking"] = "Auto-An mit Sammelsuche",
    ["Hide minimap addon skins / buttons"] = "Minimap-Addon-Skins ausblenden",
    ["Deep scan for other minimap addons"] = "Tiefensuche nach Minimap-Addons",
    ["Debug messages"] = "Debug-Meldungen",
    ["Not bound"] = "Nicht belegt",
    ["Press a key...  (Esc = cancel)"] = "Taste drücken... (Esc = Abbr.)",
    ["Cannot change key bindings in combat."] = "Tastenbelegung im Kampf nicht änderbar.",
    ["Key %s was bound to another action; it now toggles the HUD."] = "Taste %s war anders belegt; sie schaltet jetzt das HUD um.",
    ["That key cannot be bound."] = "Diese Taste kann nicht belegt werden.",
    ["Detected: %s"] = "Erkannt: %s",
    ["Current profile: |cffffff00%s|r"] = "Aktuelles Profil: |cffffff00%s|r",
    ["Created and switched to profile %s"] = "Profil %s erstellt und aktiviert",
    ["Switched to profile %s"] = "Profil %s aktiviert",
    ["Select the profile to delete first."] = "Wähle zuerst das Profil zum Löschen.",
    ["Deleted profile %s"] = "Profil %s gelöscht",
    ["Cannot delete: %s"] = "Löschen nicht möglich: %s",
    ["The settings panel is unavailable (it failed to build)."] = "Optionsfenster nicht verfügbar (Aufbau fehlgeschlagen).",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "Profil: |cffffff00%s|r. Verfügbar: %s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <Name> wechselt (neuer Name kopiert das aktuelle Profil); /gthud profile delete <Name>",
    ["Usage: /gthud profile delete <name>"] = "Nutzung: /gthud profile delete <Name>",
    ["Click to choose tracking - drag to move"] = "Klick: Suche wählen - Ziehen: verschieben",
    ["Click to choose tracking"] = "Klick: Suche wählen",
    ["Random Name"] = "Zufälliger Name",
    ["Disguise names"] = "Namen verbergen",
    ["Fake player name"] = "Falscher Spielername",
    ["Fake pet name"] = "Falscher Begleitername",
    ["Randomize Names"] = "Namen würfeln",
    ["Apply"] = "Übernehmen",
    ["Open / close Random Name"] = "Zufälliger Name öffnen / schließen",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "Noch keine Ertragsdaten für Zonen. Sammle zuerst ein paar Punkte.",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "Zonenerträge: %d von %d Zonen (nach erfassten Sammlungen sortiert)",
    ["Value: %s  (%s/hr)"] = "Wert: %s  (%s/Std.)",
    ["%d item type(s) without a price, not in Value"] = "%d Gegenstandsart(en) ohne Preis, nicht im Wert enthalten",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "Noch nichts gezählt. Plündere ein Kraut oder Erz und gib dann /gt debug ein, um zu sehen, was das AddOn erkennt.",
    ["Spot note"] = "Notiz zum Punkt",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "Das Punktelimit (%d) wurde erreicht: %d ältere importierte Punkte, die du nie besucht hast, wurden entfernt.",
    ["Import spots"] = "Punkte importieren",
    ["Left-click to open or close"] = "Linksklick zum Öffnen oder Schließen",
    ["Configure GatherTimes"] = "GatherTimes konfigurieren",
    ["Open / close Settings"] = "Einstellungen öffnen / schließen",
    ["Minimize"] = "Minimieren",
    ["Shrink to a small info bar"] = "Auf eine kleine Infoleiste verkleinern",
    ["+%d more"] = "+%d weitere",
    ["Restore"] = "Wiederherstellen",
    ["Minimized"] = "Minimiert",
    ["Session summary"] = "Sitzungsübersicht",
    ["Select all"] = "Alles markieren",
    ["Ctrl+C copies"] = "Strg+C kopiert",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "Minuten. Stichproben: orange <5, gelb 5-9, grün 10+. Grüne gelernte Zeit = schneller.",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "Respawn-Timer von Ressourcen aktualisieren, wenn die gelernte Schätzung mindestens 5 % schneller ist als der aktuelle Timer.",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "Gelernte Respawn-Stichproben und Leer-Zähler aller Ressourcen löschen. Deine aktuellen Timer-Einstellungen ändern sich nicht.",
    ["Changing the interface language reloads the UI."] = "Beim Ändern der Oberflächensprache wird die UI neu geladen.",
    ["Frame skin:"] = "Fensterdesign:",
    ["Font:"] = "Schrift:",
    ["All enabled resources"] = "Alle aktivierten Ressourcen",
    ["Ready alerts enabled for this resource"] = "Bereit-Warnungen für diese Ressource aktiv",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "Wenn aktiviert, zeigt das Überfahren eines Ressourcennamens alle Gegenstandsdetails. Deaktiviere es, um nur Name und nötige Sammelfertigkeit zu zeigen.",
    ["Debug report"] = "Debug-Bericht",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "Klicke in den Text, drücke Strg+A, dann Strg+C und füge ihn in deinen Fehlerbericht ein.",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (Fenster)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (Zonen-Beute gesamt)   /gt yield current  (nur aktuelle Zone)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (Minimap-HUD, /gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (Fenster zu einer oberen Leiste verkleinern oder zurückholen)   /gt dock  (Leiste schiebt die Spielfenster nach unten: on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (eigene Punkte mit einem Freund teilen)   /gt report  (Debug-Bericht)",
    ["Random colour"] = "Zufallsfarbe",
    ["Copy debug report"] = "Debug-Bericht kopieren",
    ["Export my spots"] = "Meine Punkte exportieren",
    ["Other items: %d  (%d types)"] = "Weitere Gegenstände: %d  (%d Typen)",
    ["  +%d more item types"] = "  +%d weitere Gegenstandstypen",
    ["Checked items listed; Value counts all loot"] = "Angezeigt werden markierte Gegenstände; der Wert zählt die gesamte Beute",
}

-- Translation review (3rd batch): texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.deDE
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "Alarmzeit")
    set("All default", "Alles Standard")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "Alle Kräuter und Erze: benötigte Fertigkeit, beste Zonen, und eine Zone auf der Karte öffnen. Erneut klicken zum Zurückkehren.")
    set("Always show", "Immer anzeigen")
    set("Applies after /reload", "Gilt nach /reload")
    set("Arrow, performance, compact map and hover", "Pfeil, Leistung, kompakte Karte und Hover")
    set("Auto-fit zoom", "Automatischer Zoom")
    set("Auto-fit zoom to the nearest ready node", "Automatisch auf den nächsten bereiten Knoten zoomen")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Automatisch auf den nächsten bereiten Knoten auf der Eagle-Karte zoomen")
    set("Bag items: this zone only", "Taschengegenstände: nur diese Zone")
    set("Best zones (click to open the map)", "Beste Zonen (klicken, um die Karte zu öffnen)")
    set("Change HUD behaviour.", "HUD-Verhalten ändern.")
    set("Chips per line: %d", "Chips pro Zeile: %d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "Wähle Ressourcentypen mit bekannten Fundorten in der aktuellen Zone. Die Liste aktualisiert sich beim Zonenwechsel.")
    set("Clear timers and alerts when I change zone", "Timer und Warnungen beim Zonenwechsel löschen")
    set("Click a herb or ore for its best zones.", "Klicke auf ein Kraut oder Erz für seine besten Zonen.")
    set("Click again to reset", "Erneut klicken zum Zurücksetzen")
    set("Click: next page", "Klick: nächste Seite")
    set("Close the card after a click on a chip", "Karte nach Klick auf einen Chip schließen")
    set("Competition detector", "Konkurrenz-Erkennung")
    set("Competition warning OFF", "Konkurrenzwarnung AUS")
    set("Competition warning ON", "Konkurrenzwarnung AN")
    set("Drag to move, mouse wheel to resize", "Ziehen zum Verschieben, Mausrad zum Skalieren")
    set("Drag to move, right-click to reset", "Ziehen zum Verschieben, Rechtsklick zum Zurücksetzen")
    set("Distance scale (yards) on the Eagle map", "Entfernungsskala (Yards) auf der Eagle-Karte")
    set("Eagle map rotates with the camera", "Eagle-Karte dreht sich mit der Kamera")
    set("Eagle map size", "Größe der Eagle-Karte")
    set("Eagle map zoom", "Zoom der Eagle-Karte")
    set("Export and import your spots as text", "Deine Punkte als Text exportieren und importieren")
    set("Fade when idle", "Bei Inaktivität ausblenden")
    set("Farm next", "Als Nächstes farmen")
    set("Farm this", "Dies farmen")
    set("Friend and guild online alerts", "Warnungen für Freunde und Gilde online")
    set("Friend/Guild Notifier (Settings > Look)", "Freunde/Gilde-Benachrichtigung (Einstellungen > Aussehen)")
    set("Game default", "Spiel-Standard")
    set("Goals (on the minimized bar)", "Ziele (in der minimierten Leiste)")
    set("Graphics quality", "Grafikqualität")
    set("Hide names on screen", "Namen auf dem Bildschirm ausblenden")
    set("Hover tooltips on the Eagle map", "Tooltips beim Überfahren auf der Eagle-Karte")
    set("Hover tooltips on the HUD map", "Tooltips beim Überfahren auf der HUD-Karte")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "Wie lange sich in der Leiste nichts ändert, bevor sie ausblendet. Nur mit Bei Inaktivität ausblenden verwendet.")
    set("Idle time: %s", "Leerlaufzeit: %s")
    set("Inventory and session summary", "Inventar- und Sitzungsübersicht")
    set("Item icon on chips", "Gegenstandssymbol auf Chips")
    set("Item tooltip", "Gegenstands-Tooltip")
    set("Items looted", "Erbeutete Gegenstände")
    set("Keep window visible", "Fenster sichtbar halten")
    set("Layer 1", "Ebene 1")
    set("Leave now", "Jetzt verlassen")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "Linksklick: nächster Ton. Rechtsklick: vorheriger Ton. Jeder Klick spielt den Ton ab.")
    set("Likely ready", "Wahrscheinlich bereit")
    set("Look preset", "Aussehens-Vorlage")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "Nahe Punkte derselben Ressource zu einer Kartenmarkierung zusammenfassen und die Gruppengröße anzeigen.")
    set("Minimize settings (right-click the - button in the main window)", "Minimieren-Einstellungen (Rechtsklick auf die -Taste im Hauptfenster)")
    set("Mob and NPC tooltip hides after a delay", "Mob- und NPC-Tooltip verbirgt sich nach einer Verzögerung")
    set("Mobs killed", "Getötete Mobs")
    set("Move soft-target indicator", "Soft-Target-Anzeige verschieben")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "Ping-Ton und Freunde-/Gilde-Stimme stummschalten oder einschalten")
    set("N ready", "N bereit")
    set("Name is online", "Name ist online")
    set("Nodes per group", "Knoten pro Gruppe")
    set("Nothing new or changed since the mark.", "Seit der Markierung nichts Neues oder Geändertes.")
    set("Notifications and sounds", "Benachrichtigungen und Töne")
    set("Open map", "Karte öffnen")
    set("Open or close the friends' health window.", "Fenster mit der Gesundheit der Freunde öffnen oder schließen.")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "Die GTMouse-Einstellungen öffnen: Mausblick, Empfindlichkeit und Cursorhilfen.")
    set("Page %d of %d", "Seite %d von %d")
    set("Player arrow", "Spielerpfeil")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "Spielt einen Ton, wenn du ein Flüstern erhältst. Der Ton wird unter Aussehen gewählt")
    set("Pop-up and sound when someone signs on or off", "Pop-up und Ton, wenn sich jemand an- oder abmeldet")
    set("Pulse ready nodes", "Bereite Knoten pulsieren lassen")
    set("Ready nodes only", "Nur bereite Knoten")
    set("Ready-node markers", "Markierungen bereiter Knoten")
    set("Repeat every", "Wiederholen alle")
    set("Reset position", "Position zurücksetzen")
    set("Reset this tab", "Diesen Tab zurücksetzen")
    set("Route skill-ups", "Fertigkeitsaufstiege-Route")
    set("Ring segments", "Ringsegmente")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "Routenlinie ist aus. Aktiviere Navigation > Route > Route auf der Karte zeichnen.")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "Route nur zu Orten mit mindestens sechs beobachteten Sammlungen. Importierte, nicht besuchte Orte sind ungeprüft.")
    set("Show circles for all tracked items", "Kreise für alle verfolgten Gegenstände anzeigen")
    set("Show each item's icon in its map pin label.", "Zeigt das Symbol jedes Gegenstands im Kartenmarkierungs-Label.")
    set("Show item icons on pins", "Gegenstandssymbole auf Markierungen anzeigen")
    set("Show my arrow on the map", "Meinen Pfeil auf der Karte anzeigen")
    set("Show or hide all ready-node circles on the HUD map.", "Alle Kreise bereiter Knoten auf der HUD-Karte ein- oder ausblenden.")
    set("Show or hide the main window", "Hauptfenster ein- oder ausblenden")
    set("Show ready-node circles", "Kreise bereiter Knoten anzeigen")
    set("Shows a map during Eagle Eye and similar spells", "Zeigt während Adlerauge und ähnlichen Zaubern eine Karte")
    set("Size: %s", "Größe: %s")
    set("Skill-up colours:", "Farben der Fertigkeitsaufstiege:")
    set("Slash commands", "Slash-Befehle")
    set("Smart nearby clusters", "Intelligente nahe Gruppen")
    set("Soft-target indicator", "Soft-Target-Anzeige")
    set("Sort by urgency", "Nach Dringlichkeit sortieren")
    set("Summary frame opacity: %s", "Deckkraft des Übersichtsrahmens: %s")
    set("Switch to the Groups frame", "Zum Gruppenrahmen wechseln")
    set("Switch to the normal bar", "Zur normalen Leiste wechseln")
    set("The main window", "Das Hauptfenster")
    set("There is no loot", "Keine Beute vorhanden")
    set("There is no loot.", "Keine Beute vorhanden.")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "Kräuterkunde oder Bergbau verfolgen, bekannte Zonen finden und den Kraut-/Erz-Leitfaden durchsuchen.")
    set("Tracking button on HUD", "Verfolgungsschaltfläche auf dem HUD")
    set("Tracking button size", "Größe der Verfolgungsschaltfläche")
    set("Turn it on / off", "Ein- / ausschalten")
    set("Unit tooltip timer", "Timer des Einheiten-Tooltips")
    set("Use confirmed locations only", "Nur bestätigte Orte verwenden")
    set("Welcome to GatherTimes", "Willkommen bei GatherTimes")
    set("What's new", "Neuigkeiten")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "Beim Zonenwechsel, oder beim Betreten einer Stadt, eines Dorfes oder Gasthauses, werden alle Timer und ausstehenden Bereit-Töne/Warnungen gelöscht. Gelernte Zeiten bleiben erhalten. Standardmäßig aus.")
    set("Whisper sound", "Flüsterton")
    set("Your arrow (body position) on the Eagle map", "Dein Pfeil (Körperposition) auf der Eagle-Karte")
    set("Zone level %d-%d", "Zonenstufe %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "Welche Taste die HUD-Karte für Tooltips die Maus übernehmen lässt. Klicken zum Wechseln: auto, ctrl, shift, always.")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "An: In der Gruppenkarte (G-Taste) schließt ein Linksklick auf einen Chip die Karte und zeigt die normale Leiste. Aus: Die Karte bleibt offen.")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "An: Die minimierte Leiste blendet aus, wenn sich für die unten angegebene Zeit kein Gruppenstatus ändert (bereit, wartend, inaktiv). Eine Änderung in der Leiste oder das Überfahren mit der Maus holt sie zurück.")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "An: Ein Ton wird abgespielt, wenn ein angezeigter Heimat- oder Welt-Ping rot wird (500 ms oder mehr) und wiederholt sich nach der unten eingestellten Zeit.")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "An: Wenn mehrere Gegenstände angezeigt werden, beginnt jeder Chip mit dem Symbol des Gegenstands, z. B. [Symbol] G1. Aus: Chips zeigen nur Gx.")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "An: Bereite Knoten erhalten einen wachsenden, verblassenden Ring in der Farbe des Gegenstands. Aus: ein kleiner statischer Kreis.")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "An: Kreise bereiter Knoten für jedes aktivierte Kraut und Erz anzeigen, auch wenn das Hauptfenster auf ausgewählte Gegenstände gefiltert ist. Aus: der aktuellen Auswahl folgen.")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "An: Dein Pfeil bleibt in der Mitte der Eagle-Karte, sodass du siehst, wo dein Körper ist und in welche Richtung er schaut, während der Adler erkundet. Knoten und Ringe werden von diesem Punkt aus gemessen.")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "Wie deckend der Hintergrund des XP-Übersichtsrahmens ist (XP-Taste an, dann G-Taste). Senke ihn, um das Spiel durchscheinen zu sehen. Der Text bleibt vollständig lesbar.")
    set("Reset", "Zurücksetzen")
    set("Popup", "Popup")
    set("Pet", "Begleiter")
    set("pet", "Begleiter")
    set("Ring 1", "Ring 1")
    set("Ring 2", "Ring 2")
end
