-- koKR_help.lua : 도움말 패널의 한국어 텍스트 (주제별 한 블록, UI/Panels/PanelHelp.lua 참고)
local _, GT = ...
GT.locales = GT.locales or {}
GT.locales.koKR = GT.locales.koKR or {}
GT.helpText = GT.helpText or {}

-- topic tab captions (the buttons are ~54 px wide: keep them short)
GT.locales.koKR["Start"] = "시작"
GT.locales.koKR["Panels"] = "패널"
GT.locales.koKR["Tips"] = "팁"
GT.locales.koKR["HUD"] = "HUD"
GT.locales.koKR["Cmds"] = "명령"
GT.locales.koKR["Credits"] = "제작 정보"

local H = "|cffffd100"      -- heading colour
local E = "|r"

local T = {}

T.hud = H .. "미니맵 HUD" .. E .. [[

실제 미니맵을 화면 전체에 크게 반투명하게 표시합니다. 선택적으로 원, 나침반 글자, 방향, 준비 우선 및 경로 진행 정보를 표시하며 채집 핀도 계속 나타납니다.

]] .. H .. "켜기 / 끄기" .. E .. [[

- 메인 창의 미니맵 HUD 버튼을 좌클릭합니다.
- /gt hud (또는 /gthud)를 입력합니다.
- 키 사용: HUD 설정 > 지도 탭 > 키 지정 (키 버튼을 누르고 키 입력, Esc 취소, 지우기로 제거). 키 설정 > 애드온 > GatherTimes에도 있습니다.
- 선택 사항: 채집 추적이 활성화되면 자동으로 켭니다 (HUD 설정 > 옵션).

]] .. H .. "HUD 설정 (HUD 버튼 우클릭)" .. E .. [[

- 지도: HUD 크기, 지도 불투명도 (0%는 지도는 비어 있고 핀만 보임, 100%는 불투명; 10단계), 미니맵 확대, 키 지정.
- 원: 반경, 두 번째 원, 두께, 부드러움, 원 스타일 (선, 줄무늬 또는 점: 버튼으로 순환), 원 밀도, 원 색상 (원 색상...을 누르면 선택 창이 열립니다. 각 원의 슬라이더와 열린 원 탭의 원 색상을 무작위로 정하는 버튼이 있습니다), 나침반 글자 (N E S W), 방향 표시, 준비 우선 채집 표시 (가장 가까운 준비 노드, 없으면 가장 가까운 재생성 노드), 경로 진행 표시 (현재 계획 경로의 단계). 각 표시를 개별적으로 켜거나 끌 수 있습니다.
- 추적: HUD가 켜져 있을 때 추적 버튼 (크기 20-80 px 및 위치)과 HUD가 꺼져 있을 때의 동작 (auto, own 또는 stock).
- 옵션: 플레이어를 따라 지도 회전, 플레이어 화살표, 탈것 탑승 중 HUD 숨기기, 채집 추적 시 자동 활성화, /reload 또는 로그인 후 HUD 복구, 미니맵 애드온 스킨 숨기기, 진단.
- 프로필: 여러 모양을 저장, 전환 또는 삭제합니다. 프로필은 모든 캐릭터가 공유하지만 각 캐릭터는 개별 설정을 기억합니다.
- 프로필 초기화는 기본값을 복원합니다.]]

