-- koKR.lua : 한국어 (Korean)
-- Key = the English text used in the code, value = the Korean text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Texts that sit on buttons / tabs / table headers are kept SHORT on purpose (the buttons are only ~54 px wide,
-- about 4 Hangul letters); anything that is still too wide is shrunk automatically by GT.FitText (UI/Style.lua).
-- Hangul needs a Korean font on a Western client: see GT.LANG_FONTS in Locales/Locales.lua.
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.koKR = {
    -- ===== main window / buttons =====
    ["Timers"] = "타이머",
    ["Nodes"] = "노드",
    ["Nav"] = "내비",
    ["Timing"] = "시간",
    ["Settings"] = "설정",
    ["Help"] = "도움말",
    ["Minimap HUD"] = "미니맵 HUD",
    ["How to use GatherTimes"] = "GatherTimes 사용법",
    ["All checked"] = "선택 전체",
    ["Click again!"] = "한 번 더 클릭!",

    -- ===== main table =====
    ["Group"] = "그룹",
    ["Status"] = "상태",
    ["Timer"] = "타이머",
    ["Idle"] = "유휴",
    ["Ready"] = "준비",
    ["Waiting"] = "대기",
    ["up"] = "준비",
    ["%d items, %d groups, %d spots"] = "품목 %d, 그룹 %d, 위치 %d",
    ["%d groups, %d spots"] = "그룹 %d, 위치 %d",
    ["No %s spots learned in this zone yet."] = "이 지역에 학습된 %s 위치가 아직 없습니다.",
    ["No spots learned in this zone yet - gather something."] = "학습된 위치가 없습니다 - 채집해 보세요.",
    ["scroll for more"] = "스크롤하여 더 보기",
    ["In bags: |cffffd100%d|r"] = "가방: |cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   은행: |cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "준비",
    ["%d yd"] = "%d yd",
    ["Next: nothing in range"] = "다음: 범위 내 없음",
    ["Next: %s%s - %s - %d yd"] = "다음: %s%s - %s - %d yd",
    ["Left-click: TomTom waypoint"] = "좌클릭: TomTom 웨이포인트",
    ["Grp"] = "그룹",
    ["Node"] = "노드",
    ["Time"] = "시간",
    ["No active timers - go gather something"] = "활성 타이머 없음 - 채집하러 가세요",
    ["Clear waypoint"] = "웨이포인트 삭제",
    ["Reset session"] = "세션 초기화",
    ["Waypoint cleared."] = "웨이포인트를 삭제했습니다.",
    ["Session: %dh %02dm"] = "세션: %d시간 %02d분",
    ["%s: %d  (%.0f/hr)"] = "%s: %d  (시간당 %.0f)",
    ["Total: %d  (%.0f/hr)"] = "합계: %d  (시간당 %.0f)",
    ["LOW HEALTH %d%%"] = "체력 부족 %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "기본",
    ["Raid Warning"] = "공격대 경보",
    ["Raid W"] = "경보",
    ["Ready Check"] = "준비 확인",
    ["Ready C"] = "확인",
    ["Alarm"] = "알람",
    ["Level Up"] = "레벨 업",
    ["Map Ping"] = "핑",
    ["None"] = "없음",
    ["Left / right click to change colour"] = "좌/우클릭: 색상 변경",
    ["All"] = "전체",
    ["Herbs"] = "약초",
    ["Ore"] = "광석",
    ["Ores"] = "광석",
    ["All nodes"] = "전체",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "위 목록에서 약초 또는 광석을 선택해 그룹 설정을 편집하세요.",
    ["On"] = "사용",
    ["Min"] = "분",
    ["Col"] = "색",
    ["Sound"] = "소리",
    ["all zones"] = "전체 지역",
    ["all zones (no data here yet)"] = "전체 지역 (데이터 없음)",
    ["this zone"] = "현재 지역",
    ["This zone only"] = "현재 지역만",
    ["List all"] = "모두 표시",
    ["Nodes per group: %s"] = "그룹당 노드: %s",
    ["Nodes up per group (at least): %s"] = "그룹당 준비 노드(최소): %s",
    ["Item tooltip on hover"] = "마우스 오버 시 아이템 툴팁",
    ["Select All"] = "전체 선택",
    ["Select None"] = "선택 해제",
    ["Reset"] = "초기화",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "노드 %d개 초기화: 시간, 색상, 소리가 기본값으로 돌아갔습니다 (소리 = 없음).",

    -- ===== Nav panel =====
    ["Route"] = "경로",
    ["Markers"] = "표시",
    ["Arrow"] = "화살표",
    ["Only include ready nodes"] = "준비된 노드만",
    ["Draw route on map"] = "지도에 경로 표시",
    ["Max route nodes: %s"] = "최대 노드 수: %s",
    ["Time window: %s sec"] = "시간 범위: %s초",
    ["Build route"] = "경로 생성",
    ["Next step"] = "다음",
    ["Clear route"] = "지우기",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "자원 하나 또는 모든 활성 자원을 선택하세요. 활성 타이머를 지나는 경로를 만듭니다. 자동 화살표는 TomTom이 필요합니다.",
    ["Show spawn pins on map and minimap"] = "지도/미니맵에 위치 표시",
    ["Show group labels (G1, G2...)"] = "그룹 라벨 표시 (G1, G2...)",
    ["Refresh pins"] = "새로고침",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "핀은 기억된 위치를 표시합니다. G 번호는 타이머 목록과 같습니다.",
    ["Use TomTom integration"] = "TomTom 연동 사용",
    ["Auto-set waypoint to nearest node"] = "가까운 노드로 웨이포인트 자동",
    ["Arrow distance threshold: %s yd"] = "화살표 거리: %s yd",
    ["Waypoint to nearest"] = "가까운 곳으로",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "TomTom이 필요합니다. 범위 내 가장 가까운 활성 노드를 가리키며 경로를 따라갑니다.",
    ["Route:"] = "경로:",
    ["No node in range."] = "범위 내 노드 없음.",
    ["TomTom waypoint set to %s (%d yd)"] = "TomTom 웨이포인트: %s (%d yd)",
    ["Map / minimap pins refreshed."] = "지도/미니맵 핀을 새로 고쳤습니다.",
    ["No route planned"] = "경로 없음",
    ["Step %d/%d, %.0f yd total"] = "%d/%d 단계, 총 %.0f yd",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "경로 최적화: 노드가 최소 2개 필요합니다. 발견: %d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "경로 생성: 노드 %d개, 총 거리 %.0f yd",
    ["Route step %d/%d: %s (%d yd)"] = "경로 %d/%d: %s (%d yd)",
    ["No route planned. Use Nav > Build route"] = "경로가 없습니다. 내비 > 경로 생성을 사용하세요",
    ["Route complete! Use Nav > Build route for a new route."] = "경로 완료! 새 경로는 내비 > 경로 생성을 사용하세요.",
    ["Route cleared."] = "경로를 지웠습니다.",
    ["TomTom is not installed, or the TomTom option is off."] = "TomTom이 없거나 TomTom 옵션이 꺼져 있습니다.",
    ["unchecked"] = "미확인",

    -- ===== Timing panel =====
    ["Now"] = "현재",
    ["Learned (n)"] = "학습 (n)",
    ["Taken"] = "비움",
    ["%.1f min"] = "%.1f분",
    ["One shared timer per group"] = "그룹당 타이머 하나",
    ["Detect empty nodes (taken by someone)"] = "빈 노드 감지 (남이 채집)",
    ["Use game messages (\"someone is using that\")"] = "게임 메시지 사용 (“누군가 사용 중”)",
    ["Auto-adjust learned times"] = "학습한 시간 자동 조정",
    ["Learned times:"] = "학습 시간:",
    ["Per item"] = "품목별",
    ["Per zone"] = "지역별",
    ["Apply all faster"] = "빠른 것 모두 적용",
    ["%d respawn time(s) updated."] = "재생성 시간 %d개를 갱신했습니다.",
    ["Learned timing data cleared."] = "학습된 시간 데이터를 삭제했습니다.",

    -- ===== Settings panel =====
    ["General"] = "일반",
    ["Display"] = "화면",
    ["Tools"] = "도구",
	["Look"] = "바라보다",
    ["Alerts"] = "알림",
    ["World map"] = "세계 지도",
    ["On-screen alert when ready"] = "준비되면 화면 알림",
    ["Alert range: %s"] = "알림 범위: %s",
    ["any distance"] = "무제한",
    ["off"] = "끔",
    ["Low health warning (Hardcore)"] = "체력 부족 경고 (하드코어)",
    ["Warn below: %s"] = "경고 기준: %s",
    ["Node offset while gathering: %s"] = "채집 중 노드 오프셋: %s",
    ["Ready status lasts: %s"] = "준비 상태 유지: %s",
    ["%d sec"] = "%d초",
    ["%d min"] = "%d분",
    ["%d min %d sec"] = "%d분 %d초",
    ["Right-click a spot: group menu"] = "위치 우클릭: 그룹 메뉴",
    ["Test alert"] = "알림 테스트",
    ["Reset timers"] = "타이머 초기화",
    ["Timer data wiped (your settings are kept)."] = "타이머 데이터를 지웠습니다 (설정은 유지됨).",
    ["Map text size (all nodes, minimap + world map): %s"] = "지도 글자 크기 (전체): %s",
    ["Window size: %s"] = "창 크기: %s",
    ["See-through while moving"] = "이동 중 투명",
    ["Window visibility while moving: %s"] = "이동 중 창 투명도: %s",
    ["Keep windows visible"] = "창 계속 표시",
    ["Alert when chat announces maintenance"] = "점검 공지 시 알림",
    ["Maintenance flash colour: %s"] = "점검 깜빡임 색상: %s",
    ["Alert time: %s"] = "알림 시간: %s",
    ["Red"] = "빨강",
    ["Blue"] = "파랑",
    ["Green"] = "초록",
    ["Yellow"] = "노랑",
    ["Magenta"] = "자홍",
    ["Cyan"] = "청록",
    ["Orange"] = "주황",
    ["Language:"] = "언어:",
    ["Import is already running."] = "가져오기가 이미 실행 중입니다.",
    ["Import started... (this runs in the background, the game stays usable)"] = "가져오기를 시작했습니다... (백그라운드에서 실행되며 게임은 계속 사용할 수 있습니다)",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "라이브러리 %s 가 GatherTimes보다 늦게 로드되었습니다. 거리와 지도 표시가 작동하려면 /reload 를 입력하세요.",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "라이브러리 없음: %s. 없으면 거리, 경로 제안, \"지금 출발\" 알림, 지도 표시가 작동하지 않습니다. HereBeDragons 애드온(또는 이를 포함한 애드온)을 설치하고 /reload 하세요.",
    ["ERROR in %s (details: Settings > Tools)"] = "%s 오류 (자세한 내용: 설정 > 도구)",
    ["HUD module not loaded"] = "HUD 모듈이 로드되지 않았습니다",
    ["Loot debug ON"] = "전리품 디버그 켜짐",
    ["Loot debug OFF"] = "전리품 디버그 꺼짐",
    ["Left-click"] = "좌클릭",
    ["Right-click"] = "우클릭",
    ["Toggle the HUD"] = "HUD 켜기/끄기",
    ["HUD settings"] = "HUD 설정",
    ["HUD is on"] = "HUD 켜짐",
    ["HUD is off"] = "HUD 꺼짐",
    ["Open / close the guide"] = "가이드 열기 / 닫기",
    ["Import GatherMate2"] = "GatherMate2 가져오기",
    ["Clear learned spawns"] = "학습 위치 삭제",
    ["Learned spawn points cleared."] = "학습된 생성 위치를 삭제했습니다.",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "오류 기록 (클릭 후 Ctrl+A, Ctrl+C로 복사)",
    ["(no errors)"] = "(오류 없음)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (%d회 로드됨)",
    ["Map pins: %s   Distance lib: %s"] = "지도 핀: %s   거리 라이브러리: %s",
    ["MISSING"] = "누락",
    ["found"] = "발견",
    ["not found"] = "찾을 수 없음",
    ["Spawn points: %d (%d imported)"] = "생성 위치: %d (가져옴 %d)",
    ["Timers: %d running, %d ready"] = "타이머: 진행 %d, 준비 %d",
    ["This zone:"] = "현재 지역:",
    ["unknown"] = "알 수 없음",
    ["  %s: %d spots, %d groups"] = "  %s: 위치 %d, 그룹 %d",
    ["  ... and %d more"] = "  ... 외 %d개",
    ["  no learned spots here yet"] = "  학습된 위치 없음",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "지금 출발: %s%s %d:%02d 후 준비",
    ["%s%s - spot nearby"] = "%s%s - 근처 위치",
    ["SERVER MAINTENANCE"] = "서버 점검",

    -- ===== item tooltip =====
    ["Item ID"] = "아이템 ID",
    ["Icon ID"] = "아이콘 ID",
    ["Stack size"] = "중첩 수",
    ["In bags"] = "가방",
    ["In bank"] = "은행",
    ["Vendor price"] = "상점 가격",
    ["Auction price"] = "경매 가격",
    ["Auction"] = "경매",
    ["Gathering"] = "채집",
    ["Skill-ups"] = "숙련도 상승",
    ["Your skill"] = "내 숙련도",
    ["Respawn"] = "재생성",
    ["Spots known"] = "알려진 위치",
    ["Gathered this session"] = "이번 세션 채집",
    ["loading..."] = "불러오는 중...",
    ["none"] = "없음",
    ["no price addon"] = "가격 애드온 없음",
    ["not learned"] = "학습 안 됨",
    ["learned"] = "학습됨",
    ["%d  (%d here, %d groups)"] = "%d  (여기 %d, 그룹 %d)",
    ["Alchemy"] = "연금술",
    ["Smelts into"] = "제련 결과",
    ["  +%d more"] = "  +%d개 더",
    ["Mining"] = "채광",
    ["Herbalism"] = "약초 채집",
    ["red"] = "빨강",
    ["orange"] = "주황",
    ["yellow"] = "노랑",
    ["green"] = "초록",
    ["grey"] = "회색",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "%s 재생성 시간을 %.1f분으로 갱신했습니다 (학습).",
    ["%s: someone else took the node here - timer started."] = "%s: 다른 사람이 노드를 채집했습니다 - 타이머 시작.",
    ["%s spot looks empty - estimated timer started (~)."] = "%s 위치가 비어 있는 듯합니다 - 추정 타이머 시작 (~).",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d: 위치 %d/%d 확인, 노드 없음.",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d: 노드 %d개가 동시에 준비되었습니다 - 이 그룹은 이제 타이머 %d개를 추적합니다.",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2가 로드되지 않았습니다. 먼저 GatherMate2 (Classic)와 GatherMate2_Data를 설치하고 활성화하세요.",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "GatherMate2 데이터가 없습니다. GatherMate2_Data를 설치한 뒤 /gathermate를 열고 Import에서 약초와 채광 데이터를 가져오세요.",
    ["no map here"] = "이곳엔 지도 없음",
    ["%s: %d added, %d already known"] = "%s: %d개 추가, %d개 이미 알려짐",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "일치하는 노드가 없습니다. /gathermate에서 데이터를 가져왔는지 확인하세요.",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "이 지역에 일치하는 노드가 없습니다. /gathermate에서 데이터를 가져왔는지 확인하세요.",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "가져오기 완료: 새 생성 위치 %d개, 기존 위치 %d개를 정확한 좌표로 병합했습니다.",
    ["This spot is empty"] = "이 위치는 비어 있음",
    ["Group taken by someone"] = "그룹을 누군가 채집함",
    ["Move this spot to group:"] = "이 위치를 그룹으로 이동:",
    ["New"] = "새 그룹",
    ["This group already has a running timer."] = "이 그룹은 이미 타이머가 진행 중입니다.",
    ["No learned spot here to edit."] = "편집할 학습된 위치가 없습니다.",
    ["%s spot moved from G%s to G%d."] = "%s 위치를 G%s에서 G%d(으)로 이동했습니다.",
    ["no active timers"] = "활성 타이머 없음",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "지도",
    ["Overlay"] = "링",
    ["Track"] = "추적",
    ["Options"] = "옵션",
    ["Profile"] = "프로필",
    ["Minimap"] = "미니맵",
    ["Keybinding"] = "단축키",
    ["Rings"] = "링",
    ["Compass"] = "나침반",
    ["While the HUD is on"] = "HUD 켜짐",
    ["While the HUD is off"] = "HUD 꺼짐",
    ["Behaviour"] = "동작",
    ["Minimap addons"] = "미니맵 애드온",
    ["Diagnostics (chat output)"] = "진단 (채팅 출력)",
    ["Profiles"] = "프로필",
    ["HUD size: %s"] = "HUD 크기: %s",
    ["Map opacity: %s"] = "지도 불투명도: %s",
    ["Minimap zoom: %s"] = "미니맵 확대: %s",
    ["Offset X: %s"] = "오프셋 X: %s",
    ["Offset Y: %s"] = "오프셋 Y: %s",
    ["Ring radius: %s"] = "링 반지름: %s",
    ["Second ring: %s"] = "두 번째 링: %s",
    ["Ring thickness: %s"] = "링 두께: %s",
    ["Ring smoothness: %s"] = "링 부드러움: %s",
    ["Button size: %s"] = "버튼 크기: %s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "프로필을 클릭해 선택하거나 새 이름을 입력하세요 (새 프로필은 현재 설정을 복사합니다). 사용 중인 프로필과 “Default”는 삭제할 수 없습니다. 프로필은 모든 캐릭터가 공유하며, 캐릭터마다 자기 프로필을 기억합니다.",
    ["Ring colour..."] = "색상...",
    ["Ring colour"] = "링 색상",
    ["Ring 1"] = "링 1",
    ["Ring 2"] = "링 2",
    ["Clear"] = "지우기",
    ["Auto"] = "자동",
    ["HUD button"] = "HUD 버튼",
    ["Blizzard"] = "블리자드",
    ["Info"] = "정보",
    ["Frames"] = "프레임",
    ["Switch / new"] = "전환/신규",
    ["Delete profile"] = "프로필 삭제",
    ["Reset profile"] = "프로필 초기화",
    ["OK"] = "확인",
    ["Cancel"] = "취소",
    ["Red: %s"] = "빨강: %s",
    ["Green: %s"] = "초록: %s",
    ["Blue: %s"] = "파랑: %s",
    ["Opacity: %s"] = "불투명도: %s",
    ["Compass letters (N E S W)"] = "나침반 글자 (N E S W)",
    ["Heading readout"] = "방향 표시",
    ["Ready-first gathering readout"] = "채집 우선 표시 (준비된 노드 우선)",
    ["Show tracking button"] = "추적 버튼 표시",
    ["Rotate map with player"] = "플레이어에 맞춰 지도 회전",
    ["Show player arrow"] = "플레이어 화살표 표시",
    ["Hide HUD while mounted"] = "탈것 탑승 중 HUD 숨김",
    ["Auto-enable with gathering tracking"] = "채집 추적 시 자동 켜기",
    ["Hide minimap addon skins / buttons"] = "미니맵 애드온 스킨/버튼 숨김",
    ["Deep scan for other minimap addons"] = "다른 미니맵 애드온 정밀 검색",
    ["Debug messages"] = "디버그 메시지",
    ["Not bound"] = "지정 안 됨",
    ["Press a key...  (Esc = cancel)"] = "키를 누르세요... (Esc = 취소)",
    ["Cannot change key bindings in combat."] = "전투 중에는 단축키를 바꿀 수 없습니다.",
    ["Key %s was bound to another action; it now toggles the HUD."] = "%s 키는 다른 동작에 지정되어 있었으며, 이제 HUD를 켜고 끕니다.",
    ["That key cannot be bound."] = "그 키는 지정할 수 없습니다.",
    ["Detected: %s"] = "감지됨: %s",
    ["Current profile: |cffffff00%s|r"] = "현재 프로필: |cffffff00%s|r",
    ["Created and switched to profile %s"] = "프로필 %s을(를) 만들고 전환했습니다",
    ["Switched to profile %s"] = "프로필 %s(으)로 전환했습니다",
    ["Select the profile to delete first."] = "삭제할 프로필을 먼저 선택하세요.",
    ["Deleted profile %s"] = "프로필 %s을(를) 삭제했습니다",
    ["Cannot delete: %s"] = "삭제할 수 없음: %s",
    ["The settings panel is unavailable (it failed to build)."] = "설정 패널을 사용할 수 없습니다 (생성 실패).",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "현재 프로필: |cffffff00%s|r. 사용 가능: %s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <이름> 전환 (새 이름은 현재 프로필을 복사); /gthud profile delete <이름>",
    ["Usage: /gthud profile delete <name>"] = "사용법: /gthud profile delete <이름>",
    ["Click to choose tracking - drag to move"] = "클릭: 추적 선택 - 드래그: 이동",
    ["Click to choose tracking"] = "클릭: 추적 선택",
    ["Random Name"] = "무작위 이름",
    ["Disguise names"] = "이름 가리기",
    ["Fake player name"] = "가짜 캐릭터 이름",
    ["Fake pet name"] = "가짜 펫 이름",
    ["Randomize Names"] = "이름 무작위 생성",
    ["Apply"] = "적용",
    ["Open / close Random Name"] = "무작위 이름 열기 / 닫기",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "아직 지역별 수확 데이터가 없습니다. 먼저 몇 개를 채집하세요.",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "지역별 수확량: %d / %d개 지역 표시 (기록된 채집 수 순)",
    ["Value: %s  (%s/hr)"] = "가치: %s  (%s/시간)",
    ["%d item type(s) without a price, not in Value"] = "가격이 없는 아이템 종류 %d개는 가치에 포함되지 않음",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "아직 집계된 것이 없습니다. 약초나 광석을 획득한 뒤 /gt debug 를 입력해 애드온이 감지하는 내용을 확인하세요.",
    ["Spot note"] = "지점 메모",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "지점 한도 (%d)에 도달했습니다: 방문한 적 없는 오래된 가져온 지점 %d개가 삭제되었습니다.",
    ["Import spots"] = "지점 가져오기",
    ["Left-click to open or close"] = "좌클릭: 열기 / 닫기",
    ["Configure GatherTimes"] = "GatherTimes 설정",
    ["Open / close Settings"] = "설정 열기 / 닫기",
    ["Minimize"] = "최소화",
    ["Shrink to a small info bar"] = "작은 정보 막대로 줄이기",
    ["+%d more"] = "+%d개 더",
    ["Restore"] = "복원",
    ["Minimized"] = "최소화됨",
    ["Session summary"] = "세션 요약",
    ["Select all"] = "전체 선택",
    ["Ctrl+C copies"] = "Ctrl+C 복사",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "분. 표본 수: 주황 <5, 노랑 5-9, 초록 10+. 초록색 학습 시간 = 더 빠름.",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "학습된 추정 시간이 현재 타이머보다 5% 이상 빠르면 자원 재생성 타이머를 갱신합니다.",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "모든 자원의 학습된 재생성 표본과 빈 지점 횟수를 지웁니다. 현재 타이머 설정은 바뀌지 않습니다.",
    ["Changing the interface language reloads the UI."] = "인터페이스 언어를 바꾸면 UI가 다시 로드됩니다.",
    ["Frame skin:"] = "창 스킨:",
    ["Font:"] = "글꼴:",
    ["All enabled resources"] = "활성화된 모든 자원",
    ["Ready alerts enabled for this resource"] = "이 자원의 준비 완료 알림 사용 중",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "활성화하면 자원 이름 위에 마우스를 올릴 때 아이템 상세 정보를 모두 표시합니다. 끄면 이름과 필요한 채집 기술만 표시합니다.",
    ["Debug report"] = "디버그 보고서",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "텍스트를 클릭하고 Ctrl+A, Ctrl+C를 누른 뒤 버그 보고서에 붙여넣으세요.",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (창)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (지역 전리품 합계)   /gt yield current  (현재 지역만)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (미니맵 HUD, /gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (창을 상단 막대로 줄이거나 되돌림)   /gt dock  (막대가 게임 프레임을 아래로 밀어냄: on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (내 지점을 친구와 공유)   /gt report  (디버그 보고서)",
    ["Random colour"] = "무작위 색상",
    ["Copy debug report"] = "디버그 보고서 복사",
    ["Export my spots"] = "내 지점 내보내기",
    ["Other items: %d  (%d types)"] = "기타 아이템: %d  (%d종류)",
    ["  +%d more item types"] = "  기타 아이템 종류 %d개 더",
    ["Checked items listed; Value counts all loot"] = "선택한 아이템을 표시하며 가치는 모든 전리품을 계산합니다",
}

-- Translation review: texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.koKR
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "알림 시간")
    set("All default", "전체 기본값")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "모든 약초와 광석: 필요 기술, 최적 지역, 그리고 지도에서 지역 열기. 다시 클릭하면 돌아갑니다.")
    set("Always show", "항상 표시")
    set("Applies after /reload", "/reload 후 적용")
    set("Arrow, performance, compact map and hover", "화살표, 성능, 간단한 지도 및 마우스 오버")
    set("Auto-fit zoom", "자동 확대")
    set("Auto-fit zoom to the nearest ready node", "가장 가까운 준비된 노드로 자동 확대")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Eagle 지도에서 가장 가까운 준비된 노드로 자동 확대")
    set("Bag items: this zone only", "가방 아이템: 이 지역만")
    set("Best zones (click to open the map)", "최적 지역 (클릭하면 지도 열기)")
    set("Change HUD behaviour.", "HUD 동작을 변경합니다.")
    set("Chips per line: %d", "줄당 칩: %d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "현재 지역에서 위치가 알려진 자원 종류를 고르세요. 지역을 바꾸면 목록이 갱신됩니다.")
    set("Clear timers and alerts when I change zone", "지역을 바꾸면 타이머와 알림 지우기")
    set("Click a herb or ore for its best zones.", "약초나 광석을 클릭하면 최적 지역을 보여줍니다.")
    set("Click again to reset", "다시 클릭하여 초기화")
    set("Click: next page", "클릭: 다음 페이지")
    set("Close the card after a click on a chip", "칩을 클릭한 후 카드 닫기")
    set("Competition detector", "경쟁 감지")
    set("Competition warning OFF", "경쟁 경고 끔")
    set("Competition warning ON", "경쟁 경고 켬")
    set("Drag to move, mouse wheel to resize", "드래그하여 이동, 마우스 휠로 크기 조절")
    set("Drag to move, right-click to reset", "드래그하여 이동, 우클릭하여 초기화")
    set("Distance scale (yards) on the Eagle map", "Eagle 지도의 거리 눈금(야드)")
    set("Eagle map rotates with the camera", "Eagle 지도가 카메라와 함께 회전")
    set("Eagle map size", "Eagle 지도 크기")
    set("Eagle map zoom", "Eagle 지도 확대/축소")
    set("Export and import your spots as text", "지점을 텍스트로 내보내고 가져오기")
    set("Fade when idle", "유휴 시 페이드 아웃")
    set("Farm next", "다음에 채집")
    set("Farm this", "이것을 채집")
    set("Friend and guild online alerts", "친구 및 길드원 접속 알림")
    set("Friend/Guild Notifier (Settings > Look)", "친구/길드 알리미 (설정 > 모양)")
    set("Game default", "게임 기본값")
    set("Goals (on the minimized bar)", "목표 (최소화된 바)")
    set("Graphics quality", "그래픽 품질")
    set("Hide names on screen", "화면에서 이름 숨기기")
    set("Hover tooltips on the Eagle map", "Eagle 지도 마우스 오버 툴팁")
    set("Hover tooltips on the HUD map", "HUD 지도 마우스 오버 툴팁")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "바에서 아무것도 변하지 않은 채 페이드 아웃되기까지의 시간. '유휴 시 페이드 아웃'과 함께만 사용됩니다.")
    set("Idle time: %s", "유휴 시간: %s")
    set("Inventory and session summary", "인벤토리 및 세션 요약")
    set("Item icon on chips", "칩의 아이템 아이콘")
    set("Item tooltip", "아이템 툴팁")
    set("Items looted", "획득한 아이템")
    set("Keep window visible", "창을 계속 표시")
    set("Layer 1", "레이어 1")
    set("Leave now", "지금 떠나기")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "좌클릭: 다음 소리. 우클릭: 이전 소리. 클릭할 때마다 소리가 재생됩니다.")
    set("Likely ready", "준비 가능성 높음")
    set("Look preset", "모양 프리셋")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "같은 자원의 가까운 지점을 지도의 하나의 핀으로 합치고 묶음 크기를 표시합니다.")
    set("Minimize settings (right-click the - button in the main window)", "최소화 설정 (주 창의 - 버튼 우클릭)")
    set("Mob and NPC tooltip hides after a delay", "몬스터 및 NPC 툴팁은 지연 후 사라짐")
    set("Mobs killed", "처치한 몬스터")
    set("Move soft-target indicator", "소프트 타깃 표시기 이동")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "핑 소리와 친구/길드 음성 음소거 또는 해제")
    set("N ready", "N개 준비됨")
    set("Name is online", "이름이 접속 중")
    set("Nodes per group", "그룹당 노드")
    set("Nothing new or changed since the mark.", "표시 이후 새로운 변경 사항 없음.")
    set("Notifications and sounds", "알림 및 소리")
    set("Open map", "지도 열기")
    set("Open or close the friends' health window.", "친구의 건강 창 열기 또는 닫기.")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "GTMouse 설정 열기: 마우스 시점, 감도, 커서 보조 기능.")
    set("Page %d of %d", "%d / %d 페이지")
    set("Player arrow", "플레이어 화살표")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "귓속말을 받으면 소리를 재생합니다. 소리는 모양에서 선택합니다")
    set("Pop-up and sound when someone signs on or off", "누군가 접속하거나 나갈 때 팝업과 소리")
    set("Pulse ready nodes", "준비된 노드 깜빡이기")
    set("Ready nodes only", "준비된 노드만")
    set("Ready-node markers", "준비된 노드 마커")
    set("Repeat every", "반복 간격")
    set("Reset position", "위치 초기화")
    set("Reset this tab", "이 탭 초기화")
    set("Route skill-ups", "기술 상승 경로")
    set("Ring segments", "고리 세그먼트")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "경로 선이 꺼져 있습니다. 탐색 > 경로 > 지도에 경로 그리기를 켜세요.")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "관찰된 채집이 최소 여섯 번인 지점으로만 경로를 만듭니다. 가져온 미방문 지점은 확인되지 않았습니다.")
    set("Show circles for all tracked items", "추적 중인 모든 아이템에 원 표시")
    set("Show each item's icon in its map pin label.", "지도 핀 라벨에 각 아이템의 아이콘을 표시합니다.")
    set("Show item icons on pins", "핀에 아이템 아이콘 표시")
    set("Show my arrow on the map", "지도에 내 화살표 표시")
    set("Show or hide all ready-node circles on the HUD map.", "HUD 지도의 준비된 노드 원을 모두 표시하거나 숨깁니다.")
    set("Show or hide the main window", "주 창 표시 또는 숨기기")
    set("Show ready-node circles", "준비된 노드 원 표시")
    set("Shows a map during Eagle Eye and similar spells", "Eagle Eye 등 비슷한 주문 사용 중 지도 표시")
    set("Size: %s", "크기: %s")
    set("Skill-up colours:", "기술 상승 색상:")
    set("Slash commands", "슬래시 명령어")
    set("Smart nearby clusters", "똑똑한 근처 묶음")
    set("Soft-target indicator", "소프트 타깃 표시기")
    set("Sort by urgency", "긴급도순 정렬")
    set("Summary frame opacity: %s", "요약 창 불투명도: %s")
    set("Switch to the Groups frame", "그룹 창으로 전환")
    set("Switch to the normal bar", "일반 바로 전환")
    set("The main window", "주 창")
    set("There is no loot", "전리품이 없습니다")
    set("There is no loot.", "전리품이 없습니다.")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "약초 채집이나 채광 기술을 추적하고, 알려진 지역을 찾고, 약초/광석 안내서를 둘러보세요.")
    set("Tracking button on HUD", "HUD의 추적 버튼")
    set("Tracking button size", "추적 버튼 크기")
    set("Turn it on / off", "켜기 / 끄기")
    set("Unit tooltip timer", "대상 툴팁 타이머")
    set("Use confirmed locations only", "확인된 위치만 사용")
    set("Welcome to GatherTimes", "GatherTimes에 오신 것을 환영합니다")
    set("What's new", "새로운 기능")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "지역을 바꾸거나 마을, 도시, 여관에 들어가면 모든 타이머와 대기 중인 준비 소리/알림이 지워집니다. 학습된 시간은 유지됩니다. 기본값은 꺼짐.")
    set("Whisper sound", "귓속말 소리")
    set("Your arrow (body position) on the Eagle map", "Eagle 지도의 내 화살표(몸 위치)")
    set("Zone level %d-%d", "지역 레벨 %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "HUD 지도가 툴팁을 위해 마우스를 가져갈 키. 클릭하여 전환: auto, ctrl, shift, always.")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "켜기: 그룹 카드(G 버튼)에서 칩을 좌클릭하면 카드가 닫히고 일반 바가 표시됩니다. 끄기: 카드가 열린 채로 유지됩니다.")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "켜기: 아래 시간 동안 어떤 그룹도 상태(준비, 대기, 유휴)가 바뀌지 않으면 최소화된 바가 페이드 아웃됩니다. 바를 변경하거나 마우스를 올리면 다시 나타납니다.")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "켜기: 표시된 집 또는 월드 핑이 빨간색이 되면(500ms 이상) 소리가 재생되고, 아래 설정한 시간 뒤 반복됩니다.")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "켜기: 여러 아이템이 표시되면 각 칩이 해당 아이템의 아이콘으로 시작합니다. 예: [아이콘] G1. 끄기: 칩에 Gx만 표시.")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "켜기: 준비된 노드는 아이템 색상으로 커지며 사라지는 고리를 받습니다. 끄기: 작은 고정 원.")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "켜기: 주 창이 선택한 아이템으로 필터링되어 있어도, 활성화된 모든 약초와 광석의 준비된 노드 원을 표시합니다. 끄기: 현재 선택을 따릅니다.")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "켜기: 화살표가 Eagle 지도의 중앙에 머물러, 독수리가 정찰하는 동안 몸의 위치와 바라보는 방향을 볼 수 있습니다. 노드와 고리는 이 지점에서 측정됩니다.")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "XP 요약 창 배경의 불투명도 (XP 버튼 켜짐 후 G 버튼). 낮추면 뒤의 게임이 보입니다. 글자는 항상 선명하게 보입니다.")
    set("Reset", "초기화")
    set("Popup", "팝업")
    set("Pet", "펫")
    set("pet", "펫")
    set("Ring 1", "고리 1")
    set("Ring 2", "고리 2")
end
