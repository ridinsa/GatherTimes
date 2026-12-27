-- ruRU.lua : Русский
-- Key = the English text used in the code, value = the Russian text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Counts are written as "label: N" (e.g. "групп: %d") so no Russian plural forms are needed.
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.ruRU = {
    -- ===== main window / buttons =====
    ["Timers"] = "Таймер",
    ["Nodes"] = "Точки",
    ["Nav"] = "Путь",
    ["Timing"] = "Время",
    ["Settings"] = "Опции",
    ["Help"] = "Помощь",
    ["Minimap HUD"] = "HUD карты",
    ["How to use GatherTimes"] = "Как пользоваться",
    ["All checked"] = "Все отмеченные",
    ["Click again!"] = "Ещё раз!",

    -- ===== main table =====
    ["Group"] = "Груп.",
    ["Status"] = "Статус",
    ["Timer"] = "Время",
    ["Idle"] = "Пауза",
    ["Ready"] = "Готов",
    ["Waiting"] = "Ждём",
    ["up"] = "гот.",
    ["%d items, %d groups, %d spots"] = "предм. %d, груп. %d, мест %d",
    ["%d groups, %d spots"] = "груп. %d, мест %d",
    ["No %s spots learned in this zone yet."] = "Нет изученных мест (%s) здесь.",
    ["No spots learned in this zone yet - gather something."] = "Нет изученных мест - соберите что-нибудь.",
    ["scroll for more"] = "прокрутите ниже",
    ["In bags: |cffffd100%d|r"] = "Сумки: |cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   Банк: |cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "ГОТОВ",
    ["%d yd"] = "%d яр",
    ["Next: nothing in range"] = "Далее: ничего поблизости",
    ["Next: %s%s - %s - %d yd"] = "Далее: %s%s - %s - %d яр",
    ["Left-click: TomTom waypoint"] = "ЛКМ: метка TomTom",
    ["Grp"] = "Грп",
    ["Node"] = "Точка",
    ["Time"] = "Время",
    ["No active timers - go gather something"] = "Нет активных таймеров - отправляйтесь собирать",
    ["Clear waypoint"] = "Убрать метку",
    ["Reset session"] = "Сброс сессии",
    ["Waypoint cleared."] = "Метка убрана.",
    ["Session: %dh %02dm"] = "Сессия: %dч %02dм",
    ["%s: %d  (%.0f/hr)"] = "%s: %d  (%.0f/ч)",
    ["Total: %d  (%.0f/hr)"] = "Всего: %d  (%.0f/ч)",
    ["LOW HEALTH %d%%"] = "МАЛО HP %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "Станд.",
    ["Raid Warning"] = "Объявл. рейду",
    ["Raid W"] = "Рейд",
    ["Ready Check"] = "Готовность",
    ["Ready C"] = "Провер.",
    ["Alarm"] = "Гонг",
    ["Level Up"] = "Уровень",
    ["Map Ping"] = "Пинг",
    ["None"] = "Нет",
    ["Left / right click to change colour"] = "ЛКМ / ПКМ - цвет",
    ["All"] = "Все",
    ["Herbs"] = "Травы",
    ["Ore"] = "Руда",
    ["Ores"] = "Руда",
    ["All nodes"] = "Все",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "Выберите Травы или Руду в меню выше, чтобы изменить настройки групп.",
    ["On"] = "Вкл",
    ["Min"] = "Мин",
    ["Col"] = "Цв.",
    ["Sound"] = "Звук",
    ["all zones"] = "все зоны",
    ["all zones (no data here yet)"] = "все зоны (данных нет)",
    ["this zone"] = "зона",
    ["This zone only"] = "Эта зона",
    ["List all"] = "Показать все",
    ["Nodes per group: %s"] = "Точек в группе: %s",
    ["Nodes up per group (at least): %s"] = "Готовых в группе (мин): %s",
    ["Item tooltip on hover"] = "Подсказка предмета",
    ["Select All"] = "Выбрать все",
    ["Select None"] = "Снять все",
    ["Reset"] = "Сброс",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "Сброшено точек: %d - время, цвет и звук возвращены по умолчанию (звук = Нет).",

    -- ===== Nav panel =====
    ["Route"] = "Путь",
    ["Markers"] = "Метки",
    ["Arrow"] = "Стрел.",
    ["Only include ready nodes"] = "Только готовые точки",
    ["Draw route on map"] = "Путь на карте",
    ["Max route nodes: %s"] = "Макс. точек: %s",
    ["Time window: %s sec"] = "Окно времени: %s сек",
    ["Build route"] = "Построить",
    ["Next step"] = "Следующий шаг",
    ["Clear route"] = "Сброс",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "Выберите ресурс или все включённые. Строит маршрут через активные таймеры. Авто-стрелке нужен TomTom.",
    ["Show spawn pins on map and minimap"] = "Метки на карте и миникарте",
    ["Show group labels (G1, G2...)"] = "Номера групп (G1, G2...)",
    ["Refresh pins"] = "Обновить",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "Метки отмечают запомненные места. Номер G совпадает со списком таймеров.",
    ["Use TomTom integration"] = "Использовать TomTom",
    ["Auto-set waypoint to nearest node"] = "Авто-метка на ближайшую точку",
    ["Arrow distance threshold: %s yd"] = "Порог стрелки: %s яр",
    ["Waypoint to nearest"] = "Метка на ближайшую",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "Нужен TomTom. Указывает на ближайшую активную точку в радиусе и следует маршруту.",
    ["Route:"] = "Путь:",
    ["No node in range."] = "Нет точек поблизости.",
    ["TomTom waypoint set to %s (%d yd)"] = "Метка TomTom: %s (%d яр)",
    ["Map / minimap pins refreshed."] = "Метки карты / миникарты обновлены.",
    ["No route planned"] = "Нет маршрута",
    ["Step %d/%d, %.0f yd total"] = "Шаг %d/%d, всего %.0f яр",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "Оптимизатор маршрута: нужно минимум 2 точки. Найдено: %d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "Маршрут: точек %d, дистанция %.0f яр",
    ["Route step %d/%d: %s (%d yd)"] = "Шаг %d/%d: %s (%d яр)",
    ["No route planned. Use Nav > Build route"] = "Маршрут не построен. Используйте Путь > Построить маршрут",
    ["Route complete! Use Nav > Build route for a new route."] = "Маршрут пройден! Для нового используйте Путь > Построить маршрут.",
    ["Route cleared."] = "Маршрут сброшен.",
    ["TomTom is not installed, or the TomTom option is off."] = "TomTom не установлен или опция TomTom выключена.",
    ["unchecked"] = "не пров.",

    -- ===== Timing panel =====
    ["Now"] = "Тек.",
    ["Learned (n)"] = "Изучено (n)",
    ["Taken"] = "Занято",
    ["%.1f min"] = "%.1f мин",
    ["One shared timer per group"] = "Один общий таймер на группу",
    ["Detect empty nodes (taken by someone)"] = "Определять пустые точки (кто-то забрал)",
    ["Use game messages (\"someone is using that\")"] = "Сообщения игры (\"кто-то уже использует\")",
    ["Auto-adjust learned times"] = "Автоматически корректировать изученное время",
    ["Learned times:"] = "Изученное время:",
    ["Per item"] = "Предмет",
    ["Per zone"] = "Зона",
    ["Apply all faster"] = "Применить все",
    ["%d respawn time(s) updated."] = "Обновлено: %d.",
    ["Learned timing data cleared."] = "Данные изученного времени удалены.",

    -- ===== Settings panel =====
    ["General"] = "Общие",
    ["Display"] = "Вид",
    ["Tools"] = "Утил.",
    ["Alerts"] = "Оповещения",
    ["World map"] = "Карта",
    ["On-screen alert when ready"] = "Оповещение на экране",
    ["Alert range: %s"] = "Радиус оповещения: %s",
    ["any distance"] = "любая",
    ["off"] = "выкл",
    ["Low health warning (Hardcore)"] = "Мало HP (Hardcore)",
    ["Warn below: %s"] = "Ниже: %s",
    ["Node offset while gathering: %s"] = "Смещение точки: %s",
    ["Ready status lasts: %s"] = "Держать «Готов»: %s",
    ["%d sec"] = "%d сек",
    ["%d min"] = "%d мин",
    ["%d min %d sec"] = "%d мин %d сек",
    ["Right-click a spot: group menu"] = "ПКМ по месту: меню группы",
    ["Test alert"] = "Тест",
    ["Reset timers"] = "Сбросить",
    ["Timer data wiped (your settings are kept)."] = "Таймеры сброшены (настройки целы).",
    ["Map text size (all nodes, minimap + world map): %s"] = "Размер текста карт: %s",
    ["Window size: %s"] = "Размер окна: %s",
    ["See-through while moving"] = "Прозрачно в движении",
    ["Window visibility while moving: %s"] = "Видимость окна в движ.: %s",
    ["Keep windows visible"] = "Не скрывать окна",
    ["Alert when chat announces maintenance"] = "Оповещать о тех. работах в чате",
    ["Maintenance flash colour: %s"] = "Цвет вспышки тех. работ: %s",
    ["Alert time: %s"] = "Время: %s",
    ["Red"] = "Красн.",
    ["Blue"] = "Син.",
    ["Green"] = "Зелён.",
    ["Yellow"] = "Жёлт.",
    ["Magenta"] = "Пурп.",
    ["Cyan"] = "Гол.",
    ["Orange"] = "Оранж.",
    ["Language:"] = "Язык:",
    ["Import is already running."] = "Импорт уже выполняется.",
    ["Import started... (this runs in the background, the game stays usable)"] = "Импорт запущен... (работает в фоне, игра остаётся доступной)",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "Библиотека %s загружена после GatherTimes. Введите /reload, чтобы заработали расстояния и метки на карте.",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "Нет библиотеки: %s. Без неё не работают расстояния, подсказки маршрута, оповещения «выходите сейчас» и метки на карте. Установите аддон HereBeDragons (или любой аддон, включающий его) и введите /reload.",
    ["ERROR in %s (details: Settings > Tools)"] = "ОШИБКА в %s (подробности: Настройки > Инструменты)",
    ["HUD module not loaded"] = "Модуль HUD не загружен",
    ["Loot debug ON"] = "Отладка добычи ВКЛ",
    ["Loot debug OFF"] = "Отладка добычи ВЫКЛ",
    ["Left-click"] = "Левый клик",
    ["Right-click"] = "Правый клик",
    ["Toggle the HUD"] = "Вкл/выкл HUD",
    ["HUD settings"] = "Настройки HUD",
    ["HUD is on"] = "HUD включён",
    ["HUD is off"] = "HUD выключен",
    ["Open / close the guide"] = "Открыть / закрыть руководство",
    ["Import GatherMate2"] = "Импорт GatherMate2",
    ["Clear learned spawns"] = "Удалить точки",
    ["Learned spawn points cleared."] = "Изученные точки появления удалены.",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "Журнал ошибок (клик, Ctrl+A, Ctrl+C)",
    ["(no errors)"] = "(ошибок нет)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (загрузок: %d)",
    ["Map pins: %s   Distance lib: %s"] = "Метки: %s   Расст.: %s",
    ["MISSING"] = "НЕТ",
    ["found"] = "найдено",
    ["not found"] = "не найдено",
    ["Spawn points: %d (%d imported)"] = "Точек: %d (импорт: %d)",
    ["Timers: %d running, %d ready"] = "Таймеров: идёт %d, готово %d",
    ["This zone:"] = "Эта зона:",
    ["unknown"] = "неизвестно",
    ["  %s: %d spots, %d groups"] = "  %s: мест %d, групп %d",
    ["  ... and %d more"] = "  ... и ещё %d",
    ["  no learned spots here yet"] = "  здесь пока нет изученных мест",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "Выдвигайтесь: %s%s будет готово через %d:%02d",
    ["%s%s - spot nearby"] = "%s%s - место рядом",
    ["SERVER MAINTENANCE"] = "ТЕХНИЧЕСКИЕ РАБОТЫ НА СЕРВЕРЕ",

    -- ===== item tooltip =====
    ["Item ID"] = "ID предмета",
    ["Icon ID"] = "ID значка",
    ["Stack size"] = "Размер стопки",
    ["In bags"] = "В сумках",
    ["In bank"] = "В банке",
    ["Vendor price"] = "Цена у торговца",
    ["Auction price"] = "Цена на аукционе",
    ["Auction"] = "Аукцион",
    ["Gathering"] = "Сбор",
    ["Skill-ups"] = "Повышения навыка",
    ["Your skill"] = "Ваш навык",
    ["Respawn"] = "Возрождение",
    ["Spots known"] = "Известно мест",
    ["Gathered this session"] = "Собрано за сессию",
    ["loading..."] = "загрузка...",
    ["none"] = "нет",
    ["no price addon"] = "нет аддона цен",
    ["not learned"] = "не изучено",
    ["learned"] = "изучено",
    ["%d  (%d here, %d groups)"] = "%d  (здесь %d, групп %d)",
    ["Alchemy"] = "Алхимия",
    ["Smelts into"] = "Переплавляется в",
    ["  +%d more"] = "  ещё: %d",
    ["Mining"] = "Горное дело",
    ["Herbalism"] = "Травничество",
    ["red"] = "красный",
    ["orange"] = "оранжевый",
    ["yellow"] = "жёлтый",
    ["green"] = "зелёный",
    ["grey"] = "серый",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "Время возрождения %s обновлено: %.1f мин (изучено).",
    ["%s: someone else took the node here - timer started."] = "%s: кто-то другой забрал здесь точку - таймер запущен.",
    ["%s spot looks empty - estimated timer started (~)."] = "Место %s выглядит пустым - запущен приблизительный таймер (~).",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d: проверено мест %d/%d, точек пока нет.",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d: одновременно было готово точек: %d - теперь эта группа отслеживает таймеров: %d.",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2 не загружен. Сначала установите и включите GatherMate2 (Classic) и GatherMate2_Data.",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "Данные GatherMate2 не найдены. Установите GatherMate2_Data, затем откройте /gathermate, перейдите в Import и импортируйте данные по травам и рудам.",
    ["no map here"] = "здесь нет карты",
    ["%s: %d added, %d already known"] = "%s: добавлено %d, уже известно %d",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "Подходящие точки не найдены. Убедитесь, что данные импортированы в /gathermate.",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "Для этой зоны подходящие точки не найдены. Убедитесь, что данные импортированы в /gathermate.",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "Импорт завершён: новых точек появления %d, ваших старых мест объединено с точными позициями: %d.",
    ["This spot is empty"] = "Это место пусто",
    ["Group taken by someone"] = "Группу кто-то забрал",
    ["Move this spot to group:"] = "Переместить это место в группу:",
    ["New"] = "Новая",
    ["This group already has a running timer."] = "У этой группы уже идёт таймер.",
    ["No learned spot here to edit."] = "Здесь нет изученного места для правки.",
    ["%s spot moved from G%s to G%d."] = "Место %s перемещено из G%s в G%d.",
    ["no active timers"] = "нет активных таймеров",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "Карта",
    ["Overlay"] = "Оверлей",
    ["Track"] = "След.",
    ["Options"] = "Опции",
    ["Profile"] = "Профиль",
    ["Minimap"] = "Мини",
    ["Keybinding"] = "Клавиша",
    ["Rings"] = "Кольца",
    ["Compass"] = "Компас",
    ["While the HUD is on"] = "HUD вкл",
    ["While the HUD is off"] = "HUD выкл",
    ["Behaviour"] = "Поведение",
    ["Minimap addons"] = "Аддоны карты",
    ["Diagnostics (chat output)"] = "Диагностика (чат)",
    ["Profiles"] = "Профили",
    ["HUD size: %s"] = "Размер: %s",
    ["Map opacity: %s"] = "Непрозр.: %s",
    ["Minimap zoom: %s"] = "Масштаб: %s",
    ["Offset X: %s"] = "Смещ. X: %s",
    ["Offset Y: %s"] = "Смещ. Y: %s",
    ["Ring radius: %s"] = "Радиус: %s",
    ["Second ring: %s"] = "2-е кольцо: %s",
    ["Ring thickness: %s"] = "Толщина: %s",
    ["Ring smoothness: %s"] = "Гладкость: %s",
    ["Button size: %s"] = "Кнопка: %s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "Нажмите на профиль, чтобы выбрать его, или введите новое имя (новый профиль создаётся как копия текущего). Используемый профиль и \"Default\" удалить нельзя. Профили общие для всех персонажей; каждый персонаж запоминает свой.",
    ["Ring colour..."] = "Цвет...",
    ["Ring colour"] = "Цвет кольца",
    ["Ring 1"] = "Кольцо 1",
    ["Ring 2"] = "Кольцо 2",
    ["Clear"] = "Сброс",
    ["Auto"] = "Авто",
    ["HUD button"] = "Кнопка HUD",
    ["Blizzard"] = "Blizzard",
    ["Info"] = "Инфо",
    ["Frames"] = "Рамки",
    ["Switch / new"] = "Выбрать",
    ["Delete profile"] = "Удалить",
    ["Reset profile"] = "Сброс",
    ["OK"] = "OK",
    ["Cancel"] = "Отмена",
    ["Red: %s"] = "Красн.: %s",
    ["Green: %s"] = "Зел.: %s",
    ["Blue: %s"] = "Син.: %s",
    ["Opacity: %s"] = "Непрозр.: %s",
    ["Compass letters (N E S W)"] = "Буквы компаса",
    ["Heading readout"] = "Курс",
    ["Ready-first gathering readout"] = "Сначала готовые точки сбора",
    ["Show tracking button"] = "Кнопка слежения",
    ["Rotate map with player"] = "Вращать с игроком",
    ["Show player arrow"] = "Стрелка игрока",
    ["Hide HUD while mounted"] = "Скрывать HUD верхом",
    ["Auto-enable with gathering tracking"] = "Авто с отслеж. сбора",
    ["Hide minimap addon skins / buttons"] = "Скрыть оформл. аддонов",
    ["Deep scan for other minimap addons"] = "Глубокий поиск аддонов",
    ["Debug messages"] = "Отладка",
    ["Not bound"] = "Не назначено",
    ["Press a key...  (Esc = cancel)"] = "Нажмите клавишу... (Esc)",
    ["Cannot change key bindings in combat."] = "Нельзя менять клавиши в бою.",
    ["Key %s was bound to another action; it now toggles the HUD."] = "Клавиша %s была назначена на другое действие; теперь она включает / выключает HUD.",
    ["That key cannot be bound."] = "Эту клавишу нельзя назначить.",
    ["Detected: %s"] = "Обнаружено: %s",
    ["Current profile: |cffffff00%s|r"] = "Текущий профиль: |cffffff00%s|r",
    ["Created and switched to profile %s"] = "Профиль %s создан и выбран",
    ["Switched to profile %s"] = "Выбран профиль %s",
    ["Select the profile to delete first."] = "Сначала выберите профиль для удаления.",
    ["Deleted profile %s"] = "Профиль %s удалён",
    ["Cannot delete: %s"] = "Нельзя удалить: %s",
    ["The settings panel is unavailable (it failed to build)."] = "Панель настроек недоступна (не удалось создать).",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "Текущий профиль: |cffffff00%s|r. Доступны: %s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <имя> переключает профиль (новое имя копирует текущий); /gthud profile delete <имя>",
    ["Usage: /gthud profile delete <name>"] = "Использование: /gthud profile delete <имя>",
    ["Click to choose tracking - drag to move"] = "Клик: слежение - тяните: двигать",
    ["Click to choose tracking"] = "Нажмите, чтобы выбрать слежение",
    ["Random Name"] = "Случайное имя",
    ["Disguise names"] = "Скрыть имена",
    ["Fake player name"] = "Ложное имя персонажа",
    ["Fake pet name"] = "Ложное имя питомца",
    ["Randomize Names"] = "Случайные имена",
    ["Apply"] = "Применить",
    ["Open / close Random Name"] = "Открыть / закрыть Случайное имя",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "Данных о добыче по зонам пока нет. Сначала соберите несколько ресурсов.",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "Добыча по зонам: показано %d из %d зон (по числу записанных сборов)",
    ["Value: %s  (%s/hr)"] = "Стоимость: %s  (%s/ч)",
    ["%d item type(s) without a price, not in Value"] = "Видов предметов без цены: %d (не входят в стоимость)",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "Пока ничего не посчитано. Залутайте траву или руду, затем введите /gt debug, чтобы увидеть, что распознаёт аддон.",
    ["Spot note"] = "Заметка о точке",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "Достигнут лимит точек (%d): удалено %d старых импортированных точек, которые вы не посещали.",
    ["Import spots"] = "Импорт точек",
    ["Left-click to open or close"] = "ЛКМ: открыть или закрыть",
    ["Configure GatherTimes"] = "Настроить GatherTimes",
    ["Open / close Settings"] = "Открыть / закрыть настройки",
    ["Minimize"] = "Свернуть",
    ["Shrink to a small info bar"] = "Свернуть в небольшую инфопанель",
    ["+%d more"] = "+ещё %d",
    ["Restore"] = "Развернуть",
    ["Minimized"] = "Свёрнуто",
    ["Session summary"] = "Итоги сессии",
    ["Select all"] = "Выбрать всё",
    ["Ctrl+C copies"] = "Ctrl+C копирует",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "Минуты. Число замеров: оранжевый <5, жёлтый 5-9, зелёный 10+. Зелёное изученное время = быстрее.",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "Обновлять таймеры возрождения ресурсов, когда изученная оценка быстрее текущего таймера не менее чем на 5%.",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "Стереть изученные замеры возрождения и счётчики пустых точек для всех ресурсов. Текущие настройки таймеров не изменятся.",
    ["Changing the interface language reloads the UI."] = "Смена языка интерфейса перезагружает UI.",
    ["Frame skin:"] = "Стиль окон:",
    ["Font:"] = "Шрифт:",
    ["All enabled resources"] = "Все включённые ресурсы",
    ["Ready alerts enabled for this resource"] = "Оповещения о готовности включены для этого ресурса",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "Если включено, при наведении на название ресурса показываются все данные предмета. Выключите, чтобы показывать только название и нужный навык сбора.",
    ["Debug report"] = "Отчёт отладки",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "Щёлкните в тексте, нажмите Ctrl+A, затем Ctrl+C и вставьте его в отчёт об ошибке.",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (окно)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (добыча по зонам)   /gt yield current  (только текущая зона)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (HUD миникарты, /gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (свернуть окно в верхнюю панель или вернуть)   /gt dock  (панель сдвигает окна игры вниз: on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (поделиться своими точками с другом)   /gt report  (отчёт отладки)",
    ["Random colour"] = "Случайный цвет",
    ["Copy debug report"] = "Копировать отчёт отладки",
    ["Export my spots"] = "Экспортировать мои точки",
    ["Other items: %d  (%d types)"] = "Другие предметы: %d  (%d типов)",
    ["  +%d more item types"] = "  +%d других типов предметов",
    ["Checked items listed; Value counts all loot"] = "Показаны отмеченные предметы; ценность учитывает всю добычу",
}

-- Translation review (3rd batch): texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.ruRU
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "Время оповещения")
    set("All default", "Всё по умолчанию")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "Все травы и руды: требуемый навык, лучшие зоны, и открыть зону на карте. Нажмите ещё раз, чтобы вернуться.")
    set("Always show", "Всегда показывать")
    set("Applies after /reload", "Применяется после /reload")
    set("Arrow, performance, compact map and hover", "Стрелка, производительность, компактная карта и подсказки при наведении")
    set("Auto-fit zoom", "Автоматический масштаб")
    set("Auto-fit zoom to the nearest ready node", "Авто-масштаб до ближайшего готового узла")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Авто-масштаб до ближайшего готового узла на карте Eagle")
    set("Bag items: this zone only", "Предметы в сумках: только в этой зоне")
    set("Best zones (click to open the map)", "Лучшие зоны (нажмите, чтобы открыть карту)")
    set("Change HUD behaviour.", "Изменить поведение HUD.")
    set("Chips per line: %d", "Фишек в строке: %d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "Выберите типы ресурсов с известными точками в текущей зоне. Список обновляется при смене зоны.")
    set("Clear timers and alerts when I change zone", "Очищать таймеры и оповещения при смене зоны")
    set("Click a herb or ore for its best zones.", "Нажмите на траву или руду, чтобы увидеть лучшие зоны.")
    set("Click again to reset", "Нажмите ещё раз, чтобы сбросить")
    set("Click: next page", "Щелчок: следующая страница")
    set("Close the card after a click on a chip", "Закрывать карточку после щелчка по фишке")
    set("Competition detector", "Детектор конкуренции")
    set("Competition warning OFF", "Предупреждение о конкуренции ВЫКЛ")
    set("Competition warning ON", "Предупреждение о конкуренции ВКЛ")
    set("Drag to move, mouse wheel to resize", "Перетащите для перемещения, колесо мыши для изменения размера")
    set("Drag to move, right-click to reset", "Перетащите для перемещения, ПКМ для сброса")
    set("Distance scale (yards) on the Eagle map", "Шкала расстояний (ярды) на карте Eagle")
    set("Eagle map rotates with the camera", "Карта Eagle поворачивается вместе с камерой")
    set("Eagle map size", "Размер карты Eagle")
    set("Eagle map zoom", "Масштаб карты Eagle")
    set("Export and import your spots as text", "Экспорт и импорт ваших точек в текст")
    set("Fade when idle", "Затухать в простое")
    set("Farm next", "Фармить дальше")
    set("Farm this", "Фармить это")
    set("Friend and guild online alerts", "Оповещения о друзьях и гильдии в сети")
    set("Friend/Guild Notifier (Settings > Look)", "Оповещение друзей/гильдии (Настройки > Вид)")
    set("Game default", "Стандарт игры")
    set("Goals (on the minimized bar)", "Цели (на свёрнутой панели)")
    set("Graphics quality", "Качество графики")
    set("Hide names on screen", "Скрывать имена на экране")
    set("Hover tooltips on the Eagle map", "Подсказки при наведении на карте Eagle")
    set("Hover tooltips on the HUD map", "Подсказки при наведении на карте HUD")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "Сколько времени без изменений на панели до затухания. Используется только с «Затухать в простое».")
    set("Idle time: %s", "Время простоя: %s")
    set("Inventory and session summary", "Сводка инвентаря и сессии")
    set("Item icon on chips", "Значок предмета на фишках")
    set("Item tooltip", "Подсказка предмета")
    set("Items looted", "Собранные предметы")
    set("Keep window visible", "Не скрывать окно")
    set("Layer 1", "Слой 1")
    set("Leave now", "Выйти сейчас")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "ЛКМ: следующий звук. ПКМ: предыдущий звук. Каждый клик проигрывает звук.")
    set("Likely ready", "Вероятно готово")
    set("Look preset", "Набор внешнего вида")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "Объединять близкие точки одного ресурса в один маркер на карте и показывать размер группы.")
    set("Minimize settings (right-click the - button in the main window)", "Настройки свёртывания (ПКМ по кнопке - в главном окне)")
    set("Mob and NPC tooltip hides after a delay", "Подсказка моба и NPC скрывается с задержкой")
    set("Mobs killed", "Убито мобов")
    set("Move soft-target indicator", "Переместить индикатор мягкой цели")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "Выключить или включить звук пинга и голос друзей / гильдии")
    set("N ready", "N готово")
    set("Name is online", "Имя в сети")
    set("Nodes per group", "Узлов в группе")
    set("Nothing new or changed since the mark.", "С отметки ничего нового или изменённого.")
    set("Notifications and sounds", "Уведомления и звуки")
    set("Open map", "Открыть карту")
    set("Open or close the friends' health window.", "Открыть или закрыть окно здоровья друзей.")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "Открыть настройки GTMouse: обзор мышью, чувствительность и помощь курсору.")
    set("Page %d of %d", "Страница %d из %d")
    set("Player arrow", "Стрелка игрока")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "Воспроизводит звук при получении шёпота. Звук выбирается в разделе «Вид»")
    set("Pop-up and sound when someone signs on or off", "Окно и звук, когда кто-то входит в игру или выходит")
    set("Pulse ready nodes", "Пульсация готовых узлов")
    set("Ready nodes only", "Только готовые узлы")
    set("Ready-node markers", "Маркеры готовых узлов")
    set("Repeat every", "Повторять каждые")
    set("Reset position", "Сбросить положение")
    set("Reset this tab", "Сбросить эту вкладку")
    set("Route skill-ups", "Маршрут повышения навыка")
    set("Ring segments", "Сегменты кольца")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "Линия маршрута выключена. Включите Навигация > Маршрут > Рисовать маршрут на карте.")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "Маршрут только к местам с не менее чем шестью наблюдёнными сборами. Импортированные непосещённые места не проверены.")
    set("Show circles for all tracked items", "Показывать круги для всех отслеживаемых предметов")
    set("Show each item's icon in its map pin label.", "Показывать значок каждого предмета в подписи маркера на карте.")
    set("Show item icons on pins", "Показывать значки предметов на маркерах")
    set("Show my arrow on the map", "Показывать мою стрелку на карте")
    set("Show or hide all ready-node circles on the HUD map.", "Показать или скрыть все круги готовых узлов на карте HUD.")
    set("Show or hide the main window", "Показать или скрыть главное окно")
    set("Show ready-node circles", "Показывать круги готовых узлов")
    set("Shows a map during Eagle Eye and similar spells", "Показывает карту во время «Ока орла» и похожих заклинаний")
    set("Size: %s", "Размер: %s")
    set("Skill-up colours:", "Цвета повышения навыка:")
    set("Slash commands", "Команды слэш")
    set("Smart nearby clusters", "Умные близкие группы")
    set("Soft-target indicator", "Индикатор мягкой цели")
    set("Sort by urgency", "Сортировать по срочности")
    set("Summary frame opacity: %s", "Непрозрачность рамки сводки: %s")
    set("Switch to the Groups frame", "Перейти к рамке групп")
    set("Switch to the normal bar", "Перейти к обычной панели")
    set("The main window", "Главное окно")
    set("There is no loot", "Добычи нет")
    set("There is no loot.", "Добычи нет.")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "Отслеживайте травничество или горное дело, находите известные зоны и просматривайте справочник трав и руд.")
    set("Tracking button on HUD", "Кнопка отслеживания на HUD")
    set("Tracking button size", "Размер кнопки отслеживания")
    set("Turn it on / off", "Включить / выключить")
    set("Unit tooltip timer", "Таймер подсказки цели")
    set("Use confirmed locations only", "Использовать только подтверждённые места")
    set("Welcome to GatherTimes", "Добро пожаловать в GatherTimes")
    set("What's new", "Что нового")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "При смене зоны или входе в город, деревню или таверну очищаются все таймеры и ожидающие звуки/оповещения о готовности. Выученные времена сохраняются. По умолчанию выключено.")
    set("Whisper sound", "Звук шёпота")
    set("Your arrow (body position) on the Eagle map", "Ваша стрелка (положение тела) на карте Eagle")
    set("Zone level %d-%d", "Уровень зоны %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "Какая клавиша позволяет карте HUD принимать мышь для подсказок. Нажмите, чтобы переключить: auto, ctrl, shift, always.")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "Вкл.: в карточке групп (кнопка G) щелчок ЛКМ по фишке закрывает карточку и показывает обычную панель. Выкл.: карточка остаётся открытой.")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "Вкл.: свёрнутая панель затухает, когда ни одна группа не меняет статус (готово, ожидание, простой) за указанное ниже время. Изменение на панели или наведение мыши возвращает её.")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "Вкл.: звук проигрывается, когда показанный пинг дома или мира становится красным (500 мс и более), и повторяется через время, указанное ниже.")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "Вкл.: при показе нескольких предметов каждая фишка начинается со значка предмета, напр. [значок] G1. Выкл.: фишки показывают только Gx.")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "Вкл.: готовые узлы получают растущее, затухающее кольцо цвета предмета. Выкл.: небольшой статичный круг.")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "Вкл.: показывать круги готовых узлов для каждой включённой травы и руды, даже если главное окно отфильтровано по выбранным предметам. Выкл.: следовать текущему выбору.")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "Вкл.: ваша стрелка остаётся в центре карты Eagle, чтобы вы видели, где находится тело и куда оно смотрит, пока орёл разведывает. Узлы и кольца измеряются от этой точки.")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "Насколько плотный фон рамки сводки XP (кнопка XP включена, затем кнопка G). Уменьшите, чтобы видеть игру сквозь неё. Текст остаётся полностью читаемым.")
    set("Reset", "Сбросить")
    set("Popup", "Всплывающее окно")
    set("Pet", "Питомец")
    set("pet", "питомец")
    set("Ring 1", "Кольцо 1")
    set("Ring 2", "Кольцо 2")
end