T.credits = H .. "GatherTimes 0.26.2" .. E .. [[

제작자: miRidinsa
웹사이트: https://github.com/ridinsa/
라이선스: GNU GPL v3 이상 (애드온 폴더의 LICENSE 파일 참고).

]] .. H .. "라이브러리" .. E .. [[

- Fix: packaging: GTBag, GTMouse and the other add-ons now install as their own top-level folders, so every feature loads.
- New: item dropdown search box, All / None buttons and colour marks.
- New: G / B buttons switch between the bar and the Groups frame; < > sets chips per line.
- New: GTTips module: the unit tooltip hides after a set time.
- Change: Groups frame tidied up and sized to its content.
- Fix: HUD map tooltips no longer lag behind the cursor.
- Cleanup: unused code, settings and translations removed.

]] .. H .. "임의 이름" .. E .. [[

HideUnitNames 모듈 내장 사본입니다 (동일한 이름의 독립형 애드온도 지원하며, 해당 애드온이 로드되면 내장 사본은 비활성화됩니다).

]] .. H .. "새로운 기능" .. E .. [[

- 신규: 타이밍 옵션 "지역을 바꿀 때 타이머와 알림 지우기" (기본 꺼짐). 학습한 시간은 유지됩니다.
- 신규: 마을이나 도시에 들어가면 GatherTimes 경로 지점이 지워지고, 경로 및 가장 가까운 노드 화살표는 꺼진 상태로 유지됩니다.
- 신규: fps / 핑 줄에 레이어, 내구도, 게임 시간과 현지 시간을 표시할 수 있습니다 (핑 탭).
- 신규: "버프를 바와 같은 높이로"와 "위쪽 간격" 슬라이더 (최소화 > 바, Titan Panel 등용).
- 신규: 무작위 이름, 미니 XP, 알림, 독수리 지도는 필요할 때 불러옵니다: `/gt module <이름> on|off`, `/gt modules`.
- 신규: 지역 변경 시 GatherMate2 데이터를 가져오는 도구 옵션, HUD의 "레이어 정보 숨기기".
- 변경: 타이머와 핀은 항상 현재 지역만 표시합니다 (지역 전용 옵션 제거).
- 변경: CPU와 메모리 사용량 감소, 지점 내보내기/가져오기는 필요할 때 불러옵니다 (GatherTimes_Share).

]] .. H .. "도우미 애드온" .. E .. [[

- HereBeDragons: 핀에 필요합니다.
- GatherMate2: 노드 데이터를 가져올 수 있습니다.
- TomTom: 화살표와 경로 웨이포인트를 표시합니다.

]] .. H .. "번역" .. E .. [[

Locales 폴더의 언어 파일입니다. 번역을 도와주신 분들과 디버그 보고서를 보내주신 모든 분께 감사드립니다.]]

T.start = H .. "GatherTimes에 오신 것을 환영합니다" .. E .. [[

현재 지역에서 약초와 광석이 언제 다시 생기는지 추적하고, 노드가 생기는 위치를 기억하며, 주 창, 미니맵, 세계 지도에 표시합니다.

]] .. H .. "빠른 시작" .. E .. [[

1. /gt 명령으로 창을 엽니다.
2. 노드(아래)를 클릭하고 채집하는 약초 / 광석을 체크합니다.
3. 채집합니다. 노드에서 전리품을 얻는 순간 타이머가 시작됩니다.
4. 주 창의 표를 확인합니다. 노드가 준비되면 화면 알림, 소리, 그리고 가까이 있을 때 알림음을 받습니다.

]] .. H .. "주 창" .. E .. [[

- 드롭다운(위): 체크한 모든 노드 또는 하나만 표시합니다.
- 열린 아이템 드롭다운에는 가방 개수가 오른쪽 정렬로 표시되며, 닫혀 있고 선택된 아이템에는 표시되지 않습니다.
- 표: 가까이 있는 노드 묶음마다 한 줄입니다. G1, G2... 는 지도에서도 보이는 그룹 번호입니다.
- 상태: Waiting = 모든 노드가 아직 카운트다운 중입니다. 2/3 up = 일부가 돌아왔습니다. Ready = 모두 돌아왔습니다. Idle = 실행 중인 타이머가 없습니다.
- 노드는 다시 나타난 뒤 잠시 Ready 상태로 있다가 Idle로 바뀝니다(얼마나 유지할지는 설정 > 일반 > 준비 상태 유지 시간에서 정합니다).
- 알림은 타이머당 한 번만 보냅니다. 거리는 설정 > 일반에서 조절하고, 노드 > Alert에서 자원별로 알림을 켜거나 끕니다.
- 미니맵 HUD 켜기/끄기 버튼: 왼쪽 클릭으로 HUD를 켜거나 끄고, 오른쪽 클릭으로 HUD 설정을 엽니다. HUD가 켜져 있으면 녹색, 꺼져 있으면 회색으로 표시됩니다.
- 서버와 게임 모드 표시는 타이머 표 아래에 나타납니다.
- 아래의 5개 버튼은 패널을 엽니다. 같은 버튼을 다시 클릭하면 패널이 닫힙니다.
- 제목 표시줄을 드래그하면 창을 옮길 수 있습니다. 제목에는 현재 지역이 표시됩니다.
- 제목 표시줄의 ? 버튼은 이 도움말을 엽니다.
- 제목 표시줄의 - 버튼은 창을 화면 위쪽을 따라 있는 얇은 막대로 줄입니다. 오른쪽 클릭으로 최소화 설정을 엽니다. 막대에는 아이템 드롭다운, 그룹마다 칩 하나, 세션 골드, 창을 되돌리는 "+" 버튼이 있습니다. 골드를 오른쪽 두 번 클릭하면 세션을 초기화합니다(요약은 먼저 채팅에 출력됩니다).
- XP 버튼(막대 위): 타이머 대신 영웅과 소환수 XP를 한 줄로 보여 줍니다: 레벨까지 남은 전투, 시간당 XP, 레벨까지 남은 시간, 전투 타이머, 최근 획득량. 다시 클릭하거나 목록에서 항목을 고르면 돌아갑니다. 2분 넘게 가만히 있던 시간은 시간당 XP에서 제외됩니다(최소화 설정 > XP > 대기 시간 제외). 버튼에 마우스를 올리면 세션 기록이 보입니다: 최근 세션의 날짜, 주요 지역, 시간당 XP, 시간당 골드(캐릭터당 10개 저장, 5개 표시)와 최고 세션 줄. 세션은 /gt xp reset 또는 10분 넘게 지난 뒤 다음 로그인 때 끝나며, /reload는 세션을 이어 갑니다.
- 목표(최소화 설정 > Goals): 골드(이번 세션에 모을 양), 레벨, 숙련도(mining 300, herb 225), 시간(스스로 정한 시간) 입력칸이 있습니다. Enter로 설정하고 비우면 지웁니다. 채팅에서 /gt xp goal level 40 또는 /gt xp goal 500g 로도 같습니다. 막대 아래쪽의 가는 띠가 목표에 다가갈수록 차오르며(목표가 둘이나 셋이면 나눠 씀), XP 줄에는 달성률과 이번 세션 속도 기준 남은 시간이 표시되고, 목표를 달성하면 메시지와 소리가 한 번 나옵니다. 시간을 설정하면 시간이 빠듯할 때 주황색, 뒤처지면 빨간색이 됩니다. /gt xp goal off 는 모든 목표를 지우며, 달성한 목표는 다음 로그인 때 지워집니다.

]]

