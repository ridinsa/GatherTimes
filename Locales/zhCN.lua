-- zhCN.lua : 简体中文 (Chinese, Simplified)
-- Key = the English text used in the code, value = the Chinese text.
-- Keep every %s / %d in the same ORDER as the English text. A missing key just shows the English text.
-- Texts that sit on buttons / tabs / table headers are kept SHORT on purpose (the buttons are only ~54 px wide,
-- about 4 Chinese characters); anything that is still too wide is shrunk automatically by GT.FitText (UI/Style.lua).
-- Chinese needs a CJK font on a Western client: see GT.LANG_FONTS in Locales/Locales.lua.
local _, GT = ...
GT.locales = GT.locales or {}

GT.locales.zhCN = {
    -- ===== main window / buttons =====
    ["Timers"] = "计时",
    ["Nodes"] = "节点",
    ["Nav"] = "导航",
    ["Timing"] = "时间",
    ["Settings"] = "设置",
    ["Help"] = "帮助",
    ["Minimap HUD"] = "小地图 HUD",
    ["How to use GatherTimes"] = "GatherTimes 使用说明",
    ["All checked"] = "已全选",
    ["Click again!"] = "再点一次！",

    -- ===== main table =====
    ["Group"] = "分组",
    ["Status"] = "状态",
    ["Timer"] = "计时",
    ["Idle"] = "空闲",
    ["Ready"] = "就绪",
    ["Waiting"] = "等待",
    ["up"] = "就绪",
    ["%d items, %d groups, %d spots"] = "%d 项，%d 组，%d 点位",
    ["%d groups, %d spots"] = "%d 组，%d 点位",
    ["No %s spots learned in this zone yet."] = "本区域尚未学习到%s点位。",
    ["No spots learned in this zone yet - gather something."] = "本区域尚无已学点位 - 去采集吧。",
    ["scroll for more"] = "滚动查看更多",
    ["In bags: |cffffd100%d|r"] = "背包：|cffffd100%d|r",
    ["   In bank: |cffffd100%d|r"] = "   银行：|cffffd100%d|r",

    -- ===== Timers panel =====
    ["READY"] = "就绪",
    ["%d yd"] = "%d 码",
    ["Next: nothing in range"] = "下一个：范围内无",
    ["Next: %s%s - %s - %d yd"] = "下一个：%s%s - %s - %d 码",
    ["Left-click: TomTom waypoint"] = "左键：TomTom 路点",
    ["Grp"] = "组",
    ["Node"] = "节点",
    ["Time"] = "时间",
    ["No active timers - go gather something"] = "没有进行中的计时 - 去采集吧",
    ["Clear waypoint"] = "清除路点",
    ["Reset session"] = "重置统计",
    ["Waypoint cleared."] = "路点已清除。",
    ["Session: %dh %02dm"] = "本次：%d 时 %02d 分",
    ["%s: %d  (%.0f/hr)"] = "%s：%d  (%.0f/时)",
    ["Total: %d  (%.0f/hr)"] = "合计：%d  (%.0f/时)",
    ["LOW HEALTH %d%%"] = "生命过低 %d%%",

    -- ===== Nodes panel =====
    ["Default"] = "默认",
    ["Raid Warning"] = "团队警报",
    ["Raid W"] = "警报",
    ["Ready Check"] = "就位确认",
    ["Ready C"] = "确认",
    ["Alarm"] = "闹钟",
    ["Level Up"] = "升级",
    ["Map Ping"] = "信号",
    ["None"] = "无",
    ["Left / right click to change colour"] = "左/右键：更换颜色",
    ["All"] = "全部",
    ["Herbs"] = "草药",
    ["Ore"] = "矿石",
    ["Ores"] = "矿石",
    ["All nodes"] = "全部",
    ["Choose Herbs or Ore in the dropdown above to edit the group settings."] = "请在上方下拉框选择草药或矿石，以编辑分组设置。",
    ["On"] = "启用",
    ["Min"] = "分钟",
    ["Col"] = "颜色",
    ["Sound"] = "声音",
    ["all zones"] = "所有区域",
    ["all zones (no data here yet)"] = "所有区域 (暂无数据)",
    ["this zone"] = "本区域",
    ["This zone only"] = "仅本区域",
    ["List all"] = "显示全部",
    ["Nodes per group: %s"] = "每组节点：%s",
    ["Nodes up per group (at least): %s"] = "每组就绪节点 (至少)：%s",
    ["Item tooltip on hover"] = "悬停显示物品提示",
    ["Select All"] = "全选",
    ["Select None"] = "全不选",
    ["Reset"] = "重置",
    ["%d node(s) reset: time, colour and sound back to default (sound = None)."] = "已重置 %d 个节点：时间、颜色和声音恢复默认 (声音 = 无)。",

    -- ===== Nav panel =====
    ["Route"] = "路线",
    ["Markers"] = "标记",
    ["Arrow"] = "箭头",
    ["Only include ready nodes"] = "仅包含就绪节点",
    ["Draw route on map"] = "在地图上绘制路线",
    ["Max route nodes: %s"] = "路线最大节点数：%s",
    ["Time window: %s sec"] = "时间范围：%s 秒",
    ["Build route"] = "生成路线",
    ["Next step"] = "下一步",
    ["Clear route"] = "清除",
    ["Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom."] = "选择一种资源或所有已启用资源。会经过活动计时器生成路线。自动箭头需要 TomTom。",
    ["Show spawn pins on map and minimap"] = "在地图和小地图显示刷新点",
    ["Show group labels (G1, G2...)"] = "显示分组标签 (G1, G2...)",
    ["Refresh pins"] = "刷新",
    ["Pins mark remembered spots. The G number matches the Timers list."] = "标记显示已记录的点位。G 编号与计时列表相同。",
    ["Use TomTom integration"] = "启用 TomTom 联动",
    ["Auto-set waypoint to nearest node"] = "自动设置最近节点路点",
    ["Arrow distance threshold: %s yd"] = "箭头距离阈值：%s 码",
    ["Waypoint to nearest"] = "指向最近",
    ["Needs TomTom. Points to the nearest enabled node in range and follows the active route."] = "需要 TomTom。指向范围内最近的已启用节点，并沿路线前进。",
    ["Route:"] = "路线：",
    ["No node in range."] = "范围内没有节点。",
    ["TomTom waypoint set to %s (%d yd)"] = "TomTom 路点已设为 %s (%d 码)",
    ["Map / minimap pins refreshed."] = "地图/小地图标记已刷新。",
    ["No route planned"] = "未规划路线",
    ["Step %d/%d, %.0f yd total"] = "第 %d/%d 步，共 %.0f 码",
    ["Route Optimizer: need at least 2 nodes. Found: %d"] = "路线优化：至少需要 2 个节点。当前：%d",
    ["Route planned: %d nodes, %.0f yd total distance"] = "路线已规划：%d 个节点，总距离 %.0f 码",
    ["Route step %d/%d: %s (%d yd)"] = "路线第 %d/%d 步：%s (%d 码)",
    ["No route planned. Use Nav > Build route"] = "尚未规划路线。请使用 导航 > 生成路线",
    ["Route complete! Use Nav > Build route for a new route."] = "路线完成！新路线请使用 导航 > 生成路线。",
    ["Route cleared."] = "路线已清除。",
    ["TomTom is not installed, or the TomTom option is off."] = "未安装 TomTom，或 TomTom 选项已关闭。",
    ["unchecked"] = "未检查",

    -- ===== Timing panel =====
    ["Now"] = "当前",
    ["Learned (n)"] = "学习(n)",
    ["Taken"] = "已空",
    ["%.1f min"] = "%.1f分",
    ["One shared timer per group"] = "每组共用一个计时",
    ["Detect empty nodes (taken by someone)"] = "检测空节点 (被他人采走)",
    ["Use game messages (\"someone is using that\")"] = "使用游戏提示 (“有人正在使用”)",
    ["Auto-adjust learned times"] = "自动调整学习到的时间",
    ["Learned times:"] = "学习时间：",
    ["Per item"] = "按物品",
    ["Per zone"] = "按区域",
    ["Apply all faster"] = "应用较快",
    ["%d respawn time(s) updated."] = "已更新 %d 个刷新时间。",
    ["Learned timing data cleared."] = "学习的计时数据已清除。",

    -- ===== Settings panel =====
    ["General"] = "常规",
    ["Display"] = "显示",
    ["Tools"] = "工具",
    ["Alerts"] = "提醒",
    ["World map"] = "世界地图",
    ["On-screen alert when ready"] = "就绪时屏幕提醒",
    ["Alert range: %s"] = "提醒范围：%s",
    ["any distance"] = "任意距离",
    ["off"] = "关",
    ["Low health warning (Hardcore)"] = "低血量警告 (硬核)",
    ["Warn below: %s"] = "低于此值警告：%s",
    ["Node offset while gathering: %s"] = "采集时节点偏移：%s",
    ["Ready status lasts: %s"] = "就绪状态持续：%s",
    ["%d sec"] = "%d 秒",
    ["%d min"] = "%d 分钟",
    ["%d min %d sec"] = "%d 分 %d 秒",
    ["Right-click a spot: group menu"] = "右键点位：分组菜单",
    ["Test alert"] = "测试提醒",
    ["Reset timers"] = "重置计时",
    ["Timer data wiped (your settings are kept)."] = "计时数据已清除 (设置保留)。",
    ["Map text size (all nodes, minimap + world map): %s"] = "地图文字大小 (全部)：%s",
    ["Window size: %s"] = "窗口大小：%s",
    ["See-through while moving"] = "移动时半透明",
    ["Window visibility while moving: %s"] = "移动时窗口可见度：%s",
    ["Keep windows visible"] = "保持窗口可见",
    ["Alert when chat announces maintenance"] = "聊天公告维护时提醒",
    ["Maintenance flash colour: %s"] = "维护闪屏颜色：%s",
    ["Alert time: %s"] = "提醒时长：%s",
    ["Red"] = "红色",
    ["Blue"] = "蓝色",
    ["Green"] = "绿色",
    ["Yellow"] = "黄色",
    ["Magenta"] = "品红",
    ["Cyan"] = "青色",
    ["Orange"] = "橙色",
    ["Language:"] = "语言：",
    ["Import is already running."] = "导入已在进行中。",
    ["Import started... (this runs in the background, the game stays usable)"] = "导入已开始...（在后台运行，游戏仍可正常使用）",
    ["Library %s loaded after GatherTimes. Type /reload so distances and map pins work."] = "库 %s 在 GatherTimes 之后加载。请输入 /reload，以使距离和地图标记正常工作。",
    ["Missing library: %s. Without it distances, route suggestions, \"leave now\" alerts and map pins do not work. Install the HereBeDragons addon (or any addon that bundles it) and /reload."] = "缺少库：%s。没有它，距离、路线建议、“立即出发”提醒和地图标记都无法工作。请安装 HereBeDragons 插件（或包含它的插件）并 /reload。",
    ["ERROR in %s (details: Settings > Tools)"] = "%s 出错（详情：设置 > 工具）",
    ["HUD module not loaded"] = "HUD 模块未加载",
    ["Loot debug ON"] = "拾取调试 开",
    ["Loot debug OFF"] = "拾取调试 关",
    ["Left-click"] = "左键",
    ["Right-click"] = "右键",
    ["Toggle the HUD"] = "开关 HUD",
    ["HUD settings"] = "HUD 设置",
    ["HUD is on"] = "HUD 已开启",
    ["HUD is off"] = "HUD 已关闭",
    ["Open / close the guide"] = "打开 / 关闭指南",
    ["Import GatherMate2"] = "导入 GatherMate2",
    ["Clear learned spawns"] = "清除已学点位",
    ["Copy debug report"] = "复制调试报告",
    ["Export my spots"] = "导出我的点位",
    ["Import spots"] = "导入点位",
    ["Learned spawn points cleared."] = "已学习的刷新点已清除。",
    ["Error log (click, Ctrl+A, Ctrl+C to copy)"] = "错误日志 (点击后按 Ctrl+A、Ctrl+C 复制)",
    ["(no errors)"] = "(无错误)",
    ["GatherTimes v%s   (loaded %d times)"] = "GatherTimes v%s   (已加载 %d 次)",
    ["Map pins: %s   Distance lib: %s"] = "地图标记：%s   距离库：%s",
    ["MISSING"] = "缺失",
    ["found"] = "已找到",
    ["not found"] = "未找到",
    ["Spawn points: %d (%d imported)"] = "刷新点：%d (导入 %d)",
    ["Timers: %d running, %d ready"] = "计时：%d 进行中，%d 就绪",
    ["This zone:"] = "本区域：",
    ["unknown"] = "未知",
    ["  %s: %d spots, %d groups"] = "  %s：%d 点位，%d 组",
    ["  ... and %d more"] = "  ... 另有 %d 个",
    ["  no learned spots here yet"] = "  此处尚无已学点位",

    -- ===== alerts =====
    ["Leave now: %s%s ready in %d:%02d"] = "现在出发：%s%s 将在 %d:%02d 后就绪",
    ["%s%s - spot nearby"] = "%s%s - 附近有点位",
    ["SERVER MAINTENANCE"] = "服务器维护",

    -- ===== item tooltip =====
    ["Item ID"] = "物品 ID",
    ["Icon ID"] = "图标 ID",
    ["Stack size"] = "堆叠上限",
    ["In bags"] = "背包",
    ["In bank"] = "银行",
    ["Vendor price"] = "商店售价",
    ["Auction price"] = "拍卖价",
    ["Auction"] = "拍卖",
    ["Gathering"] = "采集",
    ["Skill-ups"] = "技能提升",
    ["Your skill"] = "你的技能",
    ["Respawn"] = "刷新",
    ["Spots known"] = "已知点位",
    ["Gathered this session"] = "本次采集",
    ["loading..."] = "加载中...",
    ["none"] = "无",
    ["no price addon"] = "无价格插件",
    ["not learned"] = "未学习",
    ["learned"] = "已学习",
    ["%d  (%d here, %d groups)"] = "%d  (此处 %d，%d 组)",
    ["Alchemy"] = "炼金术",
    ["Smelts into"] = "熔炼为",
    ["  +%d more"] = "  另有 %d 个",
    ["Mining"] = "采矿",
    ["Herbalism"] = "草药学",
    ["red"] = "红色",
    ["orange"] = "橙色",
    ["yellow"] = "黄色",
    ["green"] = "绿色",
    ["grey"] = "灰色",

    -- ===== chat messages =====
    ["%s respawn time updated to %.1f min (learned)."] = "%s 刷新时间已更新为 %.1f 分钟 (学习所得)。",
    ["%s: someone else took the node here - timer started."] = "%s：此处节点已被他人采走 - 计时已开始。",
    ["%s spot looks empty - estimated timer started (~)."] = "%s 点位似乎为空 - 已开始估算计时 (~)。",
    ["%s G%d: checked %d/%d spots, no node yet."] = "%s G%d：已检查 %d/%d 个点位，暂无节点。",
    ["%s G%d: %d nodes were up at once - this group now tracks %d timers."] = "%s G%d：%d 个节点同时就绪 - 此组现在追踪 %d 个计时。",
    ["GatherMate2 is not loaded. Install and enable GatherMate2 (Classic) and GatherMate2_Data first."] = "GatherMate2 未加载。请先安装并启用 GatherMate2 (Classic) 和 GatherMate2_Data。",
    ["No GatherMate2 data found. Install GatherMate2_Data, then open /gathermate, go to Import and import the herb and mining data."] = "未找到 GatherMate2 数据。请安装 GatherMate2_Data，然后打开 /gathermate，进入 Import 并导入草药和采矿数据。",
    ["no map here"] = "此处无地图",
    ["%s: %d added, %d already known"] = "%s：新增 %d 个，已有 %d 个",
    ["No matching nodes found. Make sure the data is imported in /gathermate."] = "未找到匹配的节点。请确认已在 /gathermate 中导入数据。",
    ["No matching nodes found for this zone. Make sure the data is imported in /gathermate."] = "本区域未找到匹配的节点。请确认已在 /gathermate 中导入数据。",
    ["Import done: %d new spawn points, %d of your old spots merged into exact positions."] = "导入完成：新增 %d 个刷新点，%d 个旧点位已合并为精确坐标。",
    ["This spot is empty"] = "此点位为空",
    ["Group taken by someone"] = "此组已被他人采走",
    ["Move this spot to group:"] = "将此点位移到分组：",
    ["New"] = "新建",
    ["This group already has a running timer."] = "此组已有进行中的计时。",
    ["No learned spot here to edit."] = "此处没有可编辑的已学点位。",
    ["%s spot moved from G%s to G%d."] = "%s 点位已从 G%s 移到 G%d。",
    ["no active timers"] = "没有进行中的计时",

    -- ===== Minimap HUD settings window =====
    ["Map"] = "地图",
    ["Overlay"] = "圆环",
    ["Track"] = "追踪",
    ["Options"] = "选项",
    ["Profile"] = "配置",
    ["Minimap"] = "小地图",
    ["Keybinding"] = "快捷键",
    ["Rings"] = "圆环",
    ["Compass"] = "罗盘",
    ["While the HUD is on"] = "HUD 开启时",
    ["While the HUD is off"] = "HUD 关闭时",
    ["Behaviour"] = "行为",
    ["Minimap addons"] = "小地图插件",
    ["Diagnostics (chat output)"] = "诊断 (聊天输出)",
    ["Profiles"] = "配置文件",
    ["HUD size: %s"] = "HUD 大小：%s",
    ["Map opacity: %s"] = "地图不透明度：%s",
    ["Minimap zoom: %s"] = "小地图缩放：%s",
    ["Offset X: %s"] = "X 偏移：%s",
    ["Offset Y: %s"] = "Y 偏移：%s",
    ["Ring radius: %s"] = "圆环半径：%s",
    ["Second ring: %s"] = "第二圆环：%s",
    ["Ring thickness: %s"] = "圆环粗细：%s",
    ["Ring smoothness: %s"] = "圆环平滑度：%s",
    ["Button size: %s"] = "按钮大小：%s",
    ["Click a profile to select it, or type a new name (a new profile starts as a copy of the current one). The profile in use and \"Default\" cannot be deleted. Profiles are shared by all characters; each character remembers its own."] = "点击配置文件进行选择，或输入新名称 (新配置会复制当前配置)。使用中的配置和“Default”不能删除。配置文件由所有角色共享，每个角色各自记住所用的配置。",
    ["Ring colour..."] = "颜色...",
    ["Ring colour"] = "圆环颜色",
    ["Ring 1"] = "圆环 1",
    ["Ring 2"] = "圆环 2",
    ["Clear"] = "清除",
    ["Auto"] = "自动",
    ["HUD button"] = "HUD 按钮",
    ["Blizzard"] = "暴雪",
    ["Info"] = "信息",
    ["Frames"] = "框体",
    ["Switch / new"] = "切换/新建",
    ["Delete profile"] = "删除配置",
    ["Reset profile"] = "重置配置",
    ["OK"] = "确定",
    ["Cancel"] = "取消",
    ["Red: %s"] = "红：%s",
    ["Green: %s"] = "绿：%s",
    ["Blue: %s"] = "蓝：%s",
    ["Opacity: %s"] = "不透明度：%s",
    ["Compass letters (N E S W)"] = "罗盘字母 (N E S W)",
    ["Heading readout"] = "朝向读数",
    ["Ready-first gathering readout"] = "采集优先提示（优先显示已就绪）",
    ["Show tracking button"] = "显示追踪按钮",
    ["Rotate map with player"] = "地图随玩家旋转",
    ["Show player arrow"] = "显示玩家箭头",
    ["Hide HUD while mounted"] = "骑乘时隐藏 HUD",
    ["Auto-enable with gathering tracking"] = "采集追踪时自动开启",
    ["Hide minimap addon skins / buttons"] = "隐藏小地图插件皮肤/按钮",
    ["Deep scan for other minimap addons"] = "深度扫描其他小地图插件",
    ["Debug messages"] = "调试信息",
    ["Not bound"] = "未绑定",
    ["Press a key...  (Esc = cancel)"] = "请按键...  (Esc = 取消)",
    ["Cannot change key bindings in combat."] = "战斗中无法更改按键绑定。",
    ["Key %s was bound to another action; it now toggles the HUD."] = "按键 %s 原绑定其他功能，现已改为切换 HUD。",
    ["That key cannot be bound."] = "该按键无法绑定。",
    ["Detected: %s"] = "检测到：%s",
    ["Current profile: |cffffff00%s|r"] = "当前配置：|cffffff00%s|r",
    ["Created and switched to profile %s"] = "已创建并切换到配置 %s",
    ["Switched to profile %s"] = "已切换到配置 %s",
    ["Select the profile to delete first."] = "请先选择要删除的配置。",
    ["Deleted profile %s"] = "已删除配置 %s",
    ["Cannot delete: %s"] = "无法删除：%s",
    ["The settings panel is unavailable (it failed to build)."] = "设置面板不可用 (创建失败)。",
    ["Current profile: |cffffff00%s|r. Available: %s"] = "当前配置：|cffffff00%s|r。可用：%s",
    ["/gthud profile <name> switches (a new name copies the current profile); /gthud profile delete <name>"] = "/gthud profile <名称> 切换 (新名称会复制当前配置)；/gthud profile delete <名称>",
    ["Usage: /gthud profile delete <name>"] = "用法：/gthud profile delete <名称>",
    ["Click to choose tracking - drag to move"] = "点击选择追踪 - 拖动移动",
    ["Click to choose tracking"] = "点击选择追踪",
    ["Random Name"] = "随机名称",
    ["Disguise names"] = "隐藏名称",
    ["Fake player name"] = "伪装角色名",
    ["Fake pet name"] = "伪装宠物名",
    ["Randomize Names"] = "随机生成名称",
    ["Apply"] = "应用",
    ["Open / close Random Name"] = "打开 / 关闭随机名称",

    -- ===== added: Session summary, minimized bar, spot sharing, debug report, yields, tooltips, slash help =====
    ["No zone yield data yet. Gather some nodes first."] = "暂无区域产出数据。请先采集一些资源点。",
    ["Zone yields: showing %d of %d zones (ranked by recorded gathers)"] = "区域产出：显示 %d / %d 个区域（按已记录采集次数排序）",
    ["Value: %s  (%s/hr)"] = "价值：%s  (%s/小时)",
    ["%d item type(s) without a price, not in Value"] = "%d 种物品没有价格，未计入价值",
    ["Nothing counted yet. Loot a herb or ore, then type /gt debug to see what the addon detects."] = "尚未统计到任何内容。拾取一株草药或一块矿石后，输入 /gt debug 查看插件检测到的内容。",
    ["Spot note"] = "点位备注",
    ["The spot limit (%d) was reached: %d older imported spots you never visited were dropped."] = "已达到点位上限 (%d)：%d 个从未到访的旧导入点位已被删除。",
    ["Left-click to open or close"] = "左键点击打开或关闭",
    ["Configure GatherTimes"] = "配置 GatherTimes",
    ["Open / close Settings"] = "打开 / 关闭设置",
    ["Minimize"] = "最小化",
    ["Shrink to a small info bar"] = "缩小为小信息栏",
    ["+%d more"] = "还有 %d 个",
    ["Restore"] = "还原",
    ["Minimized"] = "已最小化",
    ["Session summary"] = "本次统计",
    ["Select all"] = "全选",
    ["Ctrl+C copies"] = "Ctrl+C 复制",
    ["Minutes. Sample count: orange <5, yellow 5-9, green 10+. Green learned time = faster."] = "分钟。样本数：橙色 <5，黄色 5-9，绿色 10+。绿色的学习时间 = 更快。",
    ["Update resource respawn timers when their learned estimate is at least 5% faster than the current timer."] = "当学习到的估计时间比当前计时器快至少 5% 时，更新资源刷新计时器。",
    ["Erase learned respawn samples and empty-node counts for all resources. This does not change your current timer settings."] = "清除所有资源的学习刷新样本和空点计数。不会改变你当前的计时器设置。",
    ["Changing the interface language reloads the UI."] = "更改界面语言会重新加载界面。",
    ["Frame skin:"] = "窗口皮肤：",
    ["Font:"] = "字体：",
    ["All enabled resources"] = "所有已启用的资源",
    ["Ready alerts enabled for this resource"] = "已为此资源启用就绪提醒",
    ["When enabled, hovering a resource name shows its full item details. Turn it off to show only the name and required gathering skill."] = "启用后，鼠标悬停在资源名称上会显示完整的物品详情。关闭后只显示名称和所需采集技能。",
    ["Debug report"] = "调试报告",
    ["Click in the text, press Ctrl+A, then Ctrl+C, and paste it into your bug report."] = "点击文本，按 Ctrl+A，再按 Ctrl+C，然后粘贴到你的错误报告中。",
    ["/gt  (window)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop"] = "/gt  (窗口)   /gt list   /gt stats   /gt debug   /gt profile start|report|stop",
    ["/gt yield  (zone loot totals)   /gt yield current  (current zone only)"] = "/gt yield  (区域掉落总计)   /gt yield current  (仅当前区域)",
    ["/gt hud  (minimap HUD, /gt hud help)"] = "/gt hud  (小地图 HUD，/gt hud help)",
    ["/gt min  (shrink the window to a top bar, or bring it back)   /gt dock  (bar pushes the game frames down: on / off)"] = "/gt min  (将窗口缩成顶部栏，或还原)   /gt dock  (顶部栏将游戏界面下推：on / off)",
    ["/gt export   /gt import  (share your own spots with a friend)   /gt report  (debug report)"] = "/gt export   /gt import  (与朋友分享你自己的点位)   /gt report  (调试报告)",
    ["Random colour"] = "随机颜色",
    ["Other items: %d  (%d types)"] = "其他物品：%d  (%d 种)",
    ["  +%d more item types"] = "  另有 %d 种物品",
    ["Checked items listed; Value counts all loot"] = "仅列出已勾选的物品；价值统计全部战利品",
}

