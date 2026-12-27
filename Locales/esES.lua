-- esES.lua : Español (España)
-- Key = the English text used in the code, value = the Spanish text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Texts that sit on buttons / tabs / table headers are kept SHORT on purpose (the buttons are only ~54 px wide);
-- anything that is still too wide is shrunk automatically by GT.FitText (UI/Style.lua).
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.esES = {
    -- ===== main window / buttons =====
    ["Timers"] = "Temporizadores",
    ["Nodes"] = "Nodos",
    ["Nav"] = "Nav",
    ["Timing"] = "Tiempos",
    ["Settings"] = "Ajustes",
    ["Help"] = "Ayuda",
    ["Minimap HUD"] = "HUD minimapa",
    ["How to use GatherTimes"] = "Cómo usar GatherTimes",
    ["All checked"] = "Todos marcados",
    ["Click again!"] = "¡Clic otra vez!",

    -- ===== main table =====
    ["Group"] = "Grupo",
    ["Status"] = "Estado",
    ["Timer"] = "Temporizador",
    ["Idle"] = "Inactivo",
    ["Ready"] = "Listo",
    ["Waiting"] = "Espera",
    ["up"] = "listos",
    ["%d items, %d groups, %d spots"] = "%d obj., %d gr., %d ubic.",
    ["%d groups, %d spots"] = "%d gr., %d ubic.",
    ["No %s spots learned in this zone yet."] = "Aún no hay ubicaciones de %s en esta zona.",
    ["No spots learned in this zone yet - gather something."] = "Aún no hay ubicaciones - recolecta algo.",
    ["scroll for more"] = "desplaza para más",
    ["In bags: |cffffd100%d|r"] = "En bolsas: |cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   En banco: |cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "LISTO",
    ["%d yd"] = "%d yd",
    ["Next: nothing in range"] = "Siguiente: nada al alcance",
    ["Next: %s%s - %s - %d yd"] = "Siguiente: %s%s - %s - %d yd",
    ["Left-click: TomTom waypoint"] = "Clic izq.: waypoint TomTom",
    ["Grp"] = "Gr.",
    ["Node"] = "Nodo",
    ["Time"] = "Tiempo",
    ["No active timers - go gather something"] = "Sin timers - ve a recolectar",
    ["Clear waypoint"] = "Quitar waypoint",
    ["Reset session"] = "Reiniciar",
    ["Waypoint cleared."] = "Waypoint eliminado.",
    ["Session: %dh %02dm"] = "Sesión: %dh %02dm",
    ["%s: %d  (%.0f/hr)"] = "%s: %d  (%.0f/h)",
    ["Total: %d  (%.0f/hr)"] = "Total: %d  (%.0f/h)",
    ["LOW HEALTH %d%%"] = "VIDA BAJA %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "Defecto",
    ["Raid Warning"] = "Aviso de banda",
    ["Raid W"] = "Banda",
    ["Ready Check"] = "Listos",
    ["Ready C"] = "Listos",
    ["Alarm"] = "Alarma",
    ["Level Up"] = "Nivel",
    ["Map Ping"] = "Ping",
    ["None"] = "Ninguno",
    ["Left / right click to change colour"] = "Clic izq./dcho.: cambiar color",
    ["All"] = "Todos",
    ["Herbs"] = "Hierbas",
    ["Ore"] = "Mineral",
    ["Ores"] = "Minerales",
    ["All nodes"] = "Todos",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "Elige Hierbas o Mineral arriba para ajustar los grupos.",
    ["On"] = "On",
    ["Min"] = "Min",
    ["Col"] = "Col",
    ["Sound"] = "Sonido",
    ["all zones"] = "todas",
    ["all zones (no data here yet)"] = "todas (sin datos aquí)",
    ["this zone"] = "aquí",
    ["This zone only"] = "Solo esta zona",
    ["List all"] = "Listar todos",
    ["Nodes per group: %s"] = "Nodos/grupo: %s",
    ["Nodes up per group (at least): %s"] = "Listos/grupo (mín.): %s",
    ["Item tooltip on hover"] = "Tooltip del objeto al pasar",
    ["Select All"] = "Marcar todo",
    ["Select None"] = "Desmarcar",
    ["Reset"] = "Reiniciar",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "%d nodo(s) reiniciado(s): tiempo, color y sonido por defecto.",

    -- ===== Nav panel =====
    ["Route"] = "Ruta",
    ["Markers"] = "Marcas",
    ["Arrow"] = "Flecha",
    ["Only include ready nodes"] = "Solo nodos listos",
    ["Draw route on map"] = "Trazar ruta en el mapa",
    ["Max route nodes: %s"] = "Nodos máx.: %s",
    ["Time window: %s sec"] = "Ventana: %s s",
    ["Build route"] = "Crear ruta",
    ["Next step"] = "Siguiente",
    ["Clear route"] = "Borrar",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "Elige un recurso o todos los activos. Crea una ruta por los temporizadores activos. La flecha automática necesita TomTom.",
    ["Show spawn pins on map and minimap"] = "Marcas en mapa y minimapa",
    ["Show group labels (G1, G2...)"] = "Etiquetas de grupo (G1, G2...)",
    ["Refresh pins"] = "Actualizar",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "Las marcas señalan ubicaciones recordadas. El número G coincide con la lista de Timers.",
    ["Use TomTom integration"] = "Usar TomTom",
    ["Auto-set waypoint to nearest node"] = "Waypoint auto al más cercano",
    ["Arrow distance threshold: %s yd"] = "Distancia de flecha: %s yd",
    ["Waypoint to nearest"] = "Al más cercano",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "Necesita TomTom. Señala el nodo activo más cercano en rango y sigue la ruta.",
    ["Route:"] = "Ruta:",
    ["No node in range."] = "Ningún nodo al alcance.",
    ["TomTom waypoint set to %s (%d yd)"] = "Waypoint de TomTom en %s (%d yd)",
    ["Map / minimap pins refreshed."] = "Marcas de mapa / minimapa actualizadas.",
    ["No route planned"] = "Sin ruta",
    ["Step %d/%d, %.0f yd total"] = "Paso %d/%d, %.0f yd",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "Optimizador de ruta: se necesitan 2 nodos. Encontrados: %d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "Ruta creada: %d nodos, distancia total %.0f yd",
    ["Route step %d/%d: %s (%d yd)"] = "Paso %d/%d: %s (%d yd)",
    ["No route planned. Use Nav > Build route"] = "Sin ruta. Usa Nav > Crear ruta",
    ["Route complete! Use Nav > Build route for a new route."] = "¡Ruta completada! Usa Nav > Crear ruta para una nueva.",
    ["Route cleared."] = "Ruta borrada.",
    ["TomTom is not installed, or the TomTom option is off."] = "TomTom no está instalado o la opción de TomTom está desactivada.",
    ["unchecked"] = "sin comprobar",

    -- ===== Timing panel =====
    ["Now"] = "Actual",
    ["Learned (n)"] = "Apren. (n)",
    ["Taken"] = "Vacío",
    ["%.1f min"] = "%.1f min",
    ["One shared timer per group"] = "Un timer por grupo",
    ["Detect empty nodes (taken by someone)"] = "Detectar nodos vacíos (cogidos)",
    ["Use game messages (\"someone is using that\")"] = "Usar mensajes del juego (\"en uso\")",
    ["Auto-adjust learned times"] = "Ajustar automáticamente los tiempos aprendidos",
    ["Learned times:"] = "Tiempos aprendidos:",
    ["Per item"] = "Por objeto",
    ["Per zone"] = "Por zona",
    ["Apply all faster"] = "Aplicar más rápidos",
    ["%d respawn time(s) updated."] = "%d tiempo(s) de reaparición actualizado(s).",
    ["Learned timing data cleared."] = "Datos de tiempo aprendidos borrados.",

    -- ===== Settings panel =====
    ["General"] = "General",
    ["Display"] = "Pantalla",
    ["Tools"] = "Herram.",
    ["Alerts"] = "Alertas",
    ["World map"] = "Mapa mundial",
    ["On-screen alert when ready"] = "Alerta en pantalla al estar listo",
    ["Alert range: %s"] = "Alcance de alerta: %s",
    ["any distance"] = "ilimitado",
    ["off"] = "off",
    ["Low health warning (Hardcore)"] = "Aviso de vida baja (Hardcore)",
    ["Warn below: %s"] = "Avisar por debajo de: %s",
    ["Node offset while gathering: %s"] = "Desfase del nodo al recolectar: %s",
    ["Ready status lasts: %s"] = "Duración de Listo: %s",
    ["%d sec"] = "%d s",
    ["%d min"] = "%d min",
    ["%d min %d sec"] = "%d min %d s",
    ["Right-click a spot: group menu"] = "Clic dcho. en ubicación: menú de grupo",
    ["Test alert"] = "Probar alerta",
    ["Reset timers"] = "Reiniciar timers",
    ["Timer data wiped (your settings are kept)."] = "Datos de timers borrados (ajustes conservados).",
    ["Map text size (all nodes, minimap + world map): %s"] = "Texto de mapas (minimapa + mundial): %s",
    ["Window size: %s"] = "Tamaño de ventana: %s",
    ["See-through while moving"] = "Transparente al moverse",
    ["Window visibility while moving: %s"] = "Visibilidad al moverse: %s",
    ["Keep windows visible"] = "Mantener ventanas visibles",
    ["Alert when chat announces maintenance"] = "Alerta al anunciar mantenimiento",
    ["Maintenance flash colour: %s"] = "Color del destello: %s",
    ["Alert time: %s"] = "Duración de alerta: %s",
    ["Red"] = "Rojo",
    ["Blue"] = "Azul",
    ["Green"] = "Verde",
    ["Yellow"] = "Amarillo",
    ["Magenta"] = "Magenta",
    ["Cyan"] = "Cian",
    ["Orange"] = "Naranja",
    ["Language:"] = "Idioma:",
    ["Import is already running."] = "La importación ya está en curso.",
    ["Import started... (this runs in the background, the game stays usable)"] = "Importación iniciada... (se ejecuta en segundo plano, el juego sigue usable)",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "La biblioteca %s se cargó después de GatherTimes. Escribe /reload para que funcionen las distancias y los marcadores del mapa.",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "Falta la biblioteca: %s. Sin ella no funcionan las distancias, las sugerencias de ruta, los avisos de \"sal ya\" ni los marcadores del mapa. Instala el addon HereBeDragons (o cualquier addon que lo incluya) y escribe /reload.",
    ["ERROR in %s (details: Settings > Tools)"] = "ERROR en %s (detalles: Ajustes > Herramientas)",
    ["HUD module not loaded"] = "Módulo HUD no cargado",
    ["Loot debug ON"] = "Depuración de botín ACTIVADA",
    ["Loot debug OFF"] = "Depuración de botín DESACTIVADA",
    ["Left-click"] = "Clic izquierdo",
    ["Right-click"] = "Clic derecho",
    ["Toggle the HUD"] = "Activar/desactivar el HUD",
    ["HUD settings"] = "Ajustes del HUD",
    ["HUD is on"] = "El HUD está activado",
    ["HUD is off"] = "El HUD está desactivado",
    ["Open / close the guide"] = "Abrir / cerrar la guía",
    ["Import GatherMate2"] = "Importar GatherMate2",
    ["Clear learned spawns"] = "Borrar ubicaciones",
    ["Learned spawn points cleared."] = "Puntos de aparición aprendidos borrados.",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "Registro de errores (clic, Ctrl+A, Ctrl+C)",
    ["(no errors)"] = "(sin errores)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (cargado %d veces)",
    ["Map pins: %s   Distance lib: %s"] = "Marcas: %s   Lib. distancia: %s",
    ["MISSING"] = "FALTA",
    ["found"] = "encontrado",
    ["not found"] = "no encontrado",
    ["Spawn points: %d (%d imported)"] = "Puntos de aparición: %d (%d importados)",
    ["Timers: %d running, %d ready"] = "Timers: %d activos, %d listos",
    ["This zone:"] = "Esta zona:",
    ["unknown"] = "desconocida",
    ["  %s: %d spots, %d groups"] = "  %s: %d ubic., %d gr.",
    ["  ... and %d more"] = "  ... y %d más",
    ["  no learned spots here yet"] = "  aún sin ubicaciones aprendidas",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "Sal ya: %s%s listo en %d:%02d",
    ["%s%s - spot nearby"] = "%s%s - ubicación cercana",
    ["SERVER MAINTENANCE"] = "MANTENIMIENTO DEL SERVIDOR",

    -- ===== item tooltip =====
    ["Item ID"] = "ID del objeto",
    ["Icon ID"] = "ID del icono",
    ["Stack size"] = "Tam. de pila",
    ["In bags"] = "En bolsas",
    ["In bank"] = "En banco",
    ["Vendor price"] = "Precio vendedor",
    ["Auction price"] = "Precio en subasta",
    ["Auction"] = "Subasta",
    ["Gathering"] = "Recolección",
    ["Skill-ups"] = "Subidas de habilidad",
    ["Your skill"] = "Tu habilidad",
    ["Respawn"] = "Reaparición",
    ["Spots known"] = "Ubicaciones conocidas",
    ["Gathered this session"] = "Recolectado (sesión)",
    ["loading..."] = "cargando...",
    ["none"] = "ninguno",
    ["no price addon"] = "sin addon de precios",
    ["not learned"] = "no aprendido",
    ["learned"] = "aprendido",
    ["%d  (%d here, %d groups)"] = "%d  (%d aquí, %d grupos)",
    ["Alchemy"] = "Alquimia",
    ["Smelts into"] = "Se funde en",
    ["  +%d more"] = "  +%d más",
    ["Mining"] = "Minería",
    ["Herbalism"] = "Herboristería",
    ["red"] = "rojo",
    ["orange"] = "naranja",
    ["yellow"] = "amarillo",
    ["green"] = "verde",
    ["grey"] = "gris",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "Tiempo de reaparición de %s actualizado a %.1f min (aprendido).",
    ["%s: someone else took the node here - timer started."] = "%s: alguien más cogió el nodo - timer iniciado.",
    ["%s spot looks empty - estimated timer started (~)."] = "La ubicación de %s parece vacía - timer estimado iniciado (~).",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d: %d/%d ubicaciones revisadas, aún sin nodo.",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d: %d nodos estaban listos a la vez - el grupo ahora sigue %d timers.",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2 no está cargado. Instala y activa primero GatherMate2 (Classic) y GatherMate2_Data.",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "No se encontraron datos de GatherMate2. Instala GatherMate2_Data, abre /gathermate, ve a Import e importa los datos de herboristería y minería.",
    ["no map here"] = "sin mapa aquí",
    ["%s: %d added, %d already known"] = "%s: %d añadidos, %d ya conocidos",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "No se encontraron nodos coincidentes. Comprueba que los datos estén importados en /gathermate.",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "No se encontraron nodos coincidentes en esta zona. Comprueba que los datos estén importados en /gathermate.",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "Importación terminada: %d nuevos puntos de aparición, %d de tus ubicaciones antiguas unidas a posiciones exactas.",
    ["This spot is empty"] = "Esta ubicación está vacía",
    ["Group taken by someone"] = "Grupo cogido por alguien",
    ["Move this spot to group:"] = "Mover ubicación al grupo:",
    ["New"] = "Nuevo",
    ["This group already has a running timer."] = "Este grupo ya tiene un timer en marcha.",
    ["No learned spot here to edit."] = "No hay ubicación aprendida que editar aquí.",
    ["%s spot moved from G%s to G%d."] = "Ubicación de %s movida de G%s a G%d.",
    ["no active timers"] = "sin timers activos",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "Mapa",
    ["Overlay"] = "Anillos",
    ["Track"] = "Rastreo",
    ["Options"] = "Opciones",
    ["Profile"] = "Perfil",
    ["Minimap"] = "Minimapa",
    ["Keybinding"] = "Atajo",
    ["Rings"] = "Anillos",
    ["Compass"] = "Brújula",
    ["While the HUD is on"] = "HUD activo",
    ["While the HUD is off"] = "HUD inactivo",
    ["Behaviour"] = "Comport.",
    ["Minimap addons"] = "Addons minimapa",
    ["Diagnostics (chat output)"] = "Diagnóstico (chat)",
    ["Profiles"] = "Perfiles",
    ["HUD size: %s"] = "Tamaño HUD: %s",
    ["Map opacity: %s"] = "Opacidad del mapa: %s",
    ["Minimap zoom: %s"] = "Zoom minimapa: %s",
    ["Offset X: %s"] = "Desfase X: %s",
    ["Offset Y: %s"] = "Desfase Y: %s",
    ["Ring radius: %s"] = "Radio del anillo: %s",
    ["Second ring: %s"] = "Segundo anillo: %s",
    ["Ring thickness: %s"] = "Grosor del anillo: %s",
    ["Ring smoothness: %s"] = "Suavizado del anillo: %s",
    ["Button size: %s"] = "Tamaño del botón: %s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "Haz clic en un perfil para elegirlo o escribe un nombre nuevo (un perfil nuevo copia el actual). El perfil en uso y «Default» no se pueden borrar. Los perfiles son comunes a todos los personajes; cada uno recuerda el suyo.",
    ["Ring colour..."] = "Color...",
    ["Ring colour"] = "Color del anillo",
    ["Ring 1"] = "Anillo 1",
    ["Ring 2"] = "Anillo 2",
    ["Clear"] = "Quitar",
    ["Auto"] = "Auto",
    ["HUD button"] = "Botón HUD",
    ["Blizzard"] = "Blizzard",
    ["Info"] = "Info",
    ["Frames"] = "Marcos",
    ["Switch / new"] = "Cambiar",
    ["Delete profile"] = "Borrar perfil",
    ["Reset profile"] = "Reiniciar perfil",
    ["OK"] = "OK",
    ["Cancel"] = "Cancelar",
    ["Red: %s"] = "Rojo: %s",
    ["Green: %s"] = "Verde: %s",
    ["Blue: %s"] = "Azul: %s",
    ["Opacity: %s"] = "Opacidad: %s",
    ["Compass letters (N E S W)"] = "Letras de brújula (N E S O)",
    ["Heading readout"] = "Indicador de rumbo",
    ["Ready-first gathering readout"] = "Lectura de recolección: listos primero",
    ["Show tracking button"] = "Mostrar botón de rastreo",
    ["Rotate map with player"] = "Girar mapa con el jugador",
    ["Show player arrow"] = "Mostrar flecha del jugador",
    ["Hide HUD while mounted"] = "Ocultar HUD a lomos",
    ["Auto-enable with gathering tracking"] = "Auto-activar con rastreo de recolección",
    ["Hide minimap addon skins / buttons"] = "Ocultar skins de addons del minimapa",
    ["Deep scan for other minimap addons"] = "Análisis profundo de addons",
    ["Debug messages"] = "Mensajes de depuración",
    ["Not bound"] = "Sin asignar",
    ["Press a key...  (Esc = cancel)"] = "Pulsa una tecla... (Esc = cancelar)",
    ["Cannot change key bindings in combat."] = "No se pueden cambiar atajos en combate.",
    ["Key %s was bound to another action; it now toggles the HUD."] = "La tecla %s tenía otra acción; ahora activa/desactiva el HUD.",
    ["That key cannot be bound."] = "Esa tecla no se puede asignar.",
    ["Detected: %s"] = "Detectado: %s",
    ["Current profile: |cffffff00%s|r"] = "Perfil actual: |cffffff00%s|r",
    ["Created and switched to profile %s"] = "Perfil %s creado y activado",
    ["Switched to profile %s"] = "Perfil %s activado",
    ["Select the profile to delete first."] = "Elige primero el perfil que borrar.",
    ["Deleted profile %s"] = "Perfil %s borrado",
    ["Cannot delete: %s"] = "No se puede borrar: %s",
    ["The settings panel is unavailable (it failed to build)."] = "Panel de ajustes no disponible (error al crearlo).",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "Perfil: |cffffff00%s|r. Disponibles: %s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <nombre> cambia (un nombre nuevo copia el perfil actual); /gthud profile delete <nombre>",
    ["Usage: /gthud profile delete <name>"] = "Uso: /gthud profile delete <nombre>",
    ["Click to choose tracking - drag to move"] = "Clic: elegir rastreo - arrastrar: mover",
    ["Click to choose tracking"] = "Clic: elegir rastreo",
    ["Random Name"] = "Nombre aleatorio",
    ["Disguise names"] = "Ocultar nombres",
    ["Fake player name"] = "Nombre falso del jugador",
    ["Fake pet name"] = "Nombre falso de la mascota",
    ["Randomize Names"] = "Aleatorizar nombres",
    ["Apply"] = "Aplicar",
    ["Open / close Random Name"] = "Abrir / cerrar Nombre aleatorio",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "Aún no hay datos de rendimiento por zona. Recolecta primero algunos puntos.",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "Rendimiento de zonas: %d de %d zonas (ordenadas por recolecciones registradas)",
    ["Value: %s  (%s/hr)"] = "Valor: %s  (%s/h)",
    ["%d item type(s) without a price, not in Value"] = "%d tipo(s) de objeto sin precio, no incluidos en el Valor",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "Aún no se ha contado nada. Saquea una hierba o mineral y escribe /gt debug para ver qué detecta el addon.",
    ["Spot note"] = "Nota del punto",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "Se alcanzó el límite de puntos (%d): se eliminaron %d puntos importados antiguos que nunca visitaste.",
    ["Import spots"] = "Importar puntos",
    ["Left-click to open or close"] = "Clic izquierdo para abrir o cerrar",
    ["Configure GatherTimes"] = "Configurar GatherTimes",
    ["Open / close Settings"] = "Abrir / cerrar Ajustes",
    ["Minimize"] = "Minimizar",
    ["Shrink to a small info bar"] = "Reducir a una pequeña barra de información",
    ["+%d more"] = "+%d más",
    ["Restore"] = "Restaurar",
    ["Minimized"] = "Minimizado",
    ["Session summary"] = "Resumen de sesión",
    ["Select all"] = "Seleccionar todo",
    ["Ctrl+C copies"] = "Ctrl+C copia",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "Minutos. Muestras: naranja <5, amarillo 5-9, verde 10+. Tiempo aprendido en verde = más rápido.",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "Actualiza los temporizadores de reaparición cuando la estimación aprendida sea al menos un 5% más rápida que el temporizador actual.",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "Borra las muestras de reaparición aprendidas y los contadores de puntos vacíos de todos los recursos. Tus ajustes actuales de temporizador no cambian.",
    ["Changing the interface language reloads the UI."] = "Cambiar el idioma de la interfaz recarga la UI.",
    ["Frame skin:"] = "Tema de ventana:",
    ["Font:"] = "Fuente:",
    ["All enabled resources"] = "Todos los recursos activados",
    ["Ready alerts enabled for this resource"] = "Alertas de listo activadas para este recurso",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "Si está activado, al pasar el ratón sobre el nombre de un recurso se muestran todos los detalles del objeto. Desactívalo para mostrar solo el nombre y la habilidad de recolección requerida.",
    ["Debug report"] = "Informe de depuración",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "Haz clic en el texto, pulsa Ctrl+A y luego Ctrl+C, y pégalo en tu informe de error.",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (ventana)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (botín total por zona)   /gt yield current  (solo la zona actual)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (HUD del minimapa, /gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (reduce la ventana a una barra superior o la restaura)   /gt dock  (la barra empuja los marcos del juego hacia abajo: on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (comparte tus puntos con un amigo)   /gt report  (informe de depuración)",
    ["Random colour"] = "Color aleatorio",
    ["Copy debug report"] = "Copiar informe de depuración",
    ["Export my spots"] = "Exportar mis puntos",
    ["Other items: %d  (%d types)"] = "Otros objetos: %d  (%d tipos)",
    ["  +%d more item types"] = "  +%d tipos de objeto más",
    ["Checked items listed; Value counts all loot"] = "Se muestran los objetos marcados; el valor cuenta todo el botín",
}

-- Translation review (2nd batch): texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.esES
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "Hora de alerta")
    set("All default", "Todo por defecto")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "Todas las hierbas y minerales: habilidad requerida, mejores zonas y abrir una zona en el mapa. Haz clic otra vez para volver.")
    set("Always show", "Mostrar siempre")
    set("Applies after /reload", "Se aplica tras /reload")
    set("Arrow, performance, compact map and hover", "Flecha, rendimiento, mapa compacto y hover")
    set("Auto-fit zoom", "Zoom automático")
    set("Auto-fit zoom to the nearest ready node", "Zoom automático al nodo listo más cercano")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Zoom automático al nodo listo más cercano en el mapa Eagle")
    set("Bag items: this zone only", "Objetos de bolsa: solo esta zona")
    set("Best zones (click to open the map)", "Mejores zonas (clic para abrir el mapa)")
    set("Change HUD behaviour.", "Cambiar el comportamiento del HUD.")
    set("Chips per line: %d", "Fichas por línea: %d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "Elige tipos de recurso con puntos conocidos en la zona actual. La lista se actualiza al cambiar de zona.")
    set("Clear timers and alerts when I change zone", "Borrar temporizadores y alertas al cambiar de zona")
    set("Click a herb or ore for its best zones.", "Haz clic en una hierba o mineral para ver sus mejores zonas.")
    set("Click again to reset", "Haz clic otra vez para restablecer")
    set("Click: next page", "Clic: página siguiente")
    set("Close the card after a click on a chip", "Cerrar la tarjeta tras hacer clic en una ficha")
    set("Competition detector", "Detector de competencia")
    set("Competition warning OFF", "Aviso de competencia DESACTIVADO")
    set("Competition warning ON", "Aviso de competencia ACTIVADO")
    set("Drag to move, mouse wheel to resize", "Arrastra para mover, rueda del ratón para cambiar tamaño")
    set("Drag to move, right-click to reset", "Arrastra para mover, clic derecho para restablecer")
    set("Distance scale (yards) on the Eagle map", "Escala de distancia (yardas) en el mapa Eagle")
    set("Eagle map rotates with the camera", "El mapa Eagle gira con la cámara")
    set("Eagle map size", "Tamaño del mapa Eagle")
    set("Eagle map zoom", "Zoom del mapa Eagle")
    set("Export and import your spots as text", "Exporta e importa tus puntos como texto")
    set("Fade when idle", "Desvanecer al estar inactivo")
    set("Farm next", "Recolectar después")
    set("Farm this", "Recolectar este")
    set("Friend and guild online alerts", "Alertas de amigos y hermandad en línea")
    set("Friend/Guild Notifier (Settings > Look)", "Notificador de amigos/hermandad (Ajustes > Aspecto)")
    set("Game default", "Predeterminado del juego")
    set("Goals (on the minimized bar)", "Metas (en la barra minimizada)")
    set("Graphics quality", "Calidad gráfica")
    set("Hide names on screen", "Ocultar nombres en pantalla")
    set("Hover tooltips on the Eagle map", "Tooltips al pasar el ratón en el mapa Eagle")
    set("Hover tooltips on the HUD map", "Tooltips al pasar el ratón en el mapa del HUD")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "Cuánto tiempo sin cambios en la barra antes de desvanecerse. Solo se usa con Desvanecer al estar inactivo.")
    set("Idle time: %s", "Tiempo inactivo: %s")
    set("Inventory and session summary", "Resumen del inventario y la sesión")
    set("Item icon on chips", "Icono de objeto en las fichas")
    set("Item tooltip", "Tooltip de objeto")
    set("Items looted", "Objetos recogidos")
    set("Keep window visible", "Mantener la ventana visible")
    set("Layer 1", "Capa 1")
    set("Leave now", "Salir ahora")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "Clic izquierdo: siguiente sonido. Clic derecho: sonido anterior. Cada clic reproduce el sonido.")
    set("Likely ready", "Probablemente listo")
    set("Look preset", "Preajuste de aspecto")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "Une los puntos cercanos del mismo recurso en un solo marcador y muestra el tamaño del grupo.")
    set("Minimize settings (right-click the - button in the main window)", "Ajustes de minimizado (clic derecho en el botón - de la ventana principal)")
    set("Mob and NPC tooltip hides after a delay", "El tooltip de mob y NPC se oculta tras un retardo")
    set("Mobs killed", "Mobs derrotados")
    set("Move soft-target indicator", "Mover indicador de objetivo blando")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "Silenciar o activar el sonido de ping y la voz de Amigos / Hermandad")
    set("N ready", "N listos")
    set("Name is online", "El nombre está en línea")
    set("Nodes per group", "Nodos por grupo")
    set("Nothing new or changed since the mark.", "Nada nuevo ni cambiado desde la marca.")
    set("Notifications and sounds", "Notificaciones y sonidos")
    set("Open map", "Abrir mapa")
    set("Open or close the friends' health window.", "Abre o cierra la ventana de salud de amigos.")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "Abre los ajustes de GTMouse: vista con ratón, sensibilidad y ayudas del cursor.")
    set("Page %d of %d", "Página %d de %d")
    set("Player arrow", "Flecha del jugador")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "Reproduce un sonido al recibir un susurro. El sonido se elige en Aspecto")
    set("Pop-up and sound when someone signs on or off", "Ventana emergente y sonido cuando alguien se conecta o desconecta")
    set("Pulse ready nodes", "Pulsar nodos listos")
    set("Ready nodes only", "Solo nodos listos")
    set("Ready-node markers", "Marcadores de nodos listos")
    set("Repeat every", "Repetir cada")
    set("Reset position", "Restablecer posición")
    set("Reset this tab", "Restablecer esta pestaña")
    set("Route skill-ups", "Rutas de subida de habilidad")
    set("Ring segments", "Segmentos del anillo")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "La línea de ruta está desactivada. Activa Nav > Ruta > Dibujar ruta en el mapa.")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "Ruta solo a ubicaciones con al menos seis recolecciones observadas. Las ubicaciones importadas no visitadas no están verificadas.")
    set("Show circles for all tracked items", "Mostrar círculos para todos los objetos rastreados")
    set("Show each item's icon in its map pin label.", "Muestra el icono de cada objeto en la etiqueta del marcador.")
    set("Show item icons on pins", "Mostrar iconos de objetos en los marcadores")
    set("Show my arrow on the map", "Mostrar mi flecha en el mapa")
    set("Show or hide all ready-node circles on the HUD map.", "Muestra u oculta todos los círculos de nodos listos en el mapa del HUD.")
    set("Show or hide the main window", "Mostrar u ocultar la ventana principal")
    set("Show ready-node circles", "Mostrar círculos de nodos listos")
    set("Shows a map during Eagle Eye and similar spells", "Muestra un mapa durante Ojo de Águila y hechizos similares")
    set("Size: %s", "Tamaño: %s")
    set("Skill-up colours:", "Colores de subida de habilidad:")
    set("Slash commands", "Comandos slash")
    set("Smart nearby clusters", "Grupos cercanos inteligentes")
    set("Soft-target indicator", "Indicador de objetivo blando")
    set("Sort by urgency", "Ordenar por urgencia")
    set("Summary frame opacity: %s", "Opacidad del marco de resumen: %s")
    set("Switch to the Groups frame", "Cambiar al marco de grupos")
    set("Switch to the normal bar", "Cambiar a la barra normal")
    set("The main window", "La ventana principal")
    set("There is no loot", "No hay botín")
    set("There is no loot.", "No hay botín.")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "Rastrea la habilidad de Herboristería o Minería, encuentra zonas conocidas y consulta la guía de hierbas / minerales.")
    set("Tracking button on HUD", "Botón de seguimiento en el HUD")
    set("Tracking button size", "Tamaño del botón de seguimiento")
    set("Turn it on / off", "Activar / desactivar")
    set("Unit tooltip timer", "Temporizador del tooltip de unidad")
    set("Use confirmed locations only", "Usar solo ubicaciones confirmadas")
    set("Welcome to GatherTimes", "Bienvenido a GatherTimes")
    set("What's new", "Novedades")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "Al cambiar de zona, o entrar en un pueblo, ciudad o posada, se borran todos los temporizadores y sonidos/alertas pendientes. Los tiempos aprendidos se conservan. Desactivado por defecto.")
    set("Whisper sound", "Sonido de susurro")
    set("Your arrow (body position) on the Eagle map", "Tu flecha (posición del cuerpo) en el mapa Eagle")
    set("Zone level %d-%d", "Nivel de zona %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "Qué tecla hace que el mapa del HUD use el ratón para los tooltips. Haz clic para cambiar: auto, ctrl, shift, always.")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "Activado: en la tarjeta de Grupos (botón G), un clic izquierdo en una ficha cierra la tarjeta y muestra la barra normal. Desactivado: la tarjeta sigue abierta.")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "Activado: la barra minimizada se desvanece cuando ningún grupo cambia de estado (listo, esperando, inactivo) durante el tiempo indicado abajo. Un cambio en la barra o el ratón sobre ella la devuelve.")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "Activado: suena un sonido cuando un ping de casa o mundo visible se pone en rojo (500 ms o más), y se repite tras el tiempo indicado abajo.")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "Activado: si se muestran varios objetos, cada ficha empieza con el icono de ese objeto, p. ej. [icono] G1. Desactivado: las fichas solo muestran Gx.")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "Activado: los nodos listos reciben un anillo que crece y se desvanece en el color del objeto. Desactivado: un círculo pequeño y fijo.")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "Activado: muestra círculos de nodos listos para cada hierba y mineral activado, aunque la ventana principal esté filtrada a objetos seleccionados. Desactivado: sigue la selección actual.")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "Activado: tu flecha permanece en el centro del mapa Eagle, para ver dónde está tu cuerpo y hacia dónde mira mientras el águila explora. Los nodos y anillos se miden desde este punto.")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "Qué tan sólido es el fondo del marco de resumen de XP (botón XP activado, luego el botón G). Bájalo para ver el juego a través. El texto sigue completamente legible.")
    set("Reset", "Restablecer")
    set("Popup", "Emergente")
    set("Pet", "Mascota")
    set("pet", "mascota")
    set("Ring 1", "Anillo 1")
    set("Ring 2", "Anillo 2")
end