T.panels = H .. "타이머" .. E .. [[

실행 중인 모든 타이머(준비된 것이 먼저: Grp, 노드, 시간)와 세션 합계입니다. Clear waypoint는 화살표를 지웁니다. Show summary는 세션 요약(아이템, 골드 가치, 시간당 골드)을 복사할 수 있는 상자에 엽니다. Reset session은 먼저 요약을 출력한 뒤 세션 시간을 다시 시작하고 개수를 지웁니다.

]] .. H .. "노드" .. E .. [[

무엇을 어떻게 추적할지 고릅니다.
- On: 약초 / 광석을 추적하려면 체크합니다.
- Min: 재생성 시간(분). 새 숫자를 입력하고 Enter를 누릅니다.
- Col: 지도와 목록에서 노드의 색. 왼쪽 클릭 = 다음 색, 오른쪽 클릭 = 이전 색.
- Alert: 이 자원의 준비 알림을 켜거나 끕니다. 이 확인은 주 드롭다운에 자원이 표시되는지와 무관합니다.
- Sound: 알림음. 클릭 = 다음(미리 듣기 재생), 오른쪽 클릭 = 이전.
- Dropdown: 전체 / 약초 / 광석. List all: 현재 지역뿐 아니라 모든 노드를 표시합니다.
- Nodes per group: 몇 개의 가까운 노드가 한 그룹(G1, G2...)을 이루는지.
- Nodes up per group: 그룹이 준비된 것으로 보려면 몇 개가 돌아와야 하는지.
- Select All, Select None, Reset(기본 시간으로 되돌림).
- 주 창의 열린 아이템 드롭다운에는 가방에 있는 해당 자원의 개수도 표시되며, 선택된 버튼에는 개수가 표시되지 않습니다.

]] .. H .. "내비" .. E .. [[

- 경로: 켜진 약초 / 광석 하나 또는 켜진 모든 자원을 고르면, Build route가 활성 타이머를 지나는 경로를 계획합니다. Next step은 다음 단계로 넘어가고, Clear route는 경로를 지웁니다. 옵션에는 준비된 노드만, 지도에 경로 그리기, 자동 화살표, 최대 노드 수, 시간 범위가 있습니다. 재고가 목표량보다 적은 자원을 우선하려면 재고가 낮은 자원 우선(가방만 해당)을 사용하세요.
- 표시: 지도와 미니맵에 생성 핀 표시, 그룹 라벨(G1, G2...) 표시, 다른 아이템은 점으로 표시, 이번 세션에서 채집한 노드 숨기기, 노드를 오른쪽 클릭하면 그룹 메뉴, 채집 중 노드 오프셋, 그리고 Refresh pins. 세션을 초기화하면 채집한 노드 필터도 지워집니다.
- 화살표: TomTom 연동, 가장 가까운 노드를 가리키는 화살표, 경로의 다음 노드로 자동 전환, 화살표 거리, Waypoint to nearest. TomTom 애드온이 필요합니다.

]] .. H .. "시간" .. E .. [[

노드별: Now = 현재 사용 중인 재생성 시간. Learned (n) = 직접 방문하며 측정한 범위, 빠른 전형값(예: 10.5-12.0), n = 측정 횟수(5회 미만 주황, 5~9회 노랑, 10회 이상 초록; 초록색 학습 시간은 전형값이 Now보다 빠르다는 뜻입니다; * = Per zone 모드에서 표시되는 아이템 전체 값). 재생성 시간은 편차가 있으므로 이 범위 안의 값을 예상하세요. Apply / auto-apply는 오른쪽의 전형값을 사용합니다. Taken = 노드가 빈 채로 발견된 빈도.
- Learned times: Per item(약초 / 광석마다 학습 시간 하나, 기본값) 또는 Per zone(현재 지역에 측정값이 5개 쌓이면 그 지역 기준).
- One shared timer per group, Detect empty nodes, Use game messages, Auto-adjust learned times(짧거나 길게, 기본 시간의 두 배를 넘지 않음). 지역 스위치는 설정 > 일반에 있습니다.
- Apply all faster는 학습 시간을 Now로 복사합니다. Reset learned timings는 학습 시간을 지웁니다.

]] .. H .. "설정" .. E .. [[

- 일반: 화면 알림과 Alert time, 준비 알림 거리의 최소값과 최대값(0이면 해당 한계 없음), 채팅에서 점검 공지가 나오면 알림(깜빡임 색 1-7), 낮은 체력 경고(하드코어), 준비 상태 유지 시간, 그리고 현재 있는 지역의 타이머와 노드만 표시.
- 화면: 지도 글자 크기, 창 크기, 이동 중 반투명, 창 계속 보이기(ESC로 닫히지 않음), 마우스를 올렸을 때 아이템 툴팁. 언어 드롭다운은 Look에 있으며 UI를 다시 불러온 뒤 적용됩니다(표시: "w/reload").
- Look: 언어, Frame skin(창과 툴팁의 색상 테마. Pastel Pink와 Sakura는 어두운 글자에 얇은 테두리를 사용), Font(Friz Quadrata, Arial Narrow, Skurri, Morpheus, 또는 클라이언트에 있으면 Friends), Font size(80%~130%). 한국어, 중국어, 일본어, 러시아어는 자체 글꼴을 유지하므로 이들에게는 글꼴 선택 대신 안내 문구가 표시됩니다.
- 도구: 애드온과 보조 애드온의 상태, Import GatherMate2, Clear learned spawn points, Export my spots / Import spots(친구와 노드 공유), Copy debug report(버그 보고용 텍스트 블록), Reset timers, Start a new session at login, 그리고 오류 기록.

]] .. H .. "인벤토리와 세션 요약" .. E .. [[

열린 아이템 드롭다운에는 각 아이템 옆에 가방 개수가 표시되며, 선택된 아이템 버튼에서는 개수가 숨겨집니다. 타이머 패널에는 세션 합계가 표시됩니다. Show summary는 같은 요약을 엽니다. Reset session은 먼저 요약을 출력한 뒤 개수를 지우고 세션 시계를 다시 시작합니다. 인식된 채집 전리품만 집계됩니다. Reset session은 세션 전용 채집 노드 필터도 지웁니다.

]] .. H .. "무작위 이름" .. E .. [[

주 창의 설정 버튼을 오른쪽 클릭하면 열립니다(다시 오른쪽 클릭하면 닫힘). 스트리밍이나 스크린샷을 위해 화면에서 내 이름을 가립니다. 다른 플레이어에게는 여전히 실제 이름이 보입니다.
- Disguise names: 가리기를 켜거나 끕니다. 켜져 있는 동안에는 다른 플레이어의 이름도 숨겨집니다(게임의 이름 설정을 통해 처리되며, 끄면 원래대로 돌아갑니다).
- Hide party / raid names: 화면에서 파티와 공격대 이름 표시를 따로 숨깁니다.
- Fake player name / Fake pet name: 대신 표시할 이름. 이름을 입력하고 Enter 또는 Apply를 누릅니다. 최대 12자.
- Randomize Names: 새 무작위 이름과 가짜 레벨을 고릅니다. Random level range 슬라이더는 최대 레벨을 정합니다. Opacity는 창 배경을 흐리게 하면서 글자는 읽기 쉽게 유지합니다.
- 표시 위치: 내 유닛 프레임(나 자신이나 펫을 대상으로 선택했을 때도), 유닛 툴팁, 캐릭터 창 제목, 채팅. 가리기가 켜져 있으면 일치하는 캐릭터 이름은 아이템 툴팁에서도 숨겨집니다.
- 명령어: /hun (가리기 켜기/끄기), /hun player <n>, /hun pet <n>, /hun random, /hun status, /hun help.
- 독립형 HideUnitNames 애드온이 로드되어 있으면 여기의 무작위 이름은 꺼집니다. 그 애드온을 사용하세요.

]]

