-- jaJP.lua : 日本語 (Japanese)
-- Key = the English text used in the code, value = the Japanese text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Texts that sit on buttons / tabs / table headers are kept SHORT on purpose (the buttons are only ~54 px wide,
-- about 4 Japanese characters); anything that is still too wide is shrunk automatically by GT.FitText (UI/Style.lua).
-- Japanese needs a CJK font on a Western client: see GT.LANG_FONTS in Locales/Locales.lua.
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.jaJP = {
    -- ===== main window / buttons =====
    ["Timers"] = "タイマー",
    ["Nodes"] = "ノード",
    ["Nav"] = "ナビ",
    ["Timing"] = "時間",
    ["Settings"] = "設定",
    ["Help"] = "ヘルプ",
    ["Minimap HUD"] = "ミニマップHUD",
    ["How to use GatherTimes"] = "GatherTimes の使い方",
    ["All checked"] = "全て選択済み",
    ["Click again!"] = "もう一度クリック！",

    -- ===== main table =====
    ["Group"] = "グループ",
    ["Status"] = "状態",
    ["Timer"] = "タイマー",
    ["Idle"] = "待機",
    ["Ready"] = "出現",
    ["Waiting"] = "待ち",
    ["up"] = "出現",
    ["%d items, %d groups, %d spots"] = "%d 品目、%d グループ、%d 地点",
    ["%d groups, %d spots"] = "%d グループ、%d 地点",
    ["No %s spots learned in this zone yet."] = "このゾーンで学習した %s の地点はまだありません。",
    ["No spots learned in this zone yet - gather something."] = "このゾーンで学習した地点はまだありません - 採集してみましょう。",
    ["scroll for more"] = "スクロールで続きを表示",
    ["In bags: |cffffd100%d|r"] = "バッグ：|cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   銀行：|cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "出現",
    ["%d yd"] = "%d yd",
    ["Next: nothing in range"] = "次：範囲内なし",
    ["Next: %s%s - %s - %d yd"] = "次：%s%s - %s - %d yd",
    ["Left-click: TomTom waypoint"] = "左クリック：TomTom ウェイポイント",
    ["Grp"] = "組",
    ["Node"] = "ノード",
    ["Time"] = "時間",
    ["No active timers - go gather something"] = "動作中のタイマーはありません - 採集に行きましょう",
    ["Clear waypoint"] = "WP解除",
    ["Reset session"] = "集計リセット",
    ["Waypoint cleared."] = "ウェイポイントを解除しました。",
    ["Session: %dh %02dm"] = "セッション：%d時間%02d分",
    ["%s: %d  (%.0f/hr)"] = "%s：%d  (%.0f/時)",
    ["Total: %d  (%.0f/hr)"] = "合計：%d  (%.0f/時)",
    ["LOW HEALTH %d%%"] = "体力低下 %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "標準",
    ["Raid Warning"] = "レイド警告",
    ["Raid W"] = "警告",
    ["Ready Check"] = "レディチェック",
    ["Ready C"] = "確認",
    ["Alarm"] = "アラーム",
    ["Level Up"] = "レベルアップ",
    ["Map Ping"] = "ピン",
    ["None"] = "なし",
    ["Left / right click to change colour"] = "左/右クリック：色を変更",
    ["All"] = "全て",
    ["Herbs"] = "薬草",
    ["Ore"] = "鉱石",
    ["Ores"] = "鉱石",
    ["All nodes"] = "全て",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "上のリストで薬草か鉱石を選ぶと、グループ設定を編集できます。",
    ["On"] = "有効",
    ["Min"] = "分",
    ["Col"] = "色",
    ["Sound"] = "音",
    ["all zones"] = "全ゾーン",
    ["all zones (no data here yet)"] = "全ゾーン (データなし)",
    ["this zone"] = "このゾーン",
    ["This zone only"] = "このゾーンのみ",
    ["List all"] = "全て表示",
    ["Nodes per group: %s"] = "グループあたりのノード：%s",
    ["Nodes up per group (at least): %s"] = "グループの出現ノード数 (最低)：%s",
    ["Item tooltip on hover"] = "ホバーでアイテム情報を表示",
    ["Select All"] = "全選択",
    ["Select None"] = "全解除",
    ["Reset"] = "リセット",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "%d 個のノードをリセット：時間・色・音を初期値に戻しました (音 = なし)。",

    -- ===== Nav panel =====
    ["Route"] = "ルート",
    ["Markers"] = "マーカー",
    ["Arrow"] = "矢印",
    ["Only include ready nodes"] = "出現中のノードのみ",
    ["Draw route on map"] = "マップにルートを描画",
    ["Max route nodes: %s"] = "ルートの最大ノード数：%s",
    ["Time window: %s sec"] = "時間範囲：%s 秒",
    ["Build route"] = "ルート作成",
    ["Next step"] = "次へ",
    ["Clear route"] = "消去",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "資源を1つ、または有効なものすべてを選択。稼働中のタイマーを通るルートを作成します。自動矢印には TomTom が必要です。",
    ["Show spawn pins on map and minimap"] = "マップとミニマップに出現地点を表示",
    ["Show group labels (G1, G2...)"] = "グループ名を表示 (G1, G2...)",
    ["Refresh pins"] = "更新",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "ピンは記憶した地点を示します。G 番号はタイマー一覧と同じです。",
    ["Use TomTom integration"] = "TomTom 連携を使う",
    ["Auto-set waypoint to nearest node"] = "最寄りのノードへ自動設定",
    ["Arrow distance threshold: %s yd"] = "矢印の距離しきい値：%s yd",
    ["Waypoint to nearest"] = "最寄りへ",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "TomTom が必要です。範囲内で最も近い有効ノードを指し、ルートに従います。",
    ["Route:"] = "ルート：",
    ["No node in range."] = "範囲内にノードがありません。",
    ["TomTom waypoint set to %s (%d yd)"] = "TomTom ウェイポイントを %s に設定 (%d yd)",
    ["Map / minimap pins refreshed."] = "マップ/ミニマップのピンを更新しました。",
    ["No route planned"] = "ルート未作成",
    ["Step %d/%d, %.0f yd total"] = "%d/%d 番目、合計 %.0f yd",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "ルート最適化：ノードが最低 2 個必要です。検出数：%d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "ルート作成：%d ノード、合計距離 %.0f yd",
    ["Route step %d/%d: %s (%d yd)"] = "ルート %d/%d：%s (%d yd)",
    ["No route planned. Use Nav > Build route"] = "ルートがありません。ナビ > ルート作成 を使ってください",
    ["Route complete! Use Nav > Build route for a new route."] = "ルート完了！新しいルートは ナビ > ルート作成 で作れます。",
    ["Route cleared."] = "ルートを消去しました。",
    ["TomTom is not installed, or the TomTom option is off."] = "TomTom がないか、TomTom オプションがオフです。",
    ["unchecked"] = "未確認",

    -- ===== Timing panel =====
    ["Now"] = "現在",
    ["Learned (n)"] = "学習(n)",
    ["Taken"] = "空き",
    ["%.1f min"] = "%.1f分",
    ["One shared timer per group"] = "グループで1つのタイマー",
    ["Detect empty nodes (taken by someone)"] = "空のノードを検出 (他者が採集)",
    ["Use game messages (\"someone is using that\")"] = "ゲームのメッセージを使用 (「誰かが使用中」)",
    ["Auto-adjust learned times"] = "学習した時間を自動調整",
    ["Learned times:"] = "学習時間：",
    ["Per item"] = "品目別",
    ["Per zone"] = "ゾーン別",
    ["Apply all faster"] = "速い方を適用",
    ["%d respawn time(s) updated."] = "%d 件の再出現時間を更新しました。",
    ["Learned timing data cleared."] = "学習した時間データを消去しました。",

    -- ===== Settings panel =====
    ["General"] = "一般",
    ["Display"] = "表示",
    ["Tools"] = "ツール",
    ["Alerts"] = "通知",
    ["World map"] = "ワールドマップ",
    ["On-screen alert when ready"] = "出現時に画面で通知",
    ["Alert range: %s"] = "通知範囲：%s",
    ["any distance"] = "距離無制限",
    ["off"] = "オフ",
    ["Low health warning (Hardcore)"] = "体力低下の警告 (ハードコア)",
    ["Warn below: %s"] = "警告する体力：%s",
    ["Node offset while gathering: %s"] = "採集中のノードオフセット：%s",
    ["Ready status lasts: %s"] = "出現状態の継続時間：%s",
    ["%d sec"] = "%d 秒",
    ["%d min"] = "%d 分",
    ["%d min %d sec"] = "%d 分 %d 秒",
    ["Right-click a spot: group menu"] = "地点を右クリック：グループメニュー",
    ["Test alert"] = "通知テスト",
    ["Reset timers"] = "タイマーリセット",
    ["Timer data wiped (your settings are kept)."] = "タイマーデータを消去しました (設定は保持されます)。",
    ["Map text size (all nodes, minimap + world map): %s"] = "マップの文字サイズ (全ノード)：%s",
    ["Window size: %s"] = "ウィンドウサイズ：%s",
    ["See-through while moving"] = "移動中は半透明",
    ["Window visibility while moving: %s"] = "移動中のウィンドウ濃度：%s",
    ["Keep windows visible"] = "ウィンドウを常に表示",
    ["Alert when chat announces maintenance"] = "メンテナンス告知で通知",
    ["Maintenance flash colour: %s"] = "メンテナンス点滅の色：%s",
    ["Alert time: %s"] = "通知時間：%s",
    ["Red"] = "赤",
    ["Blue"] = "青",
    ["Green"] = "緑",
    ["Yellow"] = "黄",
    ["Magenta"] = "マゼンタ",
    ["Cyan"] = "シアン",
    ["Orange"] = "橙",
    ["Language:"] = "言語：",
    ["Import is already running."] = "インポートはすでに実行中です。",
    ["Import started... (this runs in the background, the game stays usable)"] = "インポートを開始しました...（バックグラウンドで実行され、ゲームは通常どおり使えます）",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "ライブラリ %s が GatherTimes より後に読み込まれました。距離とマップピンを有効にするには /reload と入力してください。",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "ライブラリがありません：%s。これがないと、距離、ルート提案、「今すぐ出発」アラート、マップピンが動作しません。HereBeDragons アドオン（またはそれを含むアドオン）をインストールして /reload してください。",
    ["ERROR in %s (details: Settings > Tools)"] = "%s でエラー（詳細：設定 > ツール）",
    ["HUD module not loaded"] = "HUD モジュールが読み込まれていません",
    ["Loot debug ON"] = "戦利品デバッグ オン",
    ["Loot debug OFF"] = "戦利品デバッグ オフ",
    ["Left-click"] = "左クリック",
    ["Right-click"] = "右クリック",
    ["Toggle the HUD"] = "HUD を切り替え",
    ["HUD settings"] = "HUD 設定",
    ["HUD is on"] = "HUD はオンです",
    ["HUD is off"] = "HUD はオフです",
    ["Open / close the guide"] = "ガイドを開く / 閉じる",
    ["Import GatherMate2"] = "GatherMate2 取込",
    ["Clear learned spawns"] = "学習地点を消去",
    ["Learned spawn points cleared."] = "学習した出現地点を消去しました。",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "エラーログ (クリック後 Ctrl+A、Ctrl+C でコピー)",
    ["(no errors)"] = "(エラーなし)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (%d 回読込)",
    ["Map pins: %s   Distance lib: %s"] = "マップピン：%s   距離ライブラリ：%s",
    ["MISSING"] = "なし",
    ["found"] = "検出",
    ["not found"] = "未検出",
    ["Spawn points: %d (%d imported)"] = "出現地点：%d (取込 %d)",
    ["Timers: %d running, %d ready"] = "タイマー：動作中 %d、出現 %d",
    ["This zone:"] = "このゾーン：",
    ["unknown"] = "不明",
    ["  %s: %d spots, %d groups"] = "  %s：%d 地点、%d グループ",
    ["  ... and %d more"] = "  ... 他 %d 件",
    ["  no learned spots here yet"] = "  学習した地点はまだありません",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "今すぐ出発：%s%s が %d:%02d 後に出現",
    ["%s%s - spot nearby"] = "%s%s - 近くに地点あり",
    ["SERVER MAINTENANCE"] = "サーバーメンテナンス",

    -- ===== item tooltip =====
    ["Item ID"] = "アイテム ID",
    ["Icon ID"] = "アイコン ID",
    ["Stack size"] = "スタック数",
    ["In bags"] = "バッグ",
    ["In bank"] = "銀行",
    ["Vendor price"] = "売却価格",
    ["Auction price"] = "オークション価格",
    ["Auction"] = "オークション",
    ["Gathering"] = "採集",
    ["Skill-ups"] = "スキル上昇",
    ["Your skill"] = "現在のスキル",
    ["Respawn"] = "再出現",
    ["Spots known"] = "既知の地点",
    ["Gathered this session"] = "今回の採集数",
    ["loading..."] = "読込中...",
    ["none"] = "なし",
    ["no price addon"] = "価格アドオンなし",
    ["not learned"] = "未学習",
    ["learned"] = "学習済み",
    ["%d  (%d here, %d groups)"] = "%d  (ここ %d、%d グループ)",
    ["Alchemy"] = "錬金術",
    ["Smelts into"] = "精錬結果",
    ["  +%d more"] = "  他 %d 件",
    ["Mining"] = "採掘",
    ["Herbalism"] = "薬草採集",
    ["red"] = "赤",
    ["orange"] = "橙",
    ["yellow"] = "黄",
    ["green"] = "緑",
    ["grey"] = "灰",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "%s の再出現時間を %.1f 分に更新しました (学習)。",
    ["%s: someone else took the node here - timer started."] = "%s：ここのノードは他の人が採集しました - タイマーを開始。",
    ["%s spot looks empty - estimated timer started (~)."] = "%s の地点は空のようです - 推定タイマーを開始 (~)。",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d：%d/%d 地点を確認、ノードはまだありません。",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d：%d 個のノードが同時に出現 - このグループは %d 個のタイマーを追跡します。",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2 が読み込まれていません。先に GatherMate2 (Classic) と GatherMate2_Data をインストールして有効にしてください。",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "GatherMate2 のデータが見つかりません。GatherMate2_Data をインストールし、/gathermate を開いて Import から薬草と採掘のデータを取り込んでください。",
    ["no map here"] = "ここにはマップなし",
    ["%s: %d added, %d already known"] = "%s：%d 件追加、%d 件は既知",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "一致するノードが見つかりません。/gathermate でデータを取り込んだことを確認してください。",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "このゾーンで一致するノードが見つかりません。/gathermate でデータを取り込んだことを確認してください。",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "取込完了：新しい出現地点 %d 件、既存の地点 %d 件を正確な座標に統合しました。",
    ["This spot is empty"] = "この地点は空",
    ["Group taken by someone"] = "グループは他者が採集済み",
    ["Move this spot to group:"] = "この地点をグループへ移動：",
    ["New"] = "新規",
    ["This group already has a running timer."] = "このグループには既に動作中のタイマーがあります。",
    ["No learned spot here to edit."] = "ここには編集できる学習済みの地点がありません。",
    ["%s spot moved from G%s to G%d."] = "%s の地点を G%s から G%d へ移動しました。",
    ["no active timers"] = "動作中のタイマーなし",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "マップ",
    ["Overlay"] = "リング",
    ["Track"] = "追跡",
    ["Options"] = "オプション",
    ["Profile"] = "設定集",
    ["Minimap"] = "ミニマップ",
    ["Keybinding"] = "キー割当",
    ["Rings"] = "リング",
    ["Compass"] = "コンパス",
    ["While the HUD is on"] = "HUD オン時",
    ["While the HUD is off"] = "HUD オフ時",
    ["Behaviour"] = "動作",
    ["Minimap addons"] = "ミニマップアドオン",
    ["Diagnostics (chat output)"] = "診断 (チャット出力)",
    ["Profiles"] = "プロファイル",
    ["HUD size: %s"] = "HUD サイズ：%s",
    ["Map opacity: %s"] = "マップ不透明度：%s",
    ["Minimap zoom: %s"] = "ミニマップ拡大：%s",
    ["Offset X: %s"] = "X オフセット：%s",
    ["Offset Y: %s"] = "Y オフセット：%s",
    ["Ring radius: %s"] = "リング半径：%s",
    ["Second ring: %s"] = "2つ目のリング：%s",
    ["Ring thickness: %s"] = "リングの太さ：%s",
    ["Ring smoothness: %s"] = "リングの滑らかさ：%s",
    ["Button size: %s"] = "ボタンサイズ：%s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "プロファイルをクリックして選択するか、新しい名前を入力してください (新規プロファイルは現在の設定のコピーになります)。使用中のプロファイルと「Default」は削除できません。プロファイルは全キャラクターで共有され、キャラクターごとに使用中のものを記憶します。",
    ["Ring colour..."] = "色...",
    ["Ring colour"] = "リングの色",
    ["Ring 1"] = "リング 1",
    ["Ring 2"] = "リング 2",
    ["Clear"] = "消去",
    ["Auto"] = "自動",
    ["HUD button"] = "HUDボタン",
    ["Blizzard"] = "標準",
    ["Info"] = "情報",
    ["Frames"] = "フレーム",
    ["Switch / new"] = "切替/新規",
    ["Delete profile"] = "削除",
    ["Reset profile"] = "初期化",
    ["OK"] = "OK",
    ["Cancel"] = "取消",
    ["Red: %s"] = "赤：%s",
    ["Green: %s"] = "緑：%s",
    ["Blue: %s"] = "青：%s",
    ["Opacity: %s"] = "不透明度：%s",
    ["Compass letters (N E S W)"] = "コンパス文字 (N E S W)",
    ["Heading readout"] = "方位表示",
    ["Ready-first gathering readout"] = "採集優先表示（出現中を優先）",
    ["Show tracking button"] = "追跡ボタンを表示",
    ["Rotate map with player"] = "プレイヤーに合わせて回転",
    ["Show player arrow"] = "プレイヤー矢印を表示",
    ["Hide HUD while mounted"] = "騎乗中は HUD を隠す",
    ["Auto-enable with gathering tracking"] = "採集追跡で自動オン",
    ["Hide minimap addon skins / buttons"] = "ミニマップアドオンのスキン/ボタンを隠す",
    ["Deep scan for other minimap addons"] = "他のミニマップアドオンを詳細検索",
    ["Debug messages"] = "デバッグメッセージ",
    ["Not bound"] = "未割当",
    ["Press a key...  (Esc = cancel)"] = "キーを押してください...  (Esc = 取消)",
    ["Cannot change key bindings in combat."] = "戦闘中はキー割当を変更できません。",
    ["Key %s was bound to another action; it now toggles the HUD."] = "キー %s は別の操作に割り当てられていました。現在は HUD の切替です。",
    ["That key cannot be bound."] = "そのキーは割り当てられません。",
    ["Detected: %s"] = "検出：%s",
    ["Current profile: |cffffff00%s|r"] = "現在のプロファイル：|cffffff00%s|r",
    ["Created and switched to profile %s"] = "プロファイル %s を作成して切り替えました",
    ["Switched to profile %s"] = "プロファイル %s に切り替えました",
    ["Select the profile to delete first."] = "先に削除するプロファイルを選んでください。",
    ["Deleted profile %s"] = "プロファイル %s を削除しました",
    ["Cannot delete: %s"] = "削除できません：%s",
    ["The settings panel is unavailable (it failed to build)."] = "設定パネルを利用できません (作成に失敗しました)。",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "現在のプロファイル：|cffffff00%s|r。利用可能：%s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <名前> で切替 (新しい名前は現在のプロファイルをコピー)；/gthud profile delete <名前>",
    ["Usage: /gthud profile delete <name>"] = "使い方：/gthud profile delete <名前>",
    ["Click to choose tracking - drag to move"] = "クリック：追跡を選択 - ドラッグ：移動",
    ["Click to choose tracking"] = "クリック：追跡を選択",
    ["Random Name"] = "ランダム名",
    ["Disguise names"] = "名前を隠す",
    ["Fake player name"] = "偽のキャラクター名",
    ["Fake pet name"] = "偽のペット名",
    ["Randomize Names"] = "名前をランダムに",
    ["Apply"] = "適用",
    ["Open / close Random Name"] = "ランダム名を開く / 閉じる",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "地域別の収穫データはまだありません。先にいくつか採集してください。",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "地域別収穫：%d / %d 地域を表示（記録した採集数順）",
    ["Value: %s  (%s/hr)"] = "価値：%s  (%s/時)",
    ["%d item type(s) without a price, not in Value"] = "価格のないアイテム種類が %d 件あり、価値に含まれません",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "まだ何もカウントされていません。薬草か鉱石を拾ってから /gt debug と入力すると、アドオンが検出した内容を確認できます。",
    ["Spot note"] = "スポットメモ",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "スポット上限 (%d) に達しました：訪れたことのない古いインポート済みスポット %d 件を削除しました。",
    ["Import spots"] = "スポットを取り込み",
    ["Left-click to open or close"] = "左クリックで開閉",
    ["Configure GatherTimes"] = "GatherTimes を設定",
    ["Open / close Settings"] = "設定を開く / 閉じる",
    ["Minimize"] = "最小化",
    ["Shrink to a small info bar"] = "小さな情報バーに縮小",
    ["+%d more"] = "他 %d 件",
    ["Restore"] = "元に戻す",
    ["Minimized"] = "最小化中",
    ["Session summary"] = "セッション要約",
    ["Select all"] = "全選択",
    ["Ctrl+C copies"] = "Ctrl+C でコピー",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "分。サンプル数：橙 <5、黄 5-9、緑 10+。緑の学習時間 = より速い。",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "学習した推定時間が現在のタイマーより 5% 以上速い場合に、リソースの再出現タイマーを更新します。",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "全リソースの学習済み再出現サンプルと空ノード数を消去します。現在のタイマー設定は変わりません。",
    ["Changing the interface language reloads the UI."] = "インターフェース言語を変更すると UI が再読み込みされます。",
    ["Frame skin:"] = "枠スキン：",
    ["Font:"] = "フォント：",
    ["All enabled resources"] = "有効な全リソース",
    ["Ready alerts enabled for this resource"] = "このリソースの準備完了アラートが有効",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "有効にすると、リソース名にカーソルを合わせたときにアイテムの詳細をすべて表示します。無効にすると名前と必要な採集スキルのみ表示します。",
    ["Debug report"] = "デバッグレポート",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "テキストをクリックし、Ctrl+A、Ctrl+C を押して、バグ報告に貼り付けてください。",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (ウィンドウ)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (地域の戦利品合計)   /gt yield current  (現在の地域のみ)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (ミニマップ HUD、/gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (ウィンドウを上部バーに縮小、または元に戻す)   /gt dock  (バーがゲームのフレームを下に押す：on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (自分のスポットを友達と共有)   /gt report  (デバッグレポート)",
    ["Random colour"] = "ランダム色",
    ["Copy debug report"] = "デバッグレポートをコピー",
    ["Export my spots"] = "自分の地点をエクスポート",
    ["Other items: %d  (%d types)"] = "その他のアイテム: %d  (%d種類)",
    ["  +%d more item types"] = "  他に%d種類",
    ["Checked items listed; Value counts all loot"] = "チェック済みアイテムを表示。価値にはすべての戦利品を含む",
}

-- Translation review: texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.jaJP
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "通知時間")
    set("All default", "すべて初期値")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "すべての薬草と鉱石：必要スキル、最適なゾーン、マップ上でゾーンを開く。もう一度クリックで戻ります。")
    set("Always show", "常に表示")
    set("Applies after /reload", "/reload 後に適用")
    set("Arrow, performance, compact map and hover", "矢印、パフォーマンス、コンパクトマップとホバー")
    set("Auto-fit zoom", "自動ズーム")
    set("Auto-fit zoom to the nearest ready node", "最も近い準備完了ノードへ自動ズーム")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "Eagleマップで最も近い準備完了ノードへ自動ズーム")
    set("Bag items: this zone only", "バッグのアイテム：このゾーンのみ")
    set("Best zones (click to open the map)", "最適なゾーン（クリックでマップを開く）")
    set("Change HUD behaviour.", "HUDの動作を変更します。")
    set("Chips per line: %d", "1行あたりのチップ数：%d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "現在のゾーンで既知の場所がある資源の種類を選んでください。ゾーンを変えると一覧が更新されます。")
    set("Clear timers and alerts when I change zone", "ゾーンを変えたらタイマーと通知を消去")
    set("Click a herb or ore for its best zones.", "薬草や鉱石をクリックすると最適なゾーンを表示します。")
    set("Click again to reset", "もう一度クリックでリセット")
    set("Click: next page", "クリック：次のページ")
    set("Close the card after a click on a chip", "チップをクリックしたらカードを閉じる")
    set("Competition detector", "競合検出")
    set("Competition warning OFF", "競合警告 オフ")
    set("Competition warning ON", "競合警告 オン")
    set("Drag to move, mouse wheel to resize", "ドラッグで移動、マウスホイールでサイズ変更")
    set("Drag to move, right-click to reset", "ドラッグで移動、右クリックでリセット")
    set("Distance scale (yards) on the Eagle map", "Eagleマップの距離スケール（ヤード）")
    set("Eagle map rotates with the camera", "Eagleマップはカメラに合わせて回転")
    set("Eagle map size", "Eagleマップのサイズ")
    set("Eagle map zoom", "Eagleマップのズーム")
    set("Export and import your spots as text", "地点をテキストで書き出し・読み込み")
    set("Fade when idle", "待機時にフェード")
    set("Farm next", "次に採集")
    set("Farm this", "これを採集")
    set("Friend and guild online alerts", "フレンドとギルドのオンライン通知")
    set("Friend/Guild Notifier (Settings > Look)", "フレンド/ギルド通知（設定 > 外観）")
    set("Game default", "ゲームの既定値")
    set("Goals (on the minimized bar)", "目標（最小化バー）")
    set("Graphics quality", "グラフィック品質")
    set("Hide names on screen", "画面上の名前を隠す")
    set("Hover tooltips on the Eagle map", "Eagleマップのホバーツールチップ")
    set("Hover tooltips on the HUD map", "HUDマップのホバーツールチップ")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "バーの表示が変わらないままフェードするまでの時間。「待機時にフェード」のときだけ使われます。")
    set("Idle time: %s", "待機時間：%s")
    set("Inventory and session summary", "インベントリとセッションの概要")
    set("Item icon on chips", "チップのアイテムアイコン")
    set("Item tooltip", "アイテムのツールチップ")
    set("Items looted", "獲得したアイテム")
    set("Keep window visible", "ウィンドウを表示したままにする")
    set("Layer 1", "レイヤー1")
    set("Leave now", "今すぐ離脱")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "左クリック：次の音。右クリック：前の音。クリックごとに音を再生します。")
    set("Likely ready", "準備完了の可能性が高い")
    set("Look preset", "外観プリセット")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "同じ資源の近い地点を1つのマップピンにまとめ、グループの大きさを表示します。")
    set("Minimize settings (right-click the - button in the main window)", "最小化の設定（メインウィンドウの - ボタンを右クリック）")
    set("Mob and NPC tooltip hides after a delay", "モブとNPCのツールチップは一定時間後に消えます")
    set("Mobs killed", "倒したモブ")
    set("Move soft-target indicator", "ソフトターゲット表示を移動")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "ピン音とフレンド/ギルドの音声をミュートまたは解除")
    set("N ready", "N個準備完了")
    set("Name is online", "名前がオンライン")
    set("Nodes per group", "グループごとのノード")
    set("Nothing new or changed since the mark.", "マークしてから新しい変更はありません。")
    set("Notifications and sounds", "通知と音")
    set("Open map", "マップを開く")
    set("Open or close the friends' health window.", "フレンドの体力ウィンドウを開く、または閉じます。")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "GTMouseの設定を開く：マウスルック、感度、カーソル補助。")
    set("Page %d of %d", "%d / %d ページ")
    set("Player arrow", "プレイヤーの矢印")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "ささやきを受け取ったときに音を鳴らします。音は外観で選びます")
    set("Pop-up and sound when someone signs on or off", "誰かがログインまたはログアウトしたときにポップアップと音")
    set("Pulse ready nodes", "準備完了ノードを脈動させる")
    set("Ready nodes only", "準備完了ノードのみ")
    set("Ready-node markers", "準備完了ノードのマーカー")
    set("Repeat every", "繰り返し間隔")
    set("Reset position", "位置をリセット")
    set("Reset this tab", "このタブをリセット")
    set("Route skill-ups", "スキルアップのルート")
    set("Ring segments", "リングの区切り")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "ルート線はオフです。ナビ > ルート > マップにルートを描画をオンにしてください。")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "観測された採集が6回以上ある場所へのルートのみ。インポートされた未訪問の場所は未確認です。")
    set("Show circles for all tracked items", "追跡中のすべてのアイテムに円を表示")
    set("Show each item's icon in its map pin label.", "マップピンのラベルに各アイテムのアイコンを表示します。")
    set("Show item icons on pins", "ピンにアイテムアイコンを表示")
    set("Show my arrow on the map", "マップに自分の矢印を表示")
    set("Show or hide all ready-node circles on the HUD map.", "HUDマップの準備完了ノードの円をすべて表示または非表示にします。")
    set("Show or hide the main window", "メインウィンドウを表示または非表示")
    set("Show ready-node circles", "準備完了ノードの円を表示")
    set("Shows a map during Eagle Eye and similar spells", "Eagle Eyeなどの呪文の間にマップを表示")
    set("Size: %s", "サイズ：%s")
    set("Skill-up colours:", "スキルアップの色：")
    set("Slash commands", "スラッシュコマンド")
    set("Smart nearby clusters", "近くのスマートなクラスタ")
    set("Soft-target indicator", "ソフトターゲット表示")
    set("Sort by urgency", "緊急度で並べ替え")
    set("Summary frame opacity: %s", "概要フレームの不透明度：%s")
    set("Switch to the Groups frame", "グループフレームに切り替え")
    set("Switch to the normal bar", "通常のバーに切り替え")
    set("The main window", "メインウィンドウ")
    set("There is no loot", "戦利品はありません")
    set("There is no loot.", "戦利品はありません。")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "採掘または薬草学のスキルを追跡し、既知のゾーンを見つけ、薬草/鉱石ガイドを見ます。")
    set("Tracking button on HUD", "HUDの追跡ボタン")
    set("Tracking button size", "追跡ボタンのサイズ")
    set("Turn it on / off", "オン / オフ")
    set("Unit tooltip timer", "ユニットツールチップのタイマー")
    set("Use confirmed locations only", "確認済みの場所のみ使用")
    set("Welcome to GatherTimes", "GatherTimesへようこそ")
    set("What's new", "新着情報")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "ゾーンを変えたとき、または町・都市・宿屋に入ったときに、すべてのタイマーと保留中の準備音/通知が消去されます。学習した時間は保持されます。既定ではオフ。")
    set("Whisper sound", "ささやき音")
    set("Your arrow (body position) on the Eagle map", "Eagleマップ上のあなたの矢印（体の位置）")
    set("Zone level %d-%d", "ゾーンレベル %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "HUDマップがツールチップのためにマウスを取る条件のキー。クリックで切り替え：auto、ctrl、shift、always。")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "オン：グループカード（Gボタン）でチップを左クリックするとカードを閉じ、通常のバーを表示します。オフ：カードは開いたままです。")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "オン：下で設定した時間の間にどのグループの状態（準備完了、待機中、待機）も変わらないと、最小化バーがフェードします。バーの変化やマウスを重ねると戻ります。")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "オン：表示中のホームまたはワールドのピンが赤くなる（500ms以上）と音が鳴り、下で設定した時間ごとに繰り返します。")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "オン：複数のアイテムが表示されているとき、各チップの先頭にそのアイテムのアイコンを表示します（例：[アイコン] G1）。オフ：チップは Gx のみ表示します。")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "オン：準備完了ノードに、アイテムの色で広がりながら消える円を表示します。オフ：小さな固定の円のみ。")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "オン：メインウィンドウが選択したアイテムに絞られていても、有効なすべての薬草と鉱石の準備完了ノードの円を表示します。オフ：現在の選択に従います。")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "オン：Eagleマップの中央に矢印を固定し、鷹が偵察している間も体の位置と向きが分かるようにします。ノードと円はこの位置から測定されます。")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "XP概要フレームの背景の不透明度（XPボタンをオンにしてからGボタン）。下げると後ろのゲームが見えます。文字は常に読みやすいままです。")
    set("Reset", "リセット")
    set("Popup", "ポップアップ")
    set("Pet", "ペット")
    set("pet", "ペット")
    set("Ring 1", "リング 1")
    set("Ring 2", "リング 2")
end
