-- RocketRadar | Locales/zhCN.lua
-- (04/11/2026) The player's language when the game runs in zhCN. A key absent here falls to the key itself, the English
-- text. Translated without a native speaker's review yet: the game's own terms come from its tables for this language
-- (GlobalStrings.zhCN).
local ADDON, ns = ...

if GetLocale() ~= "zhCN" then return end

local L = ns.L

L["Play as"] = "职责"
L["Automatic"] = "自动"
L["Damage or healer"] = "伤害输出或治疗者"
L["Tank"] = "坦克"
L["Automatic follows your specialization: a tank spec uses the tank markers."] = "自动会跟随你的专精：坦克专精使用坦克标记。"

L["On every cast that can be interrupted. The outline of the health bar takes the cast's colour and fills up with it, in front of the other plates."] =
    "每个可打断的施法都会标示。生命条的轮廓变为施法颜色并随施法填满，显示在其他姓名板前方。"
L["Which casts"] = "哪些施法"
L["Important only"] = "仅重要施法"
L["All"] = "全部"
L["Important: only what the game itself marks as important. In a key the addon cannot read the spell, so it cannot have a list of its own."] =
    "重要：只限游戏本身标为重要的施法。在史诗钥石地下城中插件无法读取法术，因此无法自建列表。"
L["Spread enemy plates (game option)"] = "堆叠敌方姓名板（游戏选项）"
L["The game's own setting. Plates push each other apart, so two bars rarely cover one another."] =
    "游戏自带的设置。姓名板会互相推开，生命条很少互相遮挡。"
L["This option cannot change in combat."] = "战斗中无法更改此选项。"

L["Show who holds each mob"] = "显示每个敌人在谁身上"
L["Name who holds the mob"] = "显示持有者的名字"
L["Beside the marker of a mob you do not hold, in the class colour."] = "显示在不在你身上的敌人标记旁，使用职业颜色。"

L["Test on my target"] = "在我的目标上测试"
L["Shows the mark on the health bar of your current target for a few seconds."] = "在当前目标的生命条上显示标记几秒钟。"
L["Target an enemy with a visible nameplate first."] = "请先选中一个姓名板可见的敌人。"

L["Report a problem"] = "报告问题"
L["Report a problem on"] = "报告问题至"
L["Click: choose where to report a problem"] = "点击：选择报告问题的位置"
L["Link copied — paste it in your browser."] = "链接已复制——请粘贴到浏览器中。"
L["Rocket Radar %s — report a problem on %s.|n|nPress Ctrl+C to copy the link, then paste it in your browser. Say what you were doing and what happened."] =
    "Rocket Radar %s——在%s报告问题。|n|n按Ctrl+C复制链接，然后粘贴到浏览器中。请说明你当时在做什么、发生了什么。"

L["Beside each party frame, the major defensives and the burst of each member: lit while active, dark while recharging."] =
    "在每个小队框体旁显示每名成员的主要减伤技能和爆发：生效时点亮，冷却时变暗。"
L["Show mine too"] = "也显示我的"
L["Your own icons beside your frame, with the game's exact recharge."] = "在你的框体旁显示你自己的图标，使用游戏的精确冷却。"
L["Icon size"] = "图标大小"
L["How large the icons are."] = "图标的大小。"
L["Icons per row"] = "每行图标数"
L["After this many, a new row starts; the block stays centred on the frame."] = "超过此数量后换行；整组始终在框体中居中。"
L["Choose the spells"] = "选择法术"
L["Which spells each specialization shows. Everything is checked at first."] = "每个专精显示哪些法术。默认全部勾选。"
L["Spells of the group"] = "小队法术"
L["Minimap button"] = "微缩地图按钮"
L["The button opens this window with a click. Its tooltip shows who the markers are drawn for."] =
    "点击按钮打开此窗口。它的提示中显示标记是为谁绘制的。"
L["Click: open the options"] = "点击：打开选项"

L["Group icons: %d (%d frames found). Reads %d, hidden %d; errors %d."] = "小队图标：%d（找到%d个框体）。读取%d，隐藏%d；错误%d。"
L["The group frames are not on screen: the cast mark shows on them in a group."] = "小队框体不在屏幕上：组队时施法标记会显示在框体上。"
L["The game did not offer the aura container: the sensor cannot work."] = "游戏未提供光环容器：传感器无法工作。"