T.tips = H .. "그룹" .. E .. [[

가까이 있는 노드는 하나의 그룹으로 취급되므로, 노드를 하나씩 보는 대신 그룹 전체가 돌아왔는지 확인할 수 있습니다. One shared timer per group(시간 패널)을 켜면 그룹에 타이머가 하나만 생깁니다.

]] .. H .. "노드 수정하기(세계 지도)" .. E .. [[

세계 지도에서 타이머 텍스트나 노드 핀을 오른쪽 클릭하면 작은 메뉴가 열립니다(내비 > 표시에서 켜세요):
- 이 노드는 비어 있음: 다른 사람이 가져갔습니다.
- 그룹을 다른 사람이 가져감: 그룹 전체가 이미 채집되었습니다.
- 이 노드를 그룹으로 옮기기: 다른 그룹(1, 2, 3... 또는 New)에 넣습니다.
- 짧은 메모를 입력하고 Save note를 클릭하면 이 노드에 알림을 붙입니다. 노드에 마우스를 올리면 메모가 보입니다. 메모는 노드와 함께 저장됩니다.
미니맵에서는 이 메뉴가 열리지 않습니다. 내비 > 표시에서 끌 수 있습니다.

]] .. H .. "재생성 시간을 학습하는 방법" .. E .. [[

노드가 돌아와 전리품을 얻을 때마다, 그 노드가 재생성된 전리품 이후의 시간이 저장됩니다(여러 노드가 동시에 돌아온 그룹에서는 최근 전리품 중 가장 오래된 것을 기준으로 합니다). 애드온은 너무 짧거나 너무 긴 간격을 무시하고, 측정값의 중간값(전형값)까지의 가장 빠른 4분위 값을 15초 단위로 반올림해 시간 패널에 보여줍니다. Apply와 auto-apply는 중간값을 사용합니다. 값을 표시하려면 측정 3회, 자동 적용하려면 5회가 필요합니다.

]] .. H .. "친구와 노드 공유하기" .. E .. [[

설정 > 도구 > Export my spots(또는 /gt export)를 누르면 내 노드가 한 줄의 텍스트로 표시됩니다. 상자를 클릭하고 Ctrl+C를 누른 뒤 친구에게 보내세요. 친구는 Import spots(또는 /gt import)를 열어 Ctrl+V로 붙여넣고 Import를 클릭합니다. 아이템, 지역, 위치만 공유되며 타이머와 개수는 공유되지 않습니다. 이미 가진 노드는 그대로 두며, 전달 중에 잘린 텍스트는 절반만 가져오지 않고 거부합니다.

]] .. H .. "보조 애드온" .. E .. [[

- HereBeDragons: 지도와 미니맵 핀에 필요합니다. 설치하세요.
- GatherMate2: 설정 > 도구 > Import GatherMate2는 알고 있는 노드 위치를 추가합니다.
- TomTom: 화살표와 경로 웨이포인트를 표시할 수 있게 합니다.

]] .. H .. "문제가 있나요?" .. E .. [[

- 핀이 없음: HereBeDragons를 설치하세요. 설정 > 도구에서 찾은 항목을 확인할 수 있습니다.
- 타이머가 시작되지 않음: /gt debug를 입력하고 노드에서 전리품을 얻으면, 애드온이 무엇을 보는지 출력합니다.
- 오류는 설정 > 도구 > Error log에 나열됩니다(클릭 후 Ctrl+A, Ctrl+C로 복사).
- 문제나 다른 애드온과의 충돌을 보고하려면: 설정 > 도구 > Copy debug report(또는 /gt report)를 눌러 텍스트를 복사하고 보고서에 붙여넣으세요.
- 잘못된 노드나 그룹: 세계 지도에서 그 노드를 오른쪽 클릭하세요.]]