-- Translation review: texts with no translation, and English leftovers, filled in here.
-- A string is set only where the language has no translation yet (or still shows the English text).
do
    local T = GT.locales.zhCN
    local function set(k, v) if T[k] == nil or T[k] == k then T[k] = v end end
    set("Alert time", "通知时间")
    set("All default", "全部恢复默认")
    set("All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.", "所有草药和矿石：所需技能、最佳区域，并在地图上打开区域。再次点击可返回。")
    set("Always show", "始终显示")
    set("Applies after /reload", "/reload 后生效")
    set("Arrow, performance, compact map and hover", "箭头、性能、紧凑地图和悬停")
    set("Auto-fit zoom", "自动缩放")
    set("Auto-fit zoom to the nearest ready node", "自动缩放到最近的就绪节点")
    set("Auto-fit zoom to the nearest ready node on the Eagle map", "在 Eagle 地图上自动缩放到最近的就绪节点")
    set("Bag items: this zone only", "背包物品：仅此区域")
    set("Best zones (click to open the map)", "最佳区域（点击打开地图）")
    set("Change HUD behaviour.", "更改 HUD 行为。")
    set("Chips per line: %d", "每行芯片数：%d")
    set("Choose resource types with known spots in the current zone. The list updates when you change zones.", "选择当前区域中已知位置的资源类型。切换区域时列表会更新。")
    set("Clear timers and alerts when I change zone", "切换区域时清除计时器和提醒")
    set("Click a herb or ore for its best zones.", "点击草药或矿石查看其最佳区域。")
    set("Click again to reset", "再次点击以重置")
    set("Click: next page", "点击：下一页")
    set("Close the card after a click on a chip", "点击芯片后关闭卡片")
    set("Competition detector", "竞争检测")
    set("Competition warning OFF", "竞争提醒 关闭")
    set("Competition warning ON", "竞争提醒 开启")
    set("Drag to move, mouse wheel to resize", "拖动可移动，滚轮可调整大小")
    set("Drag to move, right-click to reset", "拖动可移动，右键可重置")
    set("Distance scale (yards) on the Eagle map", "Eagle 地图上的距离刻度（码）")
    set("Eagle map rotates with the camera", "Eagle 地图随镜头旋转")
    set("Eagle map size", "Eagle 地图大小")
    set("Eagle map zoom", "Eagle 地图缩放")
    set("Export and import your spots as text", "将您的采集点导出和导入为文本")
    set("Fade when idle", "空闲时淡出")
    set("Farm next", "接下来采集")
    set("Farm this", "采集此项")
    set("Friend and guild online alerts", "好友和公会上线提醒")
    set("Friend/Guild Notifier (Settings > Look)", "好友/公会通知（设置 > 外观）")
    set("Game default", "游戏默认")
    set("Goals (on the minimized bar)", "目标（最小化条上）")
    set("Graphics quality", "图形质量")
    set("Hide names on screen", "在屏幕上隐藏名字")
    set("Hover tooltips on the Eagle map", "Eagle 地图上的悬停提示")
    set("Hover tooltips on the HUD map", "HUD 地图上的悬停提示")
    set("How long nothing changes on the bar before it fades. Only used with Fade when idle.", "状态条上没有变化多久后淡出。仅与“空闲时淡出”一起使用。")
    set("Idle time: %s", "空闲时间：%s")
    set("Inventory and session summary", "背包和会话摘要")
    set("Item icon on chips", "芯片上的物品图标")
    set("Item tooltip", "物品提示")
    set("Items looted", "拾取的物品")
    set("Keep window visible", "保持窗口可见")
    set("Layer 1", "图层 1")
    set("Leave now", "立即离开")
    set("Left-click: next sound. Right-click: previous sound. Each click plays the sound.", "左键：下一个声音。右键：上一个声音。每次点击都会播放声音。")
    set("Likely ready", "可能已就绪")
    set("Look preset", "外观预设")
    set("Merge nearby spots of the same resource into one map pin and show the cluster size.", "将同一资源附近的采集点合并为一个地图标记，并显示数量。")
    set("Minimize settings (right-click the - button in the main window)", "最小化设置（在主窗口的 - 按钮上右键）")
    set("Mob and NPC tooltip hides after a delay", "怪物和 NPC 提示会在延迟后隐藏")
    set("Mobs killed", "击杀的怪物")
    set("Move soft-target indicator", "移动软目标指示器")
    set("Mute or unmute the ping sound and the Friend / Guild voice", "静音或取消静音 Ping 声音和好友/公会语音")
    set("N ready", "N 个就绪")
    set("Name is online", "名字在线")
    set("Nodes per group", "每组节点数")
    set("Nothing new or changed since the mark.", "自标记以来没有新的或变化的内容。")
    set("Notifications and sounds", "通知和声音")
    set("Open map", "打开地图")
    set("Open or close the friends' health window.", "打开或关闭好友的生命值窗口。")
    set("Open the GTMouse settings: mouse-look, sensitivity and cursor aids.", "打开 GTMouse 设置：鼠标视角、灵敏度和光标辅助。")
    set("Page %d of %d", "第 %d 页，共 %d 页")
    set("Player arrow", "玩家箭头")
    set("Plays a sound when you get a whisper. Sound is chosen in Look", "收到悄悄话时播放声音。声音在“外观”中选择")
    set("Pop-up and sound when someone signs on or off", "有人上线或下线时弹出窗口并播放声音")
    set("Pulse ready nodes", "让就绪节点脉动")
    set("Ready nodes only", "仅就绪节点")
    set("Ready-node markers", "就绪节点标记")
    set("Repeat every", "重复间隔")
    set("Reset position", "重置位置")
    set("Reset this tab", "重置此标签页")
    set("Route skill-ups", "技能提升路线")
    set("Ring segments", "圆环分段")
    set("Route line is off. Turn on Nav > Route > Draw route on map.", "路线线已关闭。请开启 导航 > 路线 > 在地图上绘制路线。")
    set("Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.", "仅前往有至少六次观察到采集的地点。导入的未访问地点未经验证。")
    set("Show circles for all tracked items", "为所有追踪的物品显示圆圈")
    set("Show each item's icon in its map pin label.", "在地图标记标签中显示每个物品的图标。")
    set("Show item icons on pins", "在标记上显示物品图标")
    set("Show my arrow on the map", "在地图上显示我的箭头")
    set("Show or hide all ready-node circles on the HUD map.", "显示或隐藏 HUD 地图上所有就绪节点的圆圈。")
    set("Show or hide the main window", "显示或隐藏主窗口")
    set("Show ready-node circles", "显示就绪节点圆圈")
    set("Shows a map during Eagle Eye and similar spells", "在鹰眼等类似法术期间显示地图")
    set("Size: %s", "大小：%s")
    set("Skill-up colours:", "技能提升颜色：")
    set("Slash commands", "斜杠命令")
    set("Smart nearby clusters", "智能附近分组")
    set("Soft-target indicator", "软目标指示器")
    set("Sort by urgency", "按紧急程度排序")
    set("Summary frame opacity: %s", "摘要框不透明度：%s")
    set("Switch to the Groups frame", "切换到分组框")
    set("Switch to the normal bar", "切换到普通条")
    set("The main window", "主窗口")
    set("There is no loot", "没有战利品")
    set("There is no loot.", "没有战利品。")
    set("Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.", "追踪采矿或草药学技能，查找已知区域，并浏览草药/矿石指南。")
    set("Tracking button on HUD", "HUD 上的追踪按钮")
    set("Tracking button size", "追踪按钮大小")
    set("Turn it on / off", "开 / 关")
    set("Unit tooltip timer", "单位提示计时器")
    set("Use confirmed locations only", "仅使用已确认的位置")
    set("Welcome to GatherTimes", "欢迎使用 GatherTimes")
    set("What's new", "新内容")
    set("When you change zone, or enter a town, city or inn, every timer and pending ready sound / alert is cleared. Learned times are kept. Off by default.", "切换区域，或进入城镇、城市或旅店时，所有计时器和待定的就绪声音/提醒都会被清除。已学习的时间会保留。默认关闭。")
    set("Whisper sound", "悄悄话声音")
    set("Your arrow (body position) on the Eagle map", "Eagle 地图上您的箭头（身体位置）")
    set("Zone level %d-%d", "区域等级 %d-%d")
    set("Which key makes the HUD map take the mouse for tooltips. Click to cycle: auto, ctrl, shift, always.", "决定 HUD 地图何时接管鼠标以显示提示。点击切换：auto、ctrl、shift、always。")
    set("On: in the Groups card (the G button), a left-click on a chip closes the card and shows the normal bar. Off: the card stays open.", "开启：在分组卡片（G 按钮）中，左键点击芯片会关闭卡片并显示普通条。关闭：卡片保持打开。")
    set("On: the minimized bar fades when no group changes status (ready, waiting, idle) for the time below. A change on the bar or the mouse over it brings it back.", "开启：如果在下方设定的时间内没有任何分组状态（就绪、等待、空闲）变化，最小化条会淡出。条上的变化或鼠标悬停会使其恢复。")
    set("On: a sound plays when a shown home or world ping turns red (500 ms or more), then repeats after the time set below.", "开启：当显示的家或世界 Ping 变为红色（500 毫秒或以上）时播放声音，并在下方设定的时间后重复。")
    set("On: when several items are shown, each chip starts with that item's icon, e.g. [icon] G1. Off: chips show only Gx.", "开启：显示多个物品时，每个芯片以该物品的图标开头，例如 [图标] G1。关闭：芯片只显示 Gx。")
    set("On: ready nodes get a growing, fading ring in that item's colour. Off: keep a small static circle.", "开启：就绪节点会出现随物品颜色扩大并淡出的圆环。关闭：保留一个小的静态圆圈。")
    set("On: show ready-node circles for every enabled herb and ore, even when the main window is filtered to selected items. Off: follow the current selection.", "开启：即使主窗口已筛选为所选物品，也为每种启用的草药和矿石显示就绪节点圆圈。关闭：跟随当前选择。")
    set("On: your arrow stays at the centre of the Eagle map, so you can see where your body is and which way it faces while the eagle scouts. The nodes and rings are measured from this spot.", "开启：您的箭头保持在 Eagle 地图中央，这样在鹰侦察时，您可以看到身体的位置和朝向。节点和圆环从此点测量。")
    set("How solid the background of the XP summary frame is (XP button on, then the G button). Lower it to see the game through it. The text stays fully readable.", "XP 摘要框背景的不透明度（先开启 XP 按钮，再点 G 按钮）。调低后可透过它看到游戏画面。文字始终清晰可读。")
    set("Reset", "重置")
    set("Popup", "弹窗")
    set("Pet", "宠物")
    set("pet", "宠物")
    set("Ring 1", "圆环 1")
    set("Ring 2", "圆环 2")
end