L["Click: choose a colour"] = "点击：选择颜色"
L["Filling"] = "填充"
L["Full"] = "完整"
L["Pulsing"] = "脉动"
L["Filling: the line fills as the cast goes on, like the game's cast bar. Full: the whole line at once. Pulsing: the whole line, breathing."] =
    "填充：线条随施法进度填满，如同游戏的施法条。完整：整条线一次显示。脉动：整条线轻微闪烁。"
L["Cast colour"] = "施法颜色"
L["A cast that can be interrupted. At first, the game's cast bar art itself."] = "可打断的施法。默认为游戏施法条本身的图样。"
L["Channel colour"] = "引导颜色"
L["A channel that can be interrupted. At first, the game's channel art."] = "可打断的引导法术。默认为游戏的引导图样。"
L["Uninterruptible colour"] = "不可打断颜色"
L["A cast that cannot be interrupted. At first, the game's grey for it."] = "不可打断的施法。默认为游戏使用的灰色。"
L["Defensives and bursts"] = "减伤技能和爆发"
L["Enemy plates"] = "敌方姓名板"
L["Mark whoever is casting"] = "标记正在施法的敌人"
L["Also the uninterruptible"] = "也标记不可打断的"
L["A cast that cannot be interrupted is marked too, in its own colour. Off: only what can be interrupted."] =
    "不可打断的施法也会以自己的颜色标记。关闭：只标记可打断的。"
L["Animation"] = "动画"
L["Which debuffs"] = "哪些减益效果"
L["What I can remove: only the types your specialization removes. All: every debuff that has a type, whoever can remove it."] =
    "我可驱散的：只显示你的专精能驱散的类型。全部：所有带类型的减益效果，无论谁能驱散。"
L["What I can remove"] = "我可驱散的"

L["General"] = "综合"
L["Party frame: left"] = "小队框体：左侧"
L["Party frame: right"] = "小队框体：右侧"
L["Debuffs that come off"] = "可驱散的减益效果"
L["After the cast, each debuff that can be removed: its own icon, a border in its type's colour that empties with the time left, and in its corners the type's symbol and letters, the time and the stacks. The game itself reads the debuff: it works in a fight and in a key."] =
    "施法之后，每个可驱散的减益效果：它的图标、随剩余时间缩短的类型颜色边框，四角显示类型符号和缩写、时间和层数。减益效果由游戏本身读取：在战斗中和史诗钥石地下城中都能使用。"
L["Type"] = "类型"
L["Colour"] = "颜色"
L["Alert"] = "警报"
L["Sound"] = "声音"
L["Off"] = "关"
L["On you"] = "仅限你"
L["Whole group"] = "整个小队"
L["Boss or role debuff"] = "首领或职责"
L["Listen"] = "试听"
L["Sound channel"] = "音量"
L["The game's volume the alerts' sounds follow."] = "警报声音所跟随的游戏音量。"
L["The border's colour for this type. At first, the game's own colour for it."] = "此类型的边框颜色。默认为游戏本身的颜色。"
L["The border's colour for it. At first, the game's red for a debuff without a type."] = "它的边框颜色。默认为游戏给无类型减益效果的红色。"
L["A line at the top of the screen while the debuff lasts: its icon, its type, the spell and who has it, in the class colour. On you: only when it is on you."] =
    "减益效果持续期间，屏幕顶部显示一行：图标、类型、法术和中招者（职业颜色）。仅限你：只在你身上时显示。"
L["Played when the debuff lands, on the alert's members. The game plays it only for the season's debuffs of this type that the game's tables list: one missing from them shows its line without the sound."] =
    "减益效果生效时，对警报范围内的成员播放。游戏只为游戏数据表列出的本赛季此类减益效果播放声音：未列出的只显示文字行，没有声音。"
L["The game plays an alert's sound only for exact spells, and a boss's debuff has no type to list them by: this alert is the text only."] =
    "游戏只为确切的法术播放警报声音，而首领的减益效果没有可供列出的类型：此警报仅显示文字。"
