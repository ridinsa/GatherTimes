-- ptBR.lua : Português (Brasil)
-- Key = the English text used in the code, value = the Portuguese text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Texts that sit on buttons / tabs / table headers are kept SHORT on purpose (the buttons are only ~54 px wide);
-- anything that is still too wide is shrunk automatically by GT.FitText (UI/Style.lua).
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.ptBR = {
    -- ===== main window / buttons =====
    ["Timers"] = "Temporizadores",
    ["Nodes"] = "Pontos",
    ["Nav"] = "Nav",
    ["Timing"] = "Tempos",
    ["Settings"] = "Opções",
    ["Help"] = "Ajuda",
    ["Minimap HUD"] = "HUD minimapa",
    ["How to use GatherTimes"] = "Como usar o GatherTimes",
    ["All checked"] = "Todos marcados",
    ["Click again!"] = "Clique de novo!",

    -- ===== main table =====
    ["Group"] = "Grupo",
    ["Status"] = "Status",
    ["Timer"] = "Timer",
    ["Idle"] = "Inativo",
    ["Ready"] = "Pronto",
    ["Waiting"] = "Espera",
    ["up"] = "prontos",
    ["%d items, %d groups, %d spots"] = "%d itens, %d gr., %d locais",
    ["%d groups, %d spots"] = "%d gr., %d locais",
    ["No %s spots learned in this zone yet."] = "Nenhum local de %s aprendido nesta zona.",
    ["No spots learned in this zone yet - gather something."] = "Nenhum local aprendido - colete algo.",
    ["scroll for more"] = "role para mais",
    ["In bags: |cffffd100%d|r"] = "Nas bolsas: |cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   No banco: |cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "PRONTO",
    ["%d yd"] = "%d yd",
    ["Next: nothing in range"] = "Próximo: nada ao alcance",
    ["Next: %s%s - %s - %d yd"] = "Próximo: %s%s - %s - %d yd",
    ["Left-click: TomTom waypoint"] = "Clique esq.: waypoint TomTom",
    ["Grp"] = "Gr.",
    ["Node"] = "Ponto",
    ["Time"] = "Tempo",
    ["No active timers - go gather something"] = "Sem timers - vá coletar algo",
    ["Clear waypoint"] = "Limpar waypoint",
    ["Reset session"] = "Zerar sessão",
    ["Waypoint cleared."] = "Waypoint removido.",
    ["Session: %dh %02dm"] = "Sessão: %dh %02dm",
    ["%s: %d  (%.0f/hr)"] = "%s: %d  (%.0f/h)",
    ["Total: %d  (%.0f/hr)"] = "Total: %d  (%.0f/h)",
    ["LOW HEALTH %d%%"] = "VIDA BAIXA %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "Padrão",
    ["Raid Warning"] = "Aviso de raide",
    ["Raid W"] = "Raide",
    ["Ready Check"] = "Pronto?",
    ["Ready C"] = "Pronto?",
    ["Alarm"] = "Alarme",
    ["Level Up"] = "Nível",
    ["Map Ping"] = "Ping",
    ["None"] = "Nenhum",
    ["Left / right click to change colour"] = "Clique esq./dir.: mudar cor",
    ["All"] = "Todos",
    ["Herbs"] = "Ervas",
    ["Ore"] = "Minério",
    ["Ores"] = "Minérios",
    ["All nodes"] = "Todos",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "Escolha Ervas ou Minério acima para ajustar os grupos.",
    ["On"] = "On",
    ["Min"] = "Min",
    ["Col"] = "Cor",
    ["Sound"] = "Som",
    ["all zones"] = "todas",
    ["all zones (no data here yet)"] = "todas (sem dados aqui)",
    ["this zone"] = "aqui",
    ["This zone only"] = "Só esta zona",
    ["List all"] = "Listar todos",
    ["Nodes per group: %s"] = "Pontos/grupo: %s",
    ["Nodes up per group (at least): %s"] = "Prontos/grupo (mín.): %s",
    ["Item tooltip on hover"] = "Dica do item ao passar o mouse",
    ["Select All"] = "Marcar todos",
    ["Select None"] = "Desmarcar",
    ["Reset"] = "Zerar",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "%d ponto(s) redefinido(s): tempo, cor e som padrão.",

    -- ===== Nav panel =====
    ["Route"] = "Rota",
    ["Markers"] = "Marcas",
    ["Arrow"] = "Seta",
    ["Only include ready nodes"] = "Só pontos prontos",
    ["Draw route on map"] = "Traçar rota no mapa",
    ["Max route nodes: %s"] = "Máx. pontos: %s",
    ["Time window: %s sec"] = "Janela: %s s",
    ["Build route"] = "Criar rota",
    ["Next step"] = "Próximo",
    ["Clear route"] = "Limpar",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "Escolha um recurso ou todos os ativos. Cria uma rota pelos timers ativos. A seta automática precisa do TomTom.",
    ["Show spawn pins on map and minimap"] = "Marcas no mapa e minimapa",
    ["Show group labels (G1, G2...)"] = "Rótulos de grupo (G1, G2...)",
    ["Refresh pins"] = "Atualizar",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "As marcas indicam locais memorizados. O número G é o mesmo da lista de Timers.",
    ["Use TomTom integration"] = "Usar TomTom",
    ["Auto-set waypoint to nearest node"] = "Waypoint auto p/ mais próximo",
    ["Arrow distance threshold: %s yd"] = "Distância da seta: %s yd",
    ["Waypoint to nearest"] = "Ao mais próximo",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "Precisa do TomTom. Aponta para o ponto ativo mais próximo no alcance e segue a rota.",
    ["Route:"] = "Rota:",
    ["No node in range."] = "Nenhum ponto ao alcance.",
    ["TomTom waypoint set to %s (%d yd)"] = "Waypoint TomTom definido em %s (%d yd)",
    ["Map / minimap pins refreshed."] = "Marcas do mapa / minimapa atualizadas.",
    ["No route planned"] = "Sem rota",
    ["Step %d/%d, %.0f yd total"] = "Passo %d/%d, %.0f yd",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "Otimizador de rota: são necessários 2 pontos. Achados: %d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "Rota criada: %d pontos, distância total %.0f yd",
    ["Route step %d/%d: %s (%d yd)"] = "Passo %d/%d: %s (%d yd)",
    ["No route planned. Use Nav > Build route"] = "Sem rota. Use Nav > Criar rota",
    ["Route complete! Use Nav > Build route for a new route."] = "Rota concluída! Use Nav > Criar rota para uma nova.",
    ["Route cleared."] = "Rota removida.",
    ["TomTom is not installed, or the TomTom option is off."] = "O TomTom não está instalado ou a opção TomTom está desligada.",
    ["unchecked"] = "não verificado",

    -- ===== Timing panel =====
    ["Now"] = "Atual",
    ["Learned (n)"] = "Aprend. (n)",
    ["Taken"] = "Vazio",
    ["%.1f min"] = "%.1f min",
    ["One shared timer per group"] = "Um timer por grupo",
    ["Detect empty nodes (taken by someone)"] = "Detectar pontos vazios (pegos)",
    ["Use game messages (\"someone is using that\")"] = "Usar msgs do jogo (\"em uso\")",
    ["Auto-adjust learned times"] = "Ajustar automaticamente os tempos aprendidos",
    ["Learned times:"] = "Tempos aprendidos:",
    ["Per item"] = "Por item",
    ["Per zone"] = "Por zona",
    ["Apply all faster"] = "Aplicar mais rápidos",
    ["%d respawn time(s) updated."] = "%d tempo(s) de respawn atualizado(s).",
    ["Learned timing data cleared."] = "Dados de tempo aprendidos apagados.",

    -- ===== Settings panel =====
    ["General"] = "Geral",
    ["Display"] = "Exibição",
    ["Tools"] = "Ferram.",
    ["Alerts"] = "Alertas",
    ["World map"] = "Mapa-múndi",
    ["On-screen alert when ready"] = "Alerta na tela quando pronto",
    ["Alert range: %s"] = "Alcance do alerta: %s",
    ["any distance"] = "ilimitado",
    ["off"] = "off",
    ["Low health warning (Hardcore)"] = "Aviso de vida baixa (Hardcore)",
    ["Warn below: %s"] = "Avisar abaixo de: %s",
    ["Node offset while gathering: %s"] = "Desvio do ponto ao coletar: %s",
    ["Ready status lasts: %s"] = "Duração do Pronto: %s",
    ["%d sec"] = "%d s",
    ["%d min"] = "%d min",
    ["%d min %d sec"] = "%d min %d s",
    ["Right-click a spot: group menu"] = "Clique dir. no local: menu de grupo",
    ["Test alert"] = "Testar alerta",
    ["Reset timers"] = "Zerar timers",
    ["Timer data wiped (your settings are kept)."] = "Dados de timers apagados (configurações mantidas).",
    ["Map text size (all nodes, minimap + world map): %s"] = "Texto dos mapas (minimapa + mundo): %s",
    ["Window size: %s"] = "Tamanho da janela: %s",
    ["See-through while moving"] = "Transparente em movimento",
    ["Window visibility while moving: %s"] = "Visibilidade em movimento: %s",
    ["Keep windows visible"] = "Manter janelas visíveis",
    ["Alert when chat announces maintenance"] = "Alerta ao anunciarem manutenção",
    ["Maintenance flash colour: %s"] = "Cor do flash de manutenção: %s",
    ["Alert time: %s"] = "Tempo do alerta: %s",
    ["Red"] = "Vermelho",
    ["Blue"] = "Azul",
    ["Green"] = "Verde",
    ["Yellow"] = "Amarelo",
    ["Magenta"] = "Magenta",
    ["Cyan"] = "Ciano",
    ["Orange"] = "Laranja",
    ["Language:"] = "Idioma:",
    ["Import is already running."] = "A importação já está em andamento.",
    ["Import started... (this runs in the background, the game stays usable)"] = "Importação iniciada... (roda em segundo plano, o jogo continua utilizável)",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "A biblioteca %s foi carregada depois do GatherTimes. Digite /reload para que distâncias e marcadores do mapa funcionem.",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "Biblioteca ausente: %s. Sem ela, distâncias, sugestões de rota, avisos de \"saia agora\" e marcadores do mapa não funcionam. Instale o addon HereBeDragons (ou qualquer addon que o inclua) e digite /reload.",
    ["ERROR in %s (details: Settings > Tools)"] = "ERRO em %s (detalhes: Configurações > Ferramentas)",
    ["HUD module not loaded"] = "Módulo HUD não carregado",
    ["Loot debug ON"] = "Depuração de saque LIGADA",
    ["Loot debug OFF"] = "Depuração de saque DESLIGADA",
    ["Left-click"] = "Clique esquerdo",
    ["Right-click"] = "Clique direito",
    ["Toggle the HUD"] = "Ligar/desligar o HUD",
    ["HUD settings"] = "Configurações do HUD",
    ["HUD is on"] = "O HUD está ligado",
    ["HUD is off"] = "O HUD está desligado",
    ["Open / close the guide"] = "Abrir / fechar o guia",
    ["Import GatherMate2"] = "Importar GatherMate2",
    ["Clear learned spawns"] = "Limpar locais",
    ["Learned spawn points cleared."] = "Pontos de spawn aprendidos apagados.",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "Log de erros (clique, Ctrl+A, Ctrl+C)",
    ["(no errors)"] = "(sem erros)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (carregado %d vezes)",
    ["Map pins: %s   Distance lib: %s"] = "Marcas: %s   Lib distância: %s",
    ["MISSING"] = "AUSENTE",
    ["found"] = "encontrado",
    ["not found"] = "não encontrado",
    ["Spawn points: %d (%d imported)"] = "Pontos de spawn: %d (%d importados)",
    ["Timers: %d running, %d ready"] = "Timers: %d ativos, %d prontos",
    ["This zone:"] = "Esta zona:",
    ["unknown"] = "desconhecida",
    ["  %s: %d spots, %d groups"] = "  %s: %d locais, %d gr.",
    ["  ... and %d more"] = "  ... e mais %d",
    ["  no learned spots here yet"] = "  nenhum local aprendido aqui",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "Saia agora: %s%s pronto em %d:%02d",
    ["%s%s - spot nearby"] = "%s%s - local próximo",
    ["SERVER MAINTENANCE"] = "MANUTENÇÃO DO SERVIDOR",

    -- ===== item tooltip =====
    ["Item ID"] = "ID do item",
    ["Icon ID"] = "ID do ícone",
    ["Stack size"] = "Tam. da pilha",
    ["In bags"] = "Nas bolsas",
    ["In bank"] = "No banco",
    ["Vendor price"] = "Preço de venda",
    ["Auction price"] = "Preço no leilão",
    ["Auction"] = "Leilão",
    ["Gathering"] = "Coleta",
    ["Skill-ups"] = "Ganhos de perícia",
    ["Your skill"] = "Sua perícia",
    ["Respawn"] = "Reaparecimento",
    ["Spots known"] = "Locais conhecidos",
    ["Gathered this session"] = "Coletado na sessão",
    ["loading..."] = "carregando...",
    ["none"] = "nenhum",
    ["no price addon"] = "sem addon de preços",
    ["not learned"] = "não aprendido",
    ["learned"] = "aprendido",
    ["%d  (%d here, %d groups)"] = "%d  (%d aqui, %d grupos)",
    ["Alchemy"] = "Alquimia",
    ["Smelts into"] = "Funde em",
    ["  +%d more"] = "  +%d mais",
    ["Mining"] = "Mineração",
    ["Herbalism"] = "Herborismo",
    ["red"] = "vermelho",
    ["orange"] = "laranja",
    ["yellow"] = "amarelo",
    ["green"] = "verde",
    ["grey"] = "cinza",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "Tempo de respawn de %s atualizado para %.1f min (aprendido).",
    ["%s: someone else took the node here - timer started."] = "%s: outra pessoa pegou o ponto - timer iniciado.",
    ["%s spot looks empty - estimated timer started (~)."] = "O local de %s parece vazio - timer estimado iniciado (~).",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d: %d/%d locais verificados, nenhum ponto ainda.",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d: %d pontos estavam prontos ao mesmo tempo - o grupo agora segue %d timers.",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "O GatherMate2 não está carregado. Instale e ative primeiro o GatherMate2 (Classic) e o GatherMate2_Data.",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "Nenhum dado do GatherMate2 encontrado. Instale o GatherMate2_Data, abra /gathermate, vá em Import e importe os dados de herborismo e mineração.",
    ["no map here"] = "sem mapa aqui",
    ["%s: %d added, %d already known"] = "%s: %d adicionados, %d já conhecidos",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "Nenhum ponto correspondente. Confira se os dados foram importados em /gathermate.",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "Nenhum ponto correspondente nesta zona. Confira se os dados foram importados em /gathermate.",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "Importação concluída: %d novos pontos de spawn, %d dos seus locais antigos unidos a posições exatas.",
    ["This spot is empty"] = "Este local está vazio",
    ["Group taken by someone"] = "Grupo pego por alguém",
    ["Move this spot to group:"] = "Mover local para o grupo:",
    ["New"] = "Novo",
    ["This group already has a running timer."] = "Este grupo já tem um timer ativo.",
    ["No learned spot here to edit."] = "Nenhum local aprendido para editar aqui.",
    ["%s spot moved from G%s to G%d."] = "Local de %s movido de G%s para G%d.",
    ["no active timers"] = "nenhum timer ativo",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "Mapa",
    ["Overlay"] = "Anéis",
    ["Track"] = "Rastro",
    ["Options"] = "Opções",
    ["Profile"] = "Perfil",
    ["Minimap"] = "Minimapa",
    ["Keybinding"] = "Atalho",
    ["Rings"] = "Anéis",
    ["Compass"] = "Bússola",
    ["While the HUD is on"] = "HUD ligado",
    ["While the HUD is off"] = "HUD desligado",
    ["Behaviour"] = "Comport.",
    ["Minimap addons"] = "Addons do minimapa",
    ["Diagnostics (chat output)"] = "Diagnóstico (chat)",
    ["Profiles"] = "Perfis",
    ["HUD size: %s"] = "Tamanho do HUD: %s",
    ["Map opacity: %s"] = "Opacidade do mapa: %s",
    ["Minimap zoom: %s"] = "Zoom do minimapa: %s",
    ["Offset X: %s"] = "Desvio X: %s",
    ["Offset Y: %s"] = "Desvio Y: %s",
    ["Ring radius: %s"] = "Raio do anel: %s",
    ["Second ring: %s"] = "Segundo anel: %s",
    ["Ring thickness: %s"] = "Espessura do anel: %s",
    ["Ring smoothness: %s"] = "Suavidade do anel: %s",
    ["Button size: %s"] = "Tamanho do botão: %s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "Clique num perfil para escolhê-lo ou digite um novo nome (um novo perfil copia o atual). O perfil em uso e «Default» não podem ser excluídos. Os perfis são compartilhados por todos os personagens; cada um lembra o seu.",
    ["Ring colour..."] = "Cor...",
    ["Ring colour"] = "Cor do anel",
    ["Ring 1"] = "Anel 1",
    ["Ring 2"] = "Anel 2",
    ["Clear"] = "Limpar",
    ["Auto"] = "Auto",
    ["HUD button"] = "Botão HUD",
    ["Blizzard"] = "Blizzard",
    ["Info"] = "Info",
    ["Frames"] = "Frames",
    ["Switch / new"] = "Trocar",
    ["Delete profile"] = "Excluir perfil",
    ["Reset profile"] = "Zerar perfil",
    ["OK"] = "OK",
    ["Cancel"] = "Cancelar",
    ["Red: %s"] = "Verm.: %s",
    ["Green: %s"] = "Verde: %s",
    ["Blue: %s"] = "Azul: %s",
    ["Opacity: %s"] = "Opacidade: %s",
    ["Compass letters (N E S W)"] = "Letras da bússola (N L S O)",
    ["Heading readout"] = "Indicador de rumo",
    ["Ready-first gathering readout"] = "Coleta: mostrar nós prontos primeiro",
    ["Show tracking button"] = "Mostrar botão de rastreio",
    ["Rotate map with player"] = "Girar mapa com o jogador",
    ["Show player arrow"] = "Mostrar seta do jogador",
    ["Hide HUD while mounted"] = "Ocultar HUD montado",
    ["Auto-enable with gathering tracking"] = "Auto-ligar com rastreio de coleta",
    ["Hide minimap addon skins / buttons"] = "Ocultar skins de addons do minimapa",
    ["Deep scan for other minimap addons"] = "Busca profunda de addons",
    ["Debug messages"] = "Mensagens de debug",
    ["Not bound"] = "Sem atalho",
    ["Press a key...  (Esc = cancel)"] = "Pressione uma tecla... (Esc = cancelar)",
    ["Cannot change key bindings in combat."] = "Não é possível mudar atalhos em combate.",
    ["Key %s was bound to another action; it now toggles the HUD."] = "A tecla %s tinha outra função; agora liga/desliga o HUD.",
    ["That key cannot be bound."] = "Essa tecla não pode ser usada.",
    ["Detected: %s"] = "Detectado: %s",
    ["Current profile: |cffffff00%s|r"] = "Perfil atual: |cffffff00%s|r",
    ["Created and switched to profile %s"] = "Perfil %s criado e ativado",
    ["Switched to profile %s"] = "Perfil %s ativado",
    ["Select the profile to delete first."] = "Escolha primeiro o perfil a excluir.",
    ["Deleted profile %s"] = "Perfil %s excluído",
    ["Cannot delete: %s"] = "Não foi possível excluir: %s",
    ["The settings panel is unavailable (it failed to build)."] = "Painel de opções indisponível (falha ao criar).",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "Perfil: |cffffff00%s|r. Disponíveis: %s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <nome> troca (um novo nome copia o perfil atual); /gthud profile delete <nome>",
    ["Usage: /gthud profile delete <name>"] = "Uso: /gthud profile delete <nome>",
    ["Click to choose tracking - drag to move"] = "Clique: escolher rastreio - arraste: mover",
    ["Click to choose tracking"] = "Clique: escolher rastreio",
    ["Random Name"] = "Nome aleatório",
    ["Disguise names"] = "Ocultar nomes",
    ["Fake player name"] = "Nome falso do jogador",
    ["Fake pet name"] = "Nome falso do pet",
    ["Randomize Names"] = "Sortear nomes",
    ["Apply"] = "Aplicar",
    ["Open / close Random Name"] = "Abrir / fechar Nome aleatório",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "Ainda não há dados de rendimento por zona. Colete alguns pontos primeiro.",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "Rendimento das zonas: %d de %d zonas (ordenadas por coletas registradas)",
    ["Value: %s  (%s/hr)"] = "Valor: %s  (%s/h)",
    ["%d item type(s) without a price, not in Value"] = "%d tipo(s) de item sem preço, fora do Valor",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "Nada contado ainda. Saqueie uma erva ou minério e digite /gt debug para ver o que o addon detecta.",
    ["Spot note"] = "Nota do ponto",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "O limite de pontos (%d) foi atingido: %d pontos importados antigos que você nunca visitou foram removidos.",
    ["Import spots"] = "Importar pontos",
    ["Left-click to open or close"] = "Clique esquerdo para abrir ou fechar",
    ["Configure GatherTimes"] = "Configurar o GatherTimes",
    ["Open / close Settings"] = "Abrir / fechar Configurações",
    ["Minimize"] = "Minimizar",
    ["Shrink to a small info bar"] = "Reduzir a uma pequena barra de informações",
    ["+%d more"] = "+%d mais",
    ["Restore"] = "Restaurar",
    ["Minimized"] = "Minimizado",
    ["Session summary"] = "Resumo da sessão",
    ["Select all"] = "Selecionar tudo",
    ["Ctrl+C copies"] = "Ctrl+C copia",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "Minutos. Amostras: laranja <5, amarelo 5-9, verde 10+. Tempo aprendido verde = mais rápido.",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "Atualiza os timers de reaparecimento quando a estimativa aprendida for pelo menos 5% mais rápida que o timer atual.",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "Apaga as amostras de reaparecimento aprendidas e as contagens de pontos vazios de todos os recursos. Suas configurações atuais de timer não mudam.",
    ["Changing the interface language reloads the UI."] = "Mudar o idioma da interface recarrega a UI.",
    ["Frame skin:"] = "Tema da janela:",
    ["Font:"] = "Fonte:",
    ["All enabled resources"] = "Todos os recursos ativados",
    ["Ready alerts enabled for this resource"] = "Alertas de pronto ativados para este recurso",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "Se ativado, passar o mouse sobre o nome de um recurso mostra todos os detalhes do item. Desative para mostrar só o nome e a habilidade de coleta necessária.",
    ["Debug report"] = "Relatório de depuração",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "Clique no texto, pressione Ctrl+A, depois Ctrl+C, e cole no seu relatório de bug.",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (janela)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (total de saque por zona)   /gt yield current  (só a zona atual)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (HUD do minimapa, /gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (reduz a janela a uma barra superior ou a restaura)   /gt dock  (a barra empurra os quadros do jogo para baixo: on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (compartilhe seus pontos com um amigo)   /gt report  (relatório de depuração)",
    ["Random colour"] = "Cor aleatória",
    ["Copy debug report"] = "Copiar relatório de depuração",
    ["Export my spots"] = "Exportar meus pontos",
    ["Other items: %d  (%d types)"] = "Outros itens: %d  (%d tipos)",
    ["  +%d more item types"] = "  +%d tipos de item",
    ["Checked items listed; Value counts all loot"] = "Itens marcados são listados; o valor conta todo o saque",
    ["A group on the minimized bar blinks when its timer is at or below this many seconds. 0 turns the blinking off."] = "O grupo na barra minimizada pisca com esse tempo ou menos; 0 desativa.",
    ["Adjust the Random Name window background opacity."] = "Ajuste a opacidade do fundo da janela de Nome Aleatório.",
    ["Always show minimized panel"] = "Sempre mostrar o painel minimizado",
    ["Auto-advance arrow to next route node"] = "Avançar a seta automaticamente para o próximo ponto da rota",
    ["Automatically point to the next route stop when you reach the current one."] = "Aponta automaticamente para a próxima parada da rota quando você chegar à atual.",
    ["Bar"] = "Barra",
    ["Bar opacity: %s"] = "Opacidade da barra: %s",
    ["Change GatherTimes' interface language. The UI reloads to apply the change."] = "Altera o idioma da interface do GatherTimes. A interface é recarregada para aplicar a mudança.",
    ["Chips"] = "Chips",
    ["Choose how long a timer stays marked READY before it returns to idle."] = "Escolha por quanto tempo um timer fica marcado como PRONTO antes de voltar a ocioso.",
    ["Choose how long on-screen alerts remain visible."] = "Escolha por quanto tempo os alertas na tela ficam visíveis.",
    ["Choose the color theme used by GatherTimes windows and themed tooltips."] = "Escolha o tema de cores usado pelas janelas do GatherTimes e pelas dicas temáticas.",
    ["Choose the flash color used by the maintenance warning."] = "Escolha a cor do piscar usada no aviso de manutenção.",
    ["Choose the font used for GatherTimes text."] = "Escolha a fonte usada no texto do GatherTimes.",
    ["Close"] = "Fechar",
    ["Compact chips"] = "Chips compactos",
    ["Dots for other items"] = "Pontos para outros itens",
    ["Draw the planned route on the world map."] = "Desenha a rota planejada no mapa do mundo.",
    ["Fade"] = "Esmaecer",
    ["Fade in combat"] = "Esmaecer em combate",
    ["Fade when mouse is away"] = "Esmaecer quando o mouse estiver fora",
    ["Favor resources you have less of in your bags when choosing route stops."] = "Priorizar recursos que você tem em menor quantidade nas bolsas ao escolher paradas da rota.",
    ["Faded opacity: %s"] = "Opacidade esmaecida: %s",
    ["Font"] = "Fonte",
    ["Font size: %s"] = "Tamanho da fonte: %s",
    ["Frame skin"] = "Estilo da moldura",
    ["Hide idle groups"] = "Ocultar grupos ociosos",
    ["Hide name in bag header"] = "Ocultar nome no cabeçalho da bolsa",
    ["Hide party / raid names"] = "Ocultar nomes de grupo / raide",
    ["Hide spawn pins for locations you have gathered from during this session."] = "Ocultar pinos de spawn dos locais que você coletou nesta sessão.",
    ["Hide spots gathered this session"] = "Ocultar pontos coletados nesta sessão",
    ["Hide the names of party and raid members in supported UI locations."] = "Oculta os nomes dos membros de grupo e raide nos locais de interface compatíveis.",
    ["Hide timers and map pins for resources outside your current zone. The Timing panel follows this too."] = "Oculta timers e pinos do mapa de recursos fora da sua zona atual. O painel de Tempos segue esta opção.",
    ["Hide your character name in supported bag-addon headers."] = "Oculta o nome do seu personagem em cabeçalhos compatíveis de addons de bolsa.",
    ["How solid the background of the minimized bar is. Lower it to see the game through the bar. The text stays fully readable."] = "Quão sólido é o fundo da barra minimizada. Diminua para ver o jogo através da barra; o texto continua legível.",
    ["How visible the whole bar is while it is faded (see the two fade options above). Only used when one of them is on."] = "Quão visível a barra inteira fica quando esmaecida (veja as duas opções de esmaecer acima). Usado só quando uma delas está ativa.",
    ["Ignore ready alerts for nodes closer than this distance. Zero disables the minimum."] = "Ignora alertas de prontidão para pontos mais próximos do que esta distância. Zero desativa o mínimo.",
    ["Import"] = "Importar",
    ["Include only nodes that are ready now; turn this off to include nodes ready by arrival."] = "Inclui apenas pontos prontos agora; desative para incluir pontos prontos ao chegar.",
    ["Keep a TomTom waypoint set to the nearest enabled node within the distance threshold."] = "Mantém um marcador do TomTom no ponto ativo mais próximo dentro da distância definida.",
    ["Keep the GatherTimes window open when pressing Escape."] = "Mantém a janela do GatherTimes aberta ao pressionar Esc.",
    ["Language"] = "Idioma",
    ["Make the window semi-transparent while you drag it; it becomes solid when you hover over it."] = "Deixa a janela semitransparente enquanto você a arrasta; ela fica sólida quando o mouse passa por cima.",
    ["Maximum distance from a node for its ready alert. Zero allows any distance."] = "Distância máxima de um ponto para o seu alerta de prontidão. Zero permite qualquer distância.",
    ["Minimap HUD On/Off"] = "Ligar/desligar HUD do minimapa",
    ["Minimized summary: show all items"] = "Resumo minimizado: mostrar todos os itens",
    ["Minimum alert distance: %s"] = "Distância mínima do alerta: %s",
    ["Off: a reload or new login continues the session you were in. On: every login starts a fresh session. Reset session (Timers panel) always starts a new one."] = "Desligado: um /reload ou novo login continua a sessão em que você estava. Ligado: cada login começa uma sessão nova.",
    ["On: after you open the addon (minimap button or /gt), the minimized bar stays on screen: while the main window and the other windows are open, and after you close them. Nothing is shown after a reload until you open the addon. Off: the bar appears only when you click the \"-\" button in the main window."] = "Ligado: depois de abrir o addon (botão do minimapa ou /gt), a barra minimizada permanece na tela. Desligado: ela some quando você fecha a janela principal.",
    ["On: each chip on the minimized bar shows only the coloured edge, the short group label (G2) and the timer, so many more chips fit before \"+N more\". The colour tells you which item it is. Off: the full group name."] = "Ligado: cada chip na barra minimizada mostra só a borda colorida, o rótulo curto do grupo (G2) e o timer, para caber mais chips.",
    ["On: the XP button sits right after the dropdown on the minimized bar. Click it to show the hero and pet XP information in one line instead of the gathering timers. Off: the button is hidden and XP mode is off."] = "Ligado: o botão de XP fica logo após o menu suspenso na barra minimizada. Clique nele para mostrar as informações de XP de herói e mascote em uma linha, em vez dos timers de coleta.",
    ["On: the chips on the minimized bar are sorted by soonest ready (READY first, then the shortest timer), so the most useful chips are always visible instead of hiding behind \"+N more\". Off: the chips follow the table's order."] = "Ligado: os chips da barra minimizada são ordenados pelo mais próximo de ficar pronto (PRONTO primeiro, depois o timer mais curto). Desligado: os chips seguem a ordem da tabela.",
    ["On: the gold tooltip of the minimized bar lists every item. Off: it lists only the items ticked in the Nodes panel. The gold value always counts everything you loot."] = "Ligado: a dica de ouro da barra minimizada lista todos os itens. Desligado: lista só os itens marcados no painel de Pontos. O valor do ouro sempre conta tudo que você saqueou.",
    ["On: the minimized bar fades whenever the mouse is not over it, and comes back when you move the mouse onto it."] = "Ligado: a barra minimizada esmaece sempre que o mouse não estiver sobre ela e volta quando você move o mouse para cima dela.",
    ["On: the minimized bar fades while you are in combat. Hover the mouse over it to see it fully."] = "Ligado: a barra minimizada esmaece durante o combate. Passe o mouse sobre ela para vê-la por completo.",
    ["On: the minimized bar shows only groups that are running or ready. Groups with no timer (Idle) are left out. Off: every known group is shown."] = "Ligado: a barra minimizada mostra só os grupos em andamento ou prontos. Grupos sem timer (Ocioso) ficam de fora. Desligado: todos os grupos conhecidos aparecem.",
    ["On: the progress bar under a waiting chip is white, turns yellow at 60 seconds and red at 15 seconds. Off: it keeps the status colour."] = "Ligado: a barra de progresso sob um chip em espera fica branca e vira amarela aos 60 segundos e vermelha aos 15 segundos. Desligado: mantém a cor do status.",
    ["Only show timers and pins of the zone I am in"] = "Mostrar apenas timers e pinos da zona em que estou",
    ["Opacity"] = "Opacidade",
    ["Prioritize low-inventory resources"] = "Priorizar recursos com pouco estoque na bolsa",
    ["Random level range"] = "Faixa de nível aleatório",
    ["Random level range: 1-%s"] = "Faixa de nível aleatório: 1-%s",
    ["Replace your character name with a random or custom name in supported UI locations."] = "Substitui o nome do seu personagem por um nome aleatório ou personalizado nos locais de interface compatíveis.",
    ["Resize the GatherTimes window."] = "Redimensiona a janela do GatherTimes.",
    ["Resize the minimized bar. The main window keeps its own size."] = "Redimensiona a barra minimizada. A janela principal mantém o próprio tamanho.",
    ["Set the health percentage that triggers the Hardcore low-health warning."] = "Define a porcentagem de vida que dispara o aviso de vida baixa do Hardcore.",
    ["Set the highest level used when generating a random character level."] = "Define o nível mais alto usado ao gerar um nível aleatório de personagem.",
    ["Set the text size for node labels on both the minimap and world map."] = "Define o tamanho do texto dos rótulos dos pontos no minimapa e no mapa do mundo.",
    ["Set the window opacity while moving when see-through mode is enabled."] = "Define a opacidade da janela enquanto ela é movida, quando o modo semitransparente está ativo.",
    ["Scale the text of the GatherTimes windows. Map and minimap text has its own size (Display tab)."] = "Ajusta o tamanho do texto das janelas do GatherTimes. O texto do mapa e do minimapa tem tamanho próprio (aba Tela).",
    ["Show a visual warning when a game chat message announces server maintenance."] = "Mostra um aviso visual quando uma mensagem do chat do jogo anuncia manutenção do servidor.",
    ["Show a warning when your health drops below the selected threshold on Hardcore characters."] = "Mostra um aviso quando sua vida cai abaixo do limite escolhido em personagens Hardcore.",
    ["Show an on-screen alert when a resource respawn timer finishes. Turning it on shows a sample alert."] = "Mostra um alerta na tela quando o timer de respawn de um recurso termina. Ao ligar, aparece um alerta de exemplo.",
    ["Show each spawn group's label on map pins and in the Timers list."] = "Mostra o rótulo de cada grupo de spawn nos pinos do mapa e na lista de Timers.",
    ["Show remembered herb and ore locations on the world map and minimap."] = "Mostra os locais de ervas e minérios já registrados no mapa do mundo e no minimapa.",
    ["Show small unlabeled dots for other remembered resources on the map."] = "Mostra pequenos pontos sem rótulo para outros recursos registrados no mapa.",
    ["Show summary"] = "Mostrar resumo",
    ["Show the GatherTimes spot actions menu when you right-click a map or minimap spot."] = "Mostra o menu de ações dos pontos do GatherTimes quando você clica com o botão direito em um ponto do mapa ou do minimapa.",
    ["Show the on-screen direction arrow pointing to your current target."] = "Mostra na tela a seta de direção apontando para o seu alvo atual.",
    ["Urgency within each item"] = "Urgência dentro de cada item",
    ["Start a new session at login"] = "Iniciar uma nova sessão ao entrar",
    ["Stock target: %s"] = "Meta de estoque: %s",
    ["Urgency colors"] = "Cores de urgência",
    ["Use TomTom for navigation waypoints. Turning this off clears GatherTimes waypoints."] = "Usa o TomTom para os marcadores de navegação. Desligar isso limpa os marcadores do GatherTimes.",
    ["Bar size: %s"] = "Tamanho da barra: %s",
    ["Blink warning: %s"] = "Aviso de piscar: %s",
    ["Look"] = "Aparência",
}

-- Translation review (2nd batch): texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.ptBR
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "Hora do alerta")
    set("All default", "Tudo padrão")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "Todas as ervas e minérios: habilidade necessária, melhores zonas e abrir uma zona no mapa. Clique de novo para voltar.")
    set("Always show", "Sempre mostrar")
    set("Applies after /reload", "Aplica após /reload")
    set("Arrow, performance, compact map and hover", "Seta, desempenho, mapa compacto e hover")
    set("Auto-fit zoom", "Zoom automático")
    set("Auto-fit zoom to the nearest ready node", "Zoom automático ao nó pronto mais próximo")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Zoom automático ao nó pronto mais próximo no mapa Eagle")
    set("Bag items: this zone only", "Itens da bolsa: só esta zona")
    set("Best zones (click to open the map)", "Melhores zonas (clique para abrir o mapa)")
    set("Change HUD behaviour.", "Alterar o comportamento do HUD.")
    set("Chips per line: %d", "Chips por linha: %d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "Escolha tipos de recurso com pontos conhecidos na zona atual. A lista é atualizada ao mudar de zona.")
    set("Clear timers and alerts when I change zone", "Limpar temporizadores e alertas ao mudar de zona")
    set("Click a herb or ore for its best zones.", "Clique em uma erva ou minério para ver suas melhores zonas.")
    set("Click again to reset", "Clique de novo para redefinir")
    set("Click: next page", "Clique: próxima página")
    set("Close the card after a click on a chip", "Fechar o cartão após clicar em um chip")
    set("Competition detector", "Detector de concorrência")
    set("Competition warning OFF", "Aviso de concorrência DESLIGADO")
    set("Competition warning ON", "Aviso de concorrência LIGADO")
    set("Drag to move, mouse wheel to resize", "Arraste para mover, roda do mouse para redimensionar")
    set("Drag to move, right-click to reset", "Arraste para mover, clique direito para redefinir")
    set("Distance scale (yards) on the Eagle map", "Escala de distância (jardas) no mapa Eagle")
    set("Eagle map rotates with the camera", "O mapa Eagle gira com a câmera")
    set("Eagle map size", "Tamanho do mapa Eagle")
    set("Eagle map zoom", "Zoom do mapa Eagle")
    set("Export and import your spots as text", "Exporte e importe seus pontos como texto")
    set("Fade when idle", "Desvanecer quando ocioso")
    set("Farm next", "Coletar em seguida")
    set("Farm this", "Coletar este")
    set("Friend and guild online alerts", "Alertas de amigos e guilda online")
    set("Friend/Guild Notifier (Settings > Look)", "Notificador de amigos/guilda (Configurações > Aparência)")
    set("Game default", "Padrão do jogo")
    set("Goals (on the minimized bar)", "Metas (na barra minimizada)")
    set("Graphics quality", "Qualidade gráfica")
    set("Hide names on screen", "Ocultar nomes na tela")
    set("Hover tooltips on the Eagle map", "Dicas ao passar o mouse no mapa Eagle")
    set("Hover tooltips on the HUD map", "Dicas ao passar o mouse no mapa do HUD")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "Quanto tempo sem mudanças na barra antes de desvanecer. Usado apenas com Desvanecer quando ocioso.")
    set("Idle time: %s", "Tempo ocioso: %s")
    set("Inventory and session summary", "Resumo do inventário e da sessão")
    set("Item icon on chips", "Ícone do item nos chips")
    set("Item tooltip", "Dica do item")
    set("Items looted", "Itens saqueados")
    set("Keep window visible", "Manter a janela visível")
    set("Layer 1", "Camada 1")
    set("Leave now", "Sair agora")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "Clique esquerdo: próximo som. Clique direito: som anterior. Cada clique toca o som.")
    set("Likely ready", "Provavelmente pronto")
    set("Look preset", "Predefinição de aparência")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "Une pontos próximos do mesmo recurso em um único marcador e mostra o tamanho do grupo.")
    set("Minimize settings (right-click the - button in the main window)", "Configurações de minimizar (clique direito no botão - da janela principal)")
    set("Mob and NPC tooltip hides after a delay", "A dica de mob e NPC some após um atraso")
    set("Mobs killed", "Mobs derrotados")
    set("Move soft-target indicator", "Mover indicador de alvo suave")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "Silenciar ou ativar o som de ping e a voz de Amigos / Guilda")
    set("N ready", "N prontos")
    set("Name is online", "O nome está online")
    set("Nodes per group", "Nós por grupo")
    set("Nothing new or changed since the mark.", "Nada novo ou alterado desde a marca.")
    set("Notifications and sounds", "Notificações e sons")
    set("Open map", "Abrir mapa")
    set("Open or close the friends' health window.", "Abre ou fecha a janela de saúde dos amigos.")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "Abre as configurações do GTMouse: visão com mouse, sensibilidade e auxílios do cursor.")
    set("Page %d of %d", "Página %d de %d")
    set("Player arrow", "Seta do jogador")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "Toca um som ao receber um sussurro. O som é escolhido em Aparência")
    set("Pop-up and sound when someone signs on or off", "Pop-up e som quando alguém entra ou sai")
    set("Pulse ready nodes", "Pulsar nós prontos")
    set("Ready nodes only", "Apenas nós prontos")
    set("Ready-node markers", "Marcadores de nós prontos")
    set("Repeat every", "Repetir a cada")
    set("Reset position", "Redefinir posição")
    set("Reset this tab", "Redefinir esta aba")
    set("Route skill-ups", "Rotas de subida de habilidade")
    set("Ring segments", "Segmentos do anel")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "A linha de rota está desligada. Ative Nav > Rota > Desenhar rota no mapa.")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "Rota apenas para locais com pelo menos seis coletas observadas. Locais importados e não visitados não estão verificados.")
    set("Show circles for all tracked items", "Mostrar círculos para todos os itens rastreados")
    set("Show each item's icon in its map pin label.", "Mostra o ícone de cada item no rótulo do marcador.")
    set("Show item icons on pins", "Mostrar ícones dos itens nos marcadores")
    set("Show my arrow on the map", "Mostrar minha seta no mapa")
    set("Show or hide all ready-node circles on the HUD map.", "Mostra ou oculta todos os círculos de nós prontos no mapa do HUD.")
    set("Show or hide the main window", "Mostrar ou ocultar a janela principal")
    set("Show ready-node circles", "Mostrar círculos de nós prontos")
    set("Shows a map during Eagle Eye and similar spells", "Mostra um mapa durante Olho de Águia e feitiços semelhantes")
    set("Size: %s", "Tamanho: %s")
    set("Skill-up colours:", "Cores de subida de habilidade:")
    set("Slash commands", "Comandos slash")
    set("Smart nearby clusters", "Grupos próximos inteligentes")
    set("Soft-target indicator", "Indicador de alvo suave")
    set("Sort by urgency", "Ordenar por urgência")
    set("Summary frame opacity: %s", "Opacidade do quadro de resumo: %s")
    set("Switch to the Groups frame", "Mudar para o quadro de grupos")
    set("Switch to the normal bar", "Mudar para a barra normal")
    set("The main window", "A janela principal")
    set("There is no loot", "Não há saque")
    set("There is no loot.", "Não há saque.")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "Rastreie a habilidade de Herborismo ou Mineração, encontre zonas conhecidas e navegue no guia de ervas / minérios.")
    set("Tracking button on HUD", "Botão de rastreamento no HUD")
    set("Tracking button size", "Tamanho do botão de rastreamento")
    set("Turn it on / off", "Ligar / desligar")
    set("Unit tooltip timer", "Temporizador da dica de unidade")
    set("Use confirmed locations only", "Usar apenas locais confirmados")
    set("Welcome to GatherTimes", "Bem-vindo ao GatherTimes")
    set("What's new", "Novidades")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "Ao mudar de zona, ou entrar em uma vila, cidade ou estalagem, todos os temporizadores e sons/alertas pendentes são limpos. Os tempos aprendidos são mantidos. Desligado por padrão.")
    set("Whisper sound", "Som de sussurro")
    set("Your arrow (body position) on the Eagle map", "Sua seta (posição do corpo) no mapa Eagle")
    set("Zone level %d-%d", "Nível da zona %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "Qual tecla faz o mapa do HUD usar o mouse para as dicas. Clique para alternar: auto, ctrl, shift, always.")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "Ativado: no cartão de Grupos (botão G), um clique esquerdo em um chip fecha o cartão e mostra a barra normal. Desligado: o cartão continua aberto.")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "Ativado: a barra minimizada desvanece quando nenhum grupo muda de estado (pronto, aguardando, ocioso) pelo tempo abaixo. Uma mudança na barra ou o mouse sobre ela a traz de volta.")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "Ativado: toca um som quando um ping de casa ou mundo exibido fica vermelho (500 ms ou mais), e repete após o tempo abaixo.")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "Ativado: quando vários itens são exibidos, cada chip começa com o ícone do item, ex.: [ícone] G1. Desligado: os chips mostram apenas Gx.")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "Ativado: os nós prontos recebem um anel que cresce e desvanece na cor do item. Desligado: um pequeno círculo fixo.")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "Ativado: mostra círculos de nós prontos para cada erva e minério ativo, mesmo com a janela principal filtrada para os itens escolhidos. Desligado: segue a seleção atual.")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "Ativado: sua seta fica no centro do mapa Eagle, para ver onde está seu corpo e para onde ele aponta enquanto a águia explora. Os nós e anéis são medidos a partir deste ponto.")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "Quão sólido é o fundo do quadro de resumo de XP (botão XP ligado, depois o botão G). Diminua para ver o jogo através dele. O texto continua totalmente legível.")
    set("Reset", "Redefinir")
    set("Popup", "Pop-up")
    set("Pet", "Mascote")
    set("pet", "mascote")
    set("Ring 1", "Anel 1")
    set("Ring 2", "Anel 2")
end