T.cmds = H .. "슬래시 명령어" .. E .. [[

/gt - 주 창 열기 또는 닫기
/gt list - 채팅에 활성 타이머 출력
/gt stats - 채팅에 세션 합계 출력
/gt yield - 지역과 아이템별 저장된 수확량(상위 10개 지역)
/gt yield current - 현재 지역의 수확량 합계
/gt debug - 전리품 감지 메시지 켜기 / 끄기
/gt profile start | stop | report - 타이머 루프 프로파일링
/gt hud - 미니맵 HUD(아래 참조)
/gt min - 막대로 최소화하거나 창을 다시 표시
/gt xp - 최소화된 막대의 XP 모드 (추가: /gt xp reset, /gt xp session, /gt xp history, /gt xp goal level 40, /gt xp goal 500g, /gt xp goal off)
/gt dock - 막대가 게임의 상단 프레임을 아래로 밀어냄(켜짐) 또는 가리기만 함(꺼짐)
/gt export - 내 노드를 공유용 텍스트로 표시
/gt import - 친구의 텍스트에서 노드 가져오기
/gt report - 버그 보고서에 붙여넣을 디버그 보고서
/gthud - /gt hud와 같음
/hun - 무작위 이름(패널 > 설정 > 무작위 이름 참조)

]] .. H .. "HUD 명령어" .. E .. [[

/gthud - HUD 켜기 / 끄기
/gthud on | off
/gthud config - HUD 설정 열기
/gthud size 800 - HUD 크기(150~1400)
/gthud alpha 0.5 - 지도 투명도(0~1)
/gthud zoom 3 - 미니맵 확대(0~5)
/gthud rotate - 플레이어와 함께 회전 켜기 / 끄기
/gthud ring 150 - 원의 반지름(px, 0 = 끄기)
/gthud ring2 300 - 두 번째 원
/gthud ringthick 2 - 원의 두께(1~10)
/gthud ringseg 96 - 원의 부드러움(8~256)
/gthud ringstyle solid | stripes | dots - 원 스타일
/gthud ringdensity 24 - 원 둘레의 줄무늬 또는 점 개수(4~128)
/gthud ringcolor 1 1 1 0.8 - 빨강 초록 파랑 투명도
/gthud ringcolor2 1 1 1 0.8 - 두 번째 원의 색
/gthud dirs - 나침반 문자 켜기 / 끄기
/gthud heading - 방향 표시 켜기 / 끄기
/gthud tracking - 추적 버튼 켜기 / 끄기
/gthud tracksize 50 - 추적 버튼 크기(20~80)
/gthud trackpos 0 0 - 현재 HUD 상태의 추적 버튼 위치 오프셋
/gthud trackmode auto | own | stock - HUD가 꺼져 있을 때의 추적 버튼
/gthud arrow - 플레이어 화살표 켜기 / 끄기
/gthud addons - 미니맵 애드온의 스킨과 버튼 숨기기 켜기 / 끄기
/gthud scan - 미니맵 애드온 심층 검사 켜기 / 끄기
/gthud mountfade - 탈것 탑승 중 HUD 숨기기 켜기 / 끄기
/gthud autogather - 채집 추적과 함께 자동 켜기 켜기 / 끄기
/gthud profile - 프로필 목록 표시. /gthud profile <n>은 전환하거나 새로 만듦
/gthud profile delete <n> - 프로필 삭제(Default와 활성 프로필은 삭제할 수 없음)
/gthud status | info | frames | debug - 상태, 진단 또는 디버그 메시지
/gthud reset - 현재 프로필 초기화
/gthud help - 명령어 도움말 표시]]

GT.helpText.koKR = T