L["Voice: \"Dispel\""] = "语音：“Dispel”"
L["Voice: \"Magic\""] = "语音：“Magic”"
L["Voice: \"Curse\""] = "语音：“Curse”"
L["Voice: \"Poison\""] = "语音：“Poison”"
L["Voice: \"Disease\""] = "语音：“Disease”"
L["Voice: \"Bleed\""] = "语音：“Bleed”"
L["Voice: \"Debuff\""] = "语音：“Debuff”"
L["Raid warning"] = "团队通知"
L["Boss warning"] = "首领警报"
L["Ready check"] = "就位确认"
L["Alarm clock 1"] = "闹钟 1"
L["Alarm clock 2"] = "闹钟 2"
L["Alarm clock 3"] = "闹钟 3"
L["Battle.net toast"] = "Battle.net 浮窗"
L["Magic: dispel"] = "魔法：驱散"
L["Magic: arcane burst"] = "魔法：奥术爆发"
L["Magic: arcane charge"] = "魔法：奥术充能"
L["Magic: arcane cast"] = "魔法：奥术施法"
L["Curse 1"] = "诅咒 1"
L["Curse 2"] = "诅咒 2"
L["Curse: shadow 1"] = "诅咒：暗影 1"
L["Curse: shadow 2"] = "诅咒：暗影 2"
L["Poison 1"] = "中毒 1"
L["Poison 2"] = "中毒 2"
L["Poison: spores 1"] = "中毒：孢子 1"
L["Poison: spores 2"] = "中毒：孢子 2"
L["Disease 1"] = "疾病 1"
L["Disease: plague 1"] = "疾病：瘟疫 1"
L["Disease: plague 2"] = "疾病：瘟疫 2"
L["Bleed 1"] = "流血 1"
L["Bleed 2"] = "流血 2"
L["Bleed 3"] = "流血 3"
L["Bleed 4"] = "流血 4"
L["Boss defeated"] = "首领被击败"
L["Countdown end"] = "倒计时结束"
L["Right click: the game's colour"] = "右键点击：恢复游戏颜色"
L["Party"] = "小队"

L["Profile"] = "配置"
L["Threat"] = "威胁"
L["A line at the top of the screen while an enemy casts at you: the spell's icon and name. Only on you: the game tells whom a cast goes to only for you."] =
    "敌人对你施法期间，屏幕顶部显示一行：法术的图标和名称。仅限你：游戏只在施法目标是你时才告知。"
L["Alerts: all"] = "警报：全部"
L["Cast"] = "施法"
L["Cast animation"] = "施法动画"
L["Cast at you"] = "对你施法"
L["Channel"] = "引导"
L["Every row of the table, shown or not beside the party frame."] = "表格中的所有行，无论是否显示在小队框体旁。"
L["Icon"] = "图标"
L["Letters"] = "缩写"
L["On"] = "开启"
L["Sets the alert of every row at once. The casts take \"On you\" (the game tells whom a cast goes to only for you)."] =
    "一次设置所有行的警报。施法设为“仅限你”（游戏只在施法目标是你时才告知）。"
L["The game does not let an addon play a sound for a cast at you: what is secret in a fight cannot start a sound."] =
    "游戏不允许插件为对你的施法播放声音：战斗中被暴雪屏蔽的数据无法触发声音。"
L["The border's colour for it. At first, the colour of the game's own cast bar art."] = "它的边框颜色。默认为游戏施法条图样的颜色。"
L["Turn all on"] = "全部开启"
L["Uninterruptible"] = "不可打断"
L["What it is"] = "说明"
L["Whether it shows beside the party frame."] = "是否显示在小队框体旁。"
L["— (no list of spells)"] = "—（无法术列表）"
L["— (the game does not allow it)"] = "—（游戏不允许）"
L["Debuffs"] = "减益效果"
L["Alerts"] = "警报"
L["Beside the party frame"] = "小队框体旁"
L["Alerts on the screen"] = "屏幕警报"
L["What to do"] = "应对"
L["an enemy casting"] = "敌人施法中"
L["an enemy channelling"] = "敌人引导中"
L["cannot be interrupted"] = "不可打断"
L["from a boss or a mechanic"] = "来自首领或机制"
L["can be removed"] = "可驱散"
L["you can remove it"] = "你可驱散"
L["interrupt"] = "打断"
L["defensive and heal"] = "减伤和治疗"
L["remove"] = "驱散"
L["no dispel type"] = "无驱散类型"
L["free it"] = "解除"
L["Frees a teammate:"] = "可解除队友："
L["Frees only themselves:"] = "只能解除自己："
L["Without the talent, the class does not have the spell. The icon uses the game's crowd control filter: a stun or a fear without a type can show in it too."] = "没有该天赋，职业就没有该法术。图标使用游戏的控制效果过滤：没有类型的昏迷或恐惧也可能显示在其中。"
L["The border's colour for it. At first, a light blue: the game has no colour for it."] = "边框的颜色。默认为浅蓝色：游戏没有这种效果的颜色。"
L["No class removes it: a boss's or a mechanic's debuff. Defensive and heal."] = "没有职业能驱散：首领或机制的减益效果。减伤和治疗。"
L["No class spell in the game's tables removes it."] = "游戏数据表中没有职业法术能驱散它。"
L["Without the specialization or the talent, the class does not have the spell."] = "没有该专精或天赋，此职业就没有这个法术。"

