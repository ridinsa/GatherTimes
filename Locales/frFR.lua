-- frFR.lua : Français
-- Key = the English text used in the code, value = the French text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.frFR = {
    -- ===== main window / buttons =====
    ["Timers"] = "Minuteurs",
    ["Nodes"] = "Points",
    ["Nav"] = "Nav",
    ["Timing"] = "Durées",
    ["Settings"] = "Options",
    ["Help"] = "Aide",
    ["Minimap HUD"] = "HUD carte",
    ["How to use GatherTimes"] = "Utiliser GatherTimes",
    ["All checked"] = "Cochés",
    ["Click again!"] = "Recliquez !",

    -- ===== main table =====
    ["Group"] = "Grpe",
    ["Status"] = "État",
    ["Timer"] = "Timer",
    ["Idle"] = "Repos",
    ["Ready"] = "Prêt",
    ["Waiting"] = "Attente",
    ["up"] = "prêt",
    ["%d items, %d groups, %d spots"] = "%d obj, %d grp, %d empl",
    ["%d groups, %d spots"] = "%d grp, %d empl",
    ["No %s spots learned in this zone yet."] = "Aucun emplacement %s appris ici.",
    ["No spots learned in this zone yet - gather something."] = "Aucun emplacement appris ici - récoltez !",
    ["scroll for more"] = "défilez pour plus",
    ["In bags: |cffffd100%d|r"] = "Sacs : |cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   Banque : |cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "PRÊT",
    ["%d yd"] = "%d yd",
    ["Next: nothing in range"] = "Suivant : rien à portée",
    ["Next: %s%s - %s - %d yd"] = "Suivant : %s%s - %s - %d yd",
    ["Left-click: TomTom waypoint"] = "Clic G : repère TomTom",
    ["Grp"] = "Grp",
    ["Node"] = "Point",
    ["Time"] = "Durée",
    ["No active timers - go gather something"] = "Aucun timer actif - allez récolter",
    ["Clear waypoint"] = "Effacer le point",
    ["Reset session"] = "RAZ session",
    ["Waypoint cleared."] = "Point de passage effacé.",
    ["Session: %dh %02dm"] = "Sess. %dh %02dm",
    ["%s: %d  (%.0f/hr)"] = "%s : %d  (%.0f/h)",
    ["Total: %d  (%.0f/hr)"] = "Total : %d  (%.0f/h)",
    ["LOW HEALTH %d%%"] = "VIE FAIBLE %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "Défaut",
    ["Raid Warning"] = "Alerte de raid",
    ["Raid W"] = "Raid",
    ["Ready Check"] = "Appel prêt",
    ["Ready C"] = "Appel",
    ["Alarm"] = "Alarme",
    ["Level Up"] = "Niv. sup.",
    ["Map Ping"] = "Ping",
    ["None"] = "Aucun",
    ["Left / right click to change colour"] = "Clic G/D : changer couleur",
    ["All"] = "Tous",
    ["Herbs"] = "Herbes",
    ["Ore"] = "Minerai",
    ["Ores"] = "Minerais",
    ["All nodes"] = "Tous",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "Choisissez Herbes ou Minerai ci-dessus pour régler les groupes.",
    ["On"] = "Actif",
    ["Min"] = "Min",
    ["Col"] = "Col",
    ["Sound"] = "Son",
    ["all zones"] = "toutes",
    ["all zones (no data here yet)"] = "toutes (pas de données ici)",
    ["this zone"] = "ici",
    ["This zone only"] = "Zone seule",
    ["List all"] = "Tout lister",
    ["Nodes per group: %s"] = "Points/groupe : %s",
    ["Nodes up per group (at least): %s"] = "Prêts/groupe (min) : %s",
    ["Item tooltip on hover"] = "Infobulle objet au survol",
    ["Select All"] = "Tout cocher",
    ["Select None"] = "Tout décocher",
    ["Reset"] = "RAZ",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "%d point(s) réinit. (durée, couleur, son par défaut).",

    -- ===== Nav panel =====
    ["Route"] = "Route",
    ["Markers"] = "Repères",
    ["Arrow"] = "Flèche",
    ["Only include ready nodes"] = "Seulement les prêts",
    ["Draw route on map"] = "Tracer sur la carte",
    ["Max route nodes: %s"] = "Pts max : %s",
    ["Time window: %s sec"] = "Fenêtre : %s s",
    ["Build route"] = "Créer route",
    ["Next step"] = "Étape suivante",
    ["Clear route"] = "Effacer",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "Choisissez une ressource ou toutes les activées. Crée une route via les minuteries actives. La flèche auto nécessite TomTom.",
    ["Show spawn pins on map and minimap"] = "Repères carte et minicarte",
    ["Show group labels (G1, G2...)"] = "Étiquettes groupe (G1...)",
    ["Refresh pins"] = "Actualiser",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "Les repères marquent les emplacements mémorisés. Le numéro G correspond à la liste des Timers.",
    ["Use TomTom integration"] = "Utiliser TomTom",
    ["Auto-set waypoint to nearest node"] = "Repère auto sur le plus proche",
    ["Arrow distance threshold: %s yd"] = "Seuil flèche : %s yd",
    ["Waypoint to nearest"] = "Repère vers proche",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "Nécessite TomTom. Indique le point actif le plus proche à portée et suit la route.",
    ["Route:"] = "Route :",
    ["No node in range."] = "Aucun point à portée.",
    ["TomTom waypoint set to %s (%d yd)"] = "Point de passage TomTom défini sur %s (%d yd)",
    ["Map / minimap pins refreshed."] = "Repères de la carte / minicarte actualisés.",
    ["No route planned"] = "Aucune route",
    ["Step %d/%d, %.0f yd total"] = "Étape %d/%d, %.0f yd",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "Optimiseur d'itinéraire : il faut au moins 2 points. Trouvés : %d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "Itinéraire créé : %d points, distance totale %.0f yd",
    ["Route step %d/%d: %s (%d yd)"] = "Étape %d/%d : %s (%d yd)",
    ["No route planned. Use Nav > Build route"] = "Aucun itinéraire prévu. Utilisez Nav > Créer l'itinéraire",
    ["Route complete! Use Nav > Build route for a new route."] = "Itinéraire terminé ! Utilisez Nav > Créer l'itinéraire pour un nouveau.",
    ["Route cleared."] = "Itinéraire effacé.",
    ["TomTom is not installed, or the TomTom option is off."] = "TomTom n'est pas installé, ou l'option TomTom est désactivée.",
    ["unchecked"] = "non vérifié",

    -- ===== Timing panel =====
    ["Now"] = "Act.",
    ["Learned (n)"] = "Appris (n)",
    ["Taken"] = "Pris",
    ["%.1f min"] = "%.1f min",
    ["One shared timer per group"] = "Timer unique par groupe",
    ["Detect empty nodes (taken by someone)"] = "Détecter points vides (pris)",
    ["Use game messages (\"someone is using that\")"] = "Messages du jeu (« quelqu'un l'utilise »)",
    ["Auto-adjust learned times"] = "Ajuster automatiquement les durées apprises",
    ["Learned times:"] = "Durées apprises :",
    ["Per item"] = "Objet",
    ["Per zone"] = "Zone",
    ["Apply all faster"] = "Appliquer tout",
    ["%d respawn time(s) updated."] = "%d durée(s) mise(s) à jour.",
    ["Learned timing data cleared."] = "Données de durée apprises effacées.",

    -- ===== Settings panel =====
    ["General"] = "Général",
    ["Display"] = "Aspect",
    ["Tools"] = "Outils",
    ["Alerts"] = "Alertes",
    ["World map"] = "Carte",
    ["On-screen alert when ready"] = "Alerte écran quand prêt",
    ["Alert range: %s"] = "Portée de l'alerte : %s",
    ["any distance"] = "illimitée",
    ["off"] = "off",
    ["Low health warning (Hardcore)"] = "Alerte de vie faible (Hardcore)",
    ["Warn below: %s"] = "Alerte sous : %s",
    ["Node offset while gathering: %s"] = "Décalage point (récolte) : %s",
    ["Ready status lasts: %s"] = "Durée Prêt : %s",
    ["%d sec"] = "%d s",
    ["%d min"] = "%d min",
    ["%d min %d sec"] = "%d min %d s",
    ["Right-click a spot: group menu"] = "Clic D : menu de groupe",
    ["Test alert"] = "Tester",
    ["Reset timers"] = "RAZ timers",
    ["Timer data wiped (your settings are kept)."] = "Timers effacés (réglages gardés).",
    ["Map text size (all nodes, minimap + world map): %s"] = "Taille texte cartes : %s",
    ["Window size: %s"] = "Fenêtre : %s",
    ["See-through while moving"] = "Transparent en mouvement",
    ["Window visibility while moving: %s"] = "Visib. fenêtre en mouvement : %s",
    ["Keep windows visible"] = "Garder les fenêtres visibles",
    ["Alert when chat announces maintenance"] = "Alerte à l'annonce d'une maintenance",
    ["Maintenance flash colour: %s"] = "Couleur flash maint. : %s",
    ["Alert time: %s"] = "Durée alerte : %s",
    ["Red"] = "Rouge",
    ["Blue"] = "Bleu",
    ["Green"] = "Vert",
    ["Yellow"] = "Jaune",
    ["Magenta"] = "Magenta",
    ["Cyan"] = "Cyan",
    ["Orange"] = "Orange",
    ["Language:"] = "Langue :",
    ["Import is already running."] = "L'importation est déjà en cours.",
    ["Import started... (this runs in the background, the game stays usable)"] = "Importation lancée... (elle s'exécute en arrière-plan, le jeu reste utilisable)",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "La bibliothèque %s a été chargée après GatherTimes. Tapez /reload pour que les distances et les repères de carte fonctionnent.",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "Bibliothèque manquante : %s. Sans elle, les distances, les suggestions d'itinéraire, les alertes « partez maintenant » et les repères de carte ne fonctionnent pas. Installez l'addon HereBeDragons (ou un addon qui l'inclut) et tapez /reload.",
    ["ERROR in %s (details: Settings > Tools)"] = "ERREUR dans %s (détails : Paramètres > Outils)",
    ["HUD module not loaded"] = "Module HUD non chargé",
    ["Loot debug ON"] = "Débogage du butin ACTIVÉ",
    ["Loot debug OFF"] = "Débogage du butin DÉSACTIVÉ",
    ["Left-click"] = "Clic gauche",
    ["Right-click"] = "Clic droit",
    ["Toggle the HUD"] = "Activer / désactiver le HUD",
    ["HUD settings"] = "Paramètres du HUD",
    ["HUD is on"] = "Le HUD est activé",
    ["HUD is off"] = "Le HUD est désactivé",
    ["Open / close the guide"] = "Ouvrir / fermer le guide",
    ["Import GatherMate2"] = "Import GatherMate2",
    ["Clear learned spawns"] = "Effacer apparitions",
    ["Learned spawn points cleared."] = "Points d'apparition appris effacés.",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "Journal d'erreurs (clic, Ctrl+A, Ctrl+C)",
    ["(no errors)"] = "(aucune erreur)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (chargé %d fois)",
    ["Map pins: %s   Distance lib: %s"] = "Repères : %s   Lib dist. : %s",
    ["MISSING"] = "ABSENT",
    ["found"] = "trouvé",
    ["not found"] = "introuvable",
    ["Spawn points: %d (%d imported)"] = "Apparitions : %d (%d import.)",
    ["Timers: %d running, %d ready"] = "Timers : %d actifs, %d prêts",
    ["This zone:"] = "Zone :",
    ["unknown"] = "inconnue",
    ["  %s: %d spots, %d groups"] = "  %s : %d empl., %d grp.",
    ["  ... and %d more"] = "  ... et %d de plus",
    ["  no learned spots here yet"] = "  aucun emplacement appris",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "Partez maintenant : %s%s prêt dans %d:%02d",
    ["%s%s - spot nearby"] = "%s%s - emplacement à proximité",
    ["SERVER MAINTENANCE"] = "MAINTENANCE DU SERVEUR",

    -- ===== item tooltip =====
    ["Item ID"] = "ID de l'objet",
    ["Icon ID"] = "ID de l'icône",
    ["Stack size"] = "Taille de la pile",
    ["In bags"] = "Dans les sacs",
    ["In bank"] = "En banque",
    ["Vendor price"] = "Prix marchand",
    ["Auction price"] = "Prix à l'HV",
    ["Auction"] = "HV",
    ["Gathering"] = "Récolte",
    ["Skill-ups"] = "Gains de compétence",
    ["Your skill"] = "Votre compétence",
    ["Respawn"] = "Réapparition",
    ["Spots known"] = "Emplacements connus",
    ["Gathered this session"] = "Récolté cette session",
    ["loading..."] = "chargement...",
    ["none"] = "aucun",
    ["no price addon"] = "pas d'addon de prix",
    ["not learned"] = "non appris",
    ["learned"] = "appris",
    ["%d  (%d here, %d groups)"] = "%d  (%d ici, %d groupes)",
    ["Alchemy"] = "Alchimie",
    ["Smelts into"] = "Fond en",
    ["  +%d more"] = "  +%d de plus",
    ["Mining"] = "Minage",
    ["Herbalism"] = "Herboristerie",
    ["red"] = "rouge",
    ["orange"] = "orange",
    ["yellow"] = "jaune",
    ["green"] = "vert",
    ["grey"] = "gris",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "Durée de réapparition de %s mise à jour : %.1f min (apprise).",
    ["%s: someone else took the node here - timer started."] = "%s : quelqu'un d'autre a pris le point ici - timer lancé.",
    ["%s spot looks empty - estimated timer started (~)."] = "L'emplacement de %s semble vide - timer estimé lancé (~).",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d : %d/%d emplacements vérifiés, aucun point pour l'instant.",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d : %d points étaient prêts en même temps - ce groupe suit maintenant %d timers.",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2 n'est pas chargé. Installez et activez d'abord GatherMate2 (Classic) et GatherMate2_Data.",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "Aucune donnée GatherMate2 trouvée. Installez GatherMate2_Data, puis ouvrez /gathermate, allez dans Import et importez les données d'herboristerie et de minage.",
    ["no map here"] = "pas de carte ici",
    ["%s: %d added, %d already known"] = "%s : %d ajoutés, %d déjà connus",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "Aucun point correspondant trouvé. Vérifiez que les données sont importées dans /gathermate.",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "Aucun point correspondant trouvé pour cette zone. Vérifiez que les données sont importées dans /gathermate.",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "Import terminé : %d nouveaux points d'apparition, %d de vos anciens emplacements fusionnés en positions exactes.",
    ["This spot is empty"] = "Cet emplacement est vide",
    ["Group taken by someone"] = "Groupe pris par quelqu'un",
    ["Move this spot to group:"] = "Déplacer cet emplacement vers le groupe :",
    ["New"] = "Nouveau",
    ["This group already has a running timer."] = "Ce groupe a déjà un timer en cours.",
    ["No learned spot here to edit."] = "Aucun emplacement appris à modifier ici.",
    ["%s spot moved from G%s to G%d."] = "Emplacement de %s déplacé de G%s vers G%d.",
    ["no active timers"] = "aucun timer actif",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "Carte",
    ["Overlay"] = "Calque",
    ["Track"] = "Suivi",
    ["Options"] = "Options",
    ["Profile"] = "Profil",
    ["Minimap"] = "Mini",
    ["Keybinding"] = "Raccourci",
    ["Rings"] = "Anneaux",
    ["Compass"] = "Boussole",
    ["While the HUD is on"] = "HUD actif",
    ["While the HUD is off"] = "HUD inactif",
    ["Behaviour"] = "Options",
    ["Minimap addons"] = "Addons mini",
    ["Diagnostics (chat output)"] = "Diagnostic (chat)",
    ["Profiles"] = "Profils",
    ["HUD size: %s"] = "Taille : %s",
    ["Map opacity: %s"] = "Opacité : %s",
    ["Minimap zoom: %s"] = "Zoom : %s",
    ["Offset X: %s"] = "Déc. X : %s",
    ["Offset Y: %s"] = "Déc. Y : %s",
    ["Ring radius: %s"] = "Rayon : %s",
    ["Second ring: %s"] = "2e anneau : %s",
    ["Ring thickness: %s"] = "Épaisseur : %s",
    ["Ring smoothness: %s"] = "Lissage : %s",
    ["Button size: %s"] = "Bouton : %s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "Cliquez sur un profil pour le choisir, ou saisissez un nom (un nouveau profil copie l'actuel). Le profil actif et « Default » ne sont pas supprimables. Profils partagés par tous les personnages ; chacun retient le sien.",
    ["Ring colour..."] = "Couleur...",
    ["Ring colour"] = "Couleur",
    ["Ring 1"] = "Anneau 1",
    ["Ring 2"] = "Anneau 2",
    ["Clear"] = "Vider",
    ["Auto"] = "Auto",
    ["HUD button"] = "Bouton HUD",
    ["Blizzard"] = "Blizzard",
    ["Info"] = "Info",
    ["Frames"] = "Cadres",
    ["Switch / new"] = "Changer",
    ["Delete profile"] = "Suppr. profil",
    ["Reset profile"] = "RAZ profil",
    ["OK"] = "OK",
    ["Cancel"] = "Annul.",
    ["Red: %s"] = "Rouge: %s",
    ["Green: %s"] = "Vert: %s",
    ["Blue: %s"] = "Bleu: %s",
    ["Opacity: %s"] = "Opacité : %s",
    ["Compass letters (N E S W)"] = "Lettres cardinales",
    ["Heading readout"] = "Cap affiché",
    ["Ready-first gathering readout"] = "Récolte : prêts en priorité",
    ["Show tracking button"] = "Bouton de pistage",
    ["Rotate map with player"] = "Rotation avec joueur",
    ["Show player arrow"] = "Flèche du joueur",
    ["Hide HUD while mounted"] = "Masquer le HUD en monture",
    ["Auto-enable with gathering tracking"] = "Activer auto avec le pistage de récolte",
    ["Hide minimap addon skins / buttons"] = "Masquer apparences addons",
    ["Deep scan for other minimap addons"] = "Analyse approfondie addons",
    ["Debug messages"] = "Messages debug",
    ["Not bound"] = "Non assigné",
    ["Press a key...  (Esc = cancel)"] = "Touche... (Échap = annuler)",
    ["Cannot change key bindings in combat."] = "Impossible de modifier les raccourcis en combat.",
    ["Key %s was bound to another action; it now toggles the HUD."] = "Touche %s déjà utilisée ; elle active/désactive maintenant le HUD.",
    ["That key cannot be bound."] = "Cette touche ne peut pas être assignée.",
    ["Detected: %s"] = "Détecté : %s",
    ["Current profile: |cffffff00%s|r"] = "Profil actuel : |cffffff00%s|r",
    ["Created and switched to profile %s"] = "Profil %s créé et activé",
    ["Switched to profile %s"] = "Profil %s activé",
    ["Select the profile to delete first."] = "Choisissez d'abord le profil.",
    ["Deleted profile %s"] = "Profil %s supprimé",
    ["Cannot delete: %s"] = "Suppression impossible : %s",
    ["The settings panel is unavailable (it failed to build)."] = "Panneau de réglages indisponible.",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "Profil : |cffffff00%s|r. Dispo : %s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <nom> change (un nouveau nom copie l'actuel) ; /gthud profile delete <nom>",
    ["Usage: /gthud profile delete <name>"] = "Usage : /gthud profile delete <nom>",
    ["Click to choose tracking - drag to move"] = "Clic : pistage - glissez : déplacer",
    ["Click to choose tracking"] = "Clic : choisir le pistage",
    ["Random Name"] = "Nom aléatoire",
    ["Disguise names"] = "Masquer les noms",
    ["Fake player name"] = "Faux nom du joueur",
    ["Fake pet name"] = "Faux nom du familier",
    ["Randomize Names"] = "Noms aléatoires",
    ["Apply"] = "Appliquer",
    ["Open / close Random Name"] = "Ouvrir / fermer Nom aléatoire",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "Aucune donnée de rendement par zone pour l'instant. Récoltez d'abord quelques points.",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "Rendement des zones : %d zones sur %d (classées par récoltes enregistrées)",
    ["Value: %s  (%s/hr)"] = "Valeur : %s  (%s/h)",
    ["%d item type(s) without a price, not in Value"] = "%d type(s) d'objet sans prix, non inclus dans la valeur",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "Rien de compté pour l'instant. Pillez une herbe ou un minerai, puis tapez /gt debug pour voir ce que l'addon détecte.",
    ["Spot note"] = "Note du point",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "La limite de points (%d) a été atteinte : %d anciens points importés jamais visités ont été supprimés.",
    ["Import spots"] = "Importer des points",
    ["Left-click to open or close"] = "Clic gauche pour ouvrir ou fermer",
    ["Configure GatherTimes"] = "Configurer GatherTimes",
    ["Open / close Settings"] = "Ouvrir / fermer les paramètres",
    ["Minimize"] = "Réduire",
    ["Shrink to a small info bar"] = "Réduire en une petite barre d'info",
    ["+%d more"] = "+%d de plus",
    ["Restore"] = "Restaurer",
    ["Minimized"] = "Réduit",
    ["Session summary"] = "Résumé de session",
    ["Select all"] = "Tout sélectionner",
    ["Ctrl+C copies"] = "Ctrl+C copie",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "Minutes. Échantillons : orange <5, jaune 5-9, vert 10+. Temps appris en vert = plus rapide.",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "Met à jour les minuteurs de réapparition quand l'estimation apprise est au moins 5 % plus rapide que le minuteur actuel.",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "Efface les échantillons de réapparition appris et les compteurs de points vides pour toutes les ressources. Vos réglages de minuteur actuels ne changent pas.",
    ["Changing the interface language reloads the UI."] = "Changer la langue de l'interface recharge l'UI.",
    ["Frame skin:"] = "Thème de fenêtre :",
    ["Font:"] = "Police :",
    ["All enabled resources"] = "Toutes les ressources activées",
    ["Ready alerts enabled for this resource"] = "Alertes de disponibilité activées pour cette ressource",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "Si activé, survoler le nom d'une ressource affiche tous les détails de l'objet. Désactivez pour n'afficher que le nom et la compétence de récolte requise.",
    ["Debug report"] = "Rapport de débogage",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "Cliquez dans le texte, appuyez sur Ctrl+A puis Ctrl+C, et collez-le dans votre rapport de bug.",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (fenêtre)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (butin par zone)   /gt yield current  (zone actuelle seulement)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (HUD de la minicarte, /gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (réduit la fenêtre en barre supérieure ou la restaure)   /gt dock  (la barre repousse les cadres du jeu : on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (partager vos points avec un ami)   /gt report  (rapport de débogage)",
    ["Random colour"] = "Couleur aléatoire",
    ["Copy debug report"] = "Copier le rapport de débogage",
    ["Export my spots"] = "Exporter mes points",
    ["Other items: %d  (%d types)"] = "Autres objets : %d  (%d types)",
    ["  +%d more item types"] = "  +%d types d’objet supplémentaires",
    ["Checked items listed; Value counts all loot"] = "Les objets cochés sont affichés ; la valeur compte tout le butin",
}

-- Translation review: texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.frFR
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "Délai d'alerte")
    set("All default", "Tout par défaut")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "Toutes les herbes et minerais : compétence requise, meilleures zones et ouvrir une zone sur la carte. Cliquez à nouveau pour revenir.")
    set("Always show", "Toujours afficher")
    set("Applies after /reload", "Appliqué après /reload")
    set("Arrow, performance, compact map and hover", "Flèche, performances, carte compacte et survol")
    set("Auto-fit zoom", "Zoom automatique")
    set("Auto-fit zoom to the nearest ready node", "Zoom automatique sur le nœud prêt le plus proche")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Zoom automatique sur le nœud prêt le plus proche sur la carte Eagle")
    set("Bag items: this zone only", "Objets du sac : cette zone uniquement")
    set("Best zones (click to open the map)", "Meilleures zones (cliquer pour ouvrir la carte)")
    set("Change HUD behaviour.", "Modifier le comportement de l'ATH.")
    set("Chips per line: %d", "Puces par ligne : %d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "Choisissez les types de ressources dont les emplacements sont connus dans la zone actuelle. La liste se met à jour au changement de zone.")
    set("Clear timers and alerts when I change zone", "Effacer les minuteurs et alertes au changement de zone")
    set("Click a herb or ore for its best zones.", "Cliquez sur une herbe ou un minerai pour voir ses meilleures zones.")
    set("Click again to reset", "Cliquer à nouveau pour réinitialiser")
    set("Click: next page", "Clic : page suivante")
    set("Close the card after a click on a chip", "Fermer la carte après un clic sur une puce")
    set("Competition detector", "Détecteur de concurrence")
    set("Competition warning OFF", "Alerte de concurrence DÉSACTIVÉE")
    set("Competition warning ON", "Alerte de concurrence ACTIVÉE")
    set("Drag to move, mouse wheel to resize", "Glisser pour déplacer, molette pour redimensionner")
    set("Drag to move, right-click to reset", "Glisser pour déplacer, clic droit pour réinitialiser")
    set("Distance scale (yards) on the Eagle map", "Échelle de distance (yards) sur la carte Eagle")
    set("Eagle map rotates with the camera", "La carte Eagle tourne avec la caméra")
    set("Eagle map size", "Taille de la carte Eagle")
    set("Eagle map zoom", "Zoom de la carte Eagle")
    set("Export and import your spots as text", "Exporter et importer vos points en texte")
    set("Fade when idle", "Estomper à l'inactivité")
    set("Farm next", "Farmer ensuite")
    set("Farm this", "Farmer ceci")
    set("Friend and guild online alerts", "Alertes d'amis et de guilde en ligne")
    set("Friend/Guild Notifier (Settings > Look)", "Notificateur Amis/Guilde (Paramètres > Apparence)")
    set("Game default", "Par défaut du jeu")
    set("Goals (on the minimized bar)", "Objectifs (sur la barre réduite)")
    set("Graphics quality", "Qualité graphique")
    set("Hide names on screen", "Masquer les noms à l'écran")
    set("Hover tooltips on the Eagle map", "Info-bulles au survol sur la carte Eagle")
    set("Hover tooltips on the HUD map", "Info-bulles au survol sur la carte ATH")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "Durée sans changement sur la barre avant son estompage. Utilisé uniquement avec « Estomper à l'inactivité ».")
    set("Idle time: %s", "Temps d'inactivité : %s")
    set("Inventory and session summary", "Résumé de l'inventaire et de la session")
    set("Item icon on chips", "Icône d'objet sur les puces")
    set("Item tooltip", "Info-bulle d'objet")
    set("Items looted", "Objets récoltés")
    set("Keep window visible", "Garder la fenêtre visible")
    set("Layer 1", "Couche 1")
    set("Leave now", "Quitter maintenant")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "Clic gauche : son suivant. Clic droit : son précédent. Chaque clic joue le son.")
    set("Likely ready", "Probablement prêt")
    set("Look preset", "Préréglage d'apparence")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "Regroupe les points proches d'une même ressource en un seul repère sur la carte et affiche la taille du groupe.")
    set("Minimize settings (right-click the - button in the main window)", "Paramètres de réduction (clic droit sur le bouton - de la fenêtre principale)")
    set("Mob and NPC tooltip hides after a delay", "L'info-bulle des monstres et PNJ disparaît après un délai")
    set("Mobs killed", "Monstres tués")
    set("Move soft-target indicator", "Déplacer l'indicateur de cible souple")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "Couper ou rétablir le son de ping et la voix Amis / Guilde")
    set("N ready", "N prêts")
    set("Name is online", "Le nom est en ligne")
    set("Nodes per group", "Nœuds par groupe")
    set("Nothing new or changed since the mark.", "Rien de nouveau ou de modifié depuis le repère.")
    set("Notifications and sounds", "Notifications et sons")
    set("Open map", "Ouvrir la carte")
    set("Open or close the friends' health window.", "Ouvrir ou fermer la fenêtre de santé des amis.")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "Ouvrir les paramètres GTMouse : vue à la souris, sensibilité et aides du curseur.")
    set("Page %d of %d", "Page %d sur %d")
    set("Player arrow", "Flèche du joueur")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "Joue un son à la réception d'un chuchotement. Le son se choisit dans Apparence")
    set("Pop-up and sound when someone signs on or off", "Fenêtre et son quand quelqu'un se connecte ou se déconnecte")
    set("Pulse ready nodes", "Faire pulser les nœuds prêts")
    set("Ready nodes only", "Nœuds prêts uniquement")
    set("Ready-node markers", "Repères des nœuds prêts")
    set("Repeat every", "Répéter toutes les")
    set("Reset position", "Réinitialiser la position")
    set("Reset this tab", "Réinitialiser cet onglet")
    set("Route skill-ups", "Itinéraire de montée de compétence")
    set("Ring segments", "Segments de l'anneau")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "La ligne d'itinéraire est désactivée. Activez Navigation > Itinéraire > Tracer l'itinéraire sur la carte.")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "Itinéraire uniquement vers les lieux avec au moins six récoltes observées. Les lieux importés non visités ne sont pas vérifiés.")
    set("Show circles for all tracked items", "Afficher des cercles pour tous les objets suivis")
    set("Show each item's icon in its map pin label.", "Afficher l'icône de chaque objet dans l'étiquette du repère de carte.")
    set("Show item icons on pins", "Afficher les icônes d'objets sur les repères")
    set("Show my arrow on the map", "Afficher ma flèche sur la carte")
    set("Show or hide all ready-node circles on the HUD map.", "Afficher ou masquer tous les cercles de nœuds prêts sur la carte ATH.")
    set("Show or hide the main window", "Afficher ou masquer la fenêtre principale")
    set("Show ready-node circles", "Afficher les cercles des nœuds prêts")
    set("Shows a map during Eagle Eye and similar spells", "Affiche une carte pendant Œil d'aigle et des sorts similaires")
    set("Size: %s", "Taille : %s")
    set("Skill-up colours:", "Couleurs de montée de compétence :")
    set("Slash commands", "Commandes slash")
    set("Smart nearby clusters", "Groupes proches intelligents")
    set("Soft-target indicator", "Indicateur de cible souple")
    set("Sort by urgency", "Trier par urgence")
    set("Summary frame opacity: %s", "Opacité du cadre de résumé : %s")
    set("Switch to the Groups frame", "Passer au cadre des groupes")
    set("Switch to the normal bar", "Passer à la barre normale")
    set("The main window", "La fenêtre principale")
    set("There is no loot", "Aucun butin")
    set("There is no loot.", "Aucun butin.")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "Suivre la compétence Herboristerie ou Minage, trouver les zones connues et parcourir le guide des herbes / minerais.")
    set("Tracking button on HUD", "Bouton de suivi sur l'ATH")
    set("Tracking button size", "Taille du bouton de suivi")
    set("Turn it on / off", "Activer / désactiver")
    set("Unit tooltip timer", "Minuteur de l'info-bulle de l'unité")
    set("Use confirmed locations only", "Utiliser uniquement les lieux confirmés")
    set("Welcome to GatherTimes", "Bienvenue dans GatherTimes")
    set("What's new", "Nouveautés")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "Au changement de zone, ou à l'entrée dans une ville, un village ou une auberge, tous les minuteurs et les sons/alertes de disponibilité en attente sont effacés. Les temps appris sont conservés. Désactivé par défaut.")
    set("Whisper sound", "Son de chuchotement")
    set("Your arrow (body position) on the Eagle map", "Votre flèche (position du corps) sur la carte Eagle")
    set("Zone level %d-%d", "Niveau de zone %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "Touche qui permet à la carte ATH de capter la souris pour les info-bulles. Cliquez pour alterner : auto, ctrl, shift, always.")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "Activé : dans la carte des groupes (bouton G), un clic gauche sur une puce ferme la carte et affiche la barre normale. Désactivé : la carte reste ouverte.")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "Activé : la barre réduite s'estompe quand aucun groupe ne change d'état (prêt, en attente, inactif) pendant le délai ci-dessous. Un changement sur la barre ou la souris dessus la fait réapparaître.")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "Activé : un son retentit quand un ping maison ou monde affiché devient rouge (500 ms ou plus), puis se répète après le délai ci-dessous.")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "Activé : quand plusieurs objets sont affichés, chaque puce commence par l'icône de l'objet, p. ex. [icône] G1. Désactivé : les puces n'affichent que Gx.")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "Activé : les nœuds prêts reçoivent un anneau qui grandit et s'estompe dans la couleur de l'objet. Désactivé : un petit cercle fixe.")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "Activé : affiche les cercles des nœuds prêts pour chaque herbe et minerai activé, même si la fenêtre principale est filtrée sur les objets choisis. Désactivé : suit la sélection actuelle.")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "Activé : votre flèche reste au centre de la carte Eagle, pour voir où se trouve votre corps et dans quelle direction il regarde pendant la reconnaissance de l'aigle. Les nœuds et anneaux sont mesurés depuis ce point.")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "Opacité du fond du cadre de résumé XP (bouton XP activé, puis bouton G). Baissez-la pour voir le jeu à travers. Le texte reste entièrement lisible.")
    set("Reset", "Réinitialiser")
    set("Popup", "Fenêtre popup")
    set("Pet", "Familier")
    set("pet", "familier")
    set("Ring 1", "Anneau 1")
    set("Ring 2", "Anneau 2")
end