L["Example"] = "示例"
L["Party frame"] = "小队框体"
L["Casting"] = "施法中"
L["Channelling"] = "引导中"
L["Left: defensives and bursts (lit = on; dark with a sweep = recharging)."] = "左侧：减伤技能和爆发（亮 = 生效；暗并旋转 = 冷却中）。"
L["Right: the cast coming | what you remove | the boss's or the role's."] = "右侧：即将到来的施法 | 你可驱散的 | 首领或职责的。"
L["The cast: the border fills, the time in the middle."] = "施法：边框逐渐填满，中间显示时间。"
L["the type's symbol (the game's)"] = "类型符号（游戏的）"
L["the stacks (above 1)"] = "层数（大于1）"
L["the type's letters (the game's)"] = "类型缩写（游戏的）"
L["the border: the type's colour, emptying"] = "边框：类型颜色，逐渐减少"
L["the time left"] = "剩余时间"

L["Plates"] = "姓名板"
L["The tabs"] = "标签页"
L["Each tab shows one part, with its example on top: the enemy plates, the threat, the party frame, the debuffs and the alerts."] =
    "每个标签页显示一部分，上方附示例：敌方姓名板、威胁、小队框体、减益效果和警报。"
L["Using another nameplate addon? Turn off \"Mark whoever is casting\": the Radar then touches no plate."] =
    "在用其他姓名板插件？关闭“标记正在施法的敌人”：Radar就不会碰任何姓名板。"
L["Yours use the game's exact recharge. A teammate who deals damage shows up after the inspection, out of combat; a tank and a healer, at once."] =
    "你自己的使用游戏的精确冷却。伤害输出队友在脱战观察后才显示；坦克和治疗者立即显示。"
L["Nothing goes on the game's frame. The cast is exact for you; for the others it is still a test. Types and colours: the \"Debuffs\" tab; warnings: the \"Alerts\" tab."] =
    "不会覆盖在游戏框体上。施法对你是精确的；对其他人仍在测试中。类型和颜色：“减益效果”标签页；警报：“警报”标签页。"
L["Colour: a click picks one, a right click goes back to the game's. The symbol and the letters are the game's own."] =
    "颜色：点击选择，右键点击恢复游戏颜色。符号和缩写都是游戏本身的。"
L["The line stays while the debuff lasts. The sound plays only for the season's debuffs the game's tables list. Every alert starts off."] =
    "减益效果持续期间该行一直显示。只有游戏数据表列出的本赛季减益效果才会播放声音。所有警报默认关闭。"
L["casting: the outline fills in the cast's colour, in front of the other plates"] = "施法中：轮廓以施法颜色填满，显示在其他姓名板前方"
L["channelling: the game's green art, emptying"] = "引导中：游戏的绿色图样，逐渐减少"
L["cannot be interrupted: the game's grey (an option, off at first)"] = "不可打断：游戏的灰色（选项，默认关闭）"
L["Not casting"] = "未施法"
L["not casting: the game's plate, nothing of ours"] = "未施法：游戏的姓名板，没有任何添加"
L["The cast bar under the health is the game's own: the Radar only adds the outline."] = "生命条下方的施法条是游戏自带的：Radar只添加轮廓。"
L["Playing a tank"] = "作为坦克"
L["Playing damage or healer (in a group)"] = "作为伤害输出或治疗者（组队时）"
L["Mob"] = "敌人"
L["green: the mob is with you and safe"] = "绿色：敌人稳定在你身上"
L["orange: with you, about to be lost"] = "橙色：在你身上，即将丢失"
L["red and blinking: loose, with the name of who took it"] = "红色闪烁：已脱离，显示抢走者的名字"
L["white: with the other tank"] = "白色：在另一名坦克身上"
L["red: the mob turned to you"] = "红色：敌人转向了你"
L["Safe with you"] = "稳定在你身上"
L["About to be lost"] = "即将丢失"
L["Loose (or turned to you)"] = "已脱离（或转向你）"
L["With the other tank"] = "在另一名坦克身上"
L["The shield's colour in this state. At first, the game's own."] = "此状态下盾牌的颜色。默认为游戏本身的颜色。"

L["Follows your specialization: a tank specialization plays as tank, any other as damage or healer."] =
    "跟随你的专精：坦克专精按坦克，其他专精按伤害输出或治疗者。"
L["The shield beside every enemy plate says who holds it: green, safe with you; orange, about to be lost; red and blinking, loose, with the name of who took it; white, with the other tank."] =
    "每个敌方姓名板旁的盾牌显示敌人在谁身上：绿色，稳定在你身上；橙色，即将丢失；红色闪烁，已脱离，显示抢走者的名字；白色，在另一名坦克身上。"
L["casting: the outline fills in the cast's colour"] = "施法中：轮廓以施法颜色填满"
L["uninterruptible: the game's grey (an option)"] = "不可打断：游戏的灰色（选项）"
L["green: safe with you"] = "绿色：稳定在你身上"
L["red and blinking: loose, with who took it"] = "红色闪烁：已脱离，显示抢走者"
L["Left: defensives and bursts (lit = on; dark with a sweep = recharging). Right: the cast coming | what you remove | the boss's."] =
    "左侧：减伤技能和爆发（亮 = 生效；暗并旋转 = 冷却中）。右侧：即将到来的施法 | 你可驱散的 | 首领的。"

-- (22/11/2026) the yellow state's colour (24/11: the player passed the tank's threat)

-- (24/11/2026) the threat without the percentage: only the states
L["Tank: green is yours and safe, orange and blinking is yours about to be lost, red is loose, white is with another tank. Damage and healers, in a group: yellow when you passed the tank's threat, red when a mob turned to you or to another player."] =
    "坦克：绿色为稳定在你身上，橙色闪烁为在你身上但即将丢失，红色为已脱离，白色为在另一名坦克身上。伤害输出和治疗者，在队伍中：你的威胁超过坦克时为黄色，敌人转向你或其他玩家时为红色。"
L["In a group, only the dangers: yellow and blinking when you passed the tank's threat; red when an enemy turned to you or when another player took it from the tank, with the name."] =
    "在队伍中只显示危险：你的威胁超过坦克时黄色闪烁；敌人转向你或其他玩家从坦克身上抢走时为红色，并显示名字。"
L["yellow and blinking: you passed the tank's threat"] =
    "黄色闪烁：你的威胁超过了坦克"
L["red: another player took it from the tank"] =
    "红色：其他玩家从坦克身上抢走了敌人"
L["You passed the tank's threat"] = "你的威胁超过了坦克"

-- (27/11/2026) the player's own frame (PlayerDebuffs.lua); the game's words where it has them
L["Player frame"] = "玩家框体"
L["Debuffs above the frame"] = "框体上方的减益效果"
L["Above your own frame, the same icons as beside the party frame. The game itself reads the debuff: it works in a fight."] =
    "在你自己的框体上方显示与小队框体旁相同的图标。减益效果由游戏本身读取：战斗中也有效。"
L["Light the frame in the type's colour"] = "以类型颜色点亮框体"
L["While something that can be removed is on you, your frame lights up in its type's colour. With two types, the first one's."] =
    "当你身上有可以驱散的效果时，你的框体会以其类型的颜色亮起。有两种类型时，使用第一种的颜色。"
L["In a group"] = "在队伍中"
L["Automatic: hidden while the party frame already shows you with these icons, so nothing shows twice."] =
    "自动：当小队框体已用这些图标显示你时隐藏，避免重复显示。"
L["Always"] = "总是"
L["Hide"] = "隐藏"
