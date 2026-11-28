-- RocketRadar | Locales/zhTW.lua
-- (04/11/2026) The player's language when the game runs in zhTW. A key absent here falls to the key itself, the English
-- text. Translated without a native speaker's review yet: the game's own terms come from its tables for this language
-- (GlobalStrings.zhTW).
local ADDON, ns = ...

if GetLocale() ~= "zhTW" then return end

local L = ns.L

L["Play as"] = "角色"
L["Automatic"] = "自動"
L["Damage or healer"] = "傷害輸出或治療者"
L["Tank"] = "坦克"
L["Automatic follows your specialization: a tank spec uses the tank markers."] = "自動會跟隨你的專精：坦克專精使用坦克標記。"

L["On every cast that can be interrupted. The outline of the health bar takes the cast's colour and fills up with it, in front of the other plates."] =
    "每個可中斷的施法都會標示。生命條的輪廓變為施法顏色並隨施法填滿，顯示在其他名條前方。"
L["Which casts"] = "哪些施法"
L["Important only"] = "僅重要施法"
L["All"] = "全部"
L["Important: only what the game itself marks as important. In a key the addon cannot read the spell, so it cannot have a list of its own."] =
    "重要：只限遊戲本身標為重要的施法。在傳奇鑰石地城中插件無法讀取法術，因此無法自建清單。"
L["Spread enemy plates (game option)"] = "堆疊敵方名條（遊戲選項）"
L["The game's own setting. Plates push each other apart, so two bars rarely cover one another."] =
    "遊戲本身的設定。名條會互相推開，生命條很少互相遮擋。"
L["This option cannot change in combat."] = "戰鬥中無法變更此選項。"

L["Show who holds each mob"] = "顯示每個敵人在誰身上"
L["Name who holds the mob"] = "顯示持有者的名字"
L["Beside the marker of a mob you do not hold, in the class colour."] = "顯示在不在你身上的敵人標記旁，使用職業顏色。"

L["Test on my target"] = "在我的目標上測試"
L["Shows the mark on the health bar of your current target for a few seconds."] = "在目前目標的生命條上顯示標記幾秒鐘。"
L["Target an enemy with a visible nameplate first."] = "請先選取一個名條可見的敵人。"

L["Report a problem"] = "回報問題"
L["Report a problem on"] = "回報問題至"
L["Click: choose where to report a problem"] = "點擊：選擇回報問題的位置"
L["Link copied — paste it in your browser."] = "連結已複製——請貼到瀏覽器中。"
L["Rocket Radar %s — report a problem on %s.|n|nPress Ctrl+C to copy the link, then paste it in your browser. Say what you were doing and what happened."] =
    "Rocket Radar %s——在%s回報問題。|n|n按Ctrl+C複製連結，然後貼到瀏覽器中。請說明你當時在做什麼、發生了什麼。"

L["Beside each party frame, the major defensives and the burst of each member: lit while active, dark while recharging."] =
    "在每個隊伍框架旁顯示每名成員的主要減傷技能和爆發：生效時亮起，冷卻時變暗。"
L["Show mine too"] = "也顯示我的"
L["Your own icons beside your frame, with the game's exact recharge."] = "在你的框架旁顯示你自己的圖示，使用遊戲的精確冷卻。"
L["Icon size"] = "圖示大小"
L["How large the icons are."] = "圖示的大小。"
L["Icons per row"] = "每行圖示數"
L["After this many, a new row starts; the block stays centred on the frame."] = "超過此數量後換行；整組始終在框架中置中。"
L["Choose the spells"] = "選擇法術"
L["Which spells each specialization shows. Everything is checked at first."] = "每個專精顯示哪些法術。預設全部勾選。"
L["Spells of the group"] = "隊伍法術"
L["Minimap button"] = "小地圖按鈕"
L["The button opens this window with a click. Its tooltip shows who the markers are drawn for."] =
    "點擊按鈕開啟此視窗。它的提示中顯示標記是為誰繪製的。"
L["Click: open the options"] = "點擊：開啟選項"

L["Group icons: %d (%d frames found). Reads %d, hidden %d; errors %d."] = "隊伍圖示：%d（找到%d個框架）。讀取%d，隱藏%d；錯誤%d。"
L["The group frames are not on screen: the cast mark shows on them in a group."] = "隊伍框架不在畫面上：組隊時施法標記會顯示在框架上。"
L["The game did not offer the aura container: the sensor cannot work."] = "遊戲未提供光環容器：感測器無法運作。"

L["Click: choose a colour"] = "點擊：選擇顏色"
L["Filling"] = "填滿"
L["Full"] = "完整"
L["Pulsing"] = "脈動"
L["Filling: the line fills as the cast goes on, like the game's cast bar. Full: the whole line at once. Pulsing: the whole line, breathing."] =
    "填滿：線條隨施法進度填滿，如同遊戲的施法條。完整：整條線一次顯示。脈動：整條線輕微閃爍。"
L["Cast colour"] = "施法顏色"
L["A cast that can be interrupted. At first, the game's cast bar art itself."] = "可中斷的施法。預設為遊戲施法條本身的圖樣。"
L["Channel colour"] = "引導顏色"
L["A channel that can be interrupted. At first, the game's channel art."] = "可中斷的引導法術。預設為遊戲的引導圖樣。"
L["Uninterruptible colour"] = "不可中斷顏色"
L["A cast that cannot be interrupted. At first, the game's grey for it."] = "不可中斷的施法。預設為遊戲使用的灰色。"
L["Defensives and bursts"] = "減傷技能和爆發"
L["Enemy plates"] = "敵方名條"
L["Mark whoever is casting"] = "標記正在施法的敵人"
L["Also the uninterruptible"] = "也標記不可中斷的"
L["A cast that cannot be interrupted is marked too, in its own colour. Off: only what can be interrupted."] =
    "不可中斷的施法也會以自己的顏色標記。關閉：只標記可中斷的。"
L["Animation"] = "動畫"
L["Which debuffs"] = "哪些減益效果"
L["What I can remove: only the types your specialization removes. All: every debuff that has a type, whoever can remove it."] =
    "可被我驅散：只顯示你的專精能驅散的類型。全部：所有帶類型的減益效果，無論誰能驅散。"
L["What I can remove"] = "可被我驅散"

L["General"] = "綜合"
L["Party frame: left"] = "隊伍框架：左側"
L["Party frame: right"] = "隊伍框架：右側"
L["Debuffs that come off"] = "可驅散的減益效果"
L["After the cast, each debuff that can be removed: its own icon, a border in its type's colour that empties with the time left, and in its corners the type's symbol and letters, the time and the stacks. The game itself reads the debuff: it works in a fight and in a key."] =
    "施法之後，每個可驅散的減益效果：它的圖示、隨剩餘時間縮短的類型顏色邊框，四角顯示類型符號和縮寫、時間和層數。減益效果由遊戲本身讀取：在戰鬥中和傳奇鑰石地城中都能使用。"
L["Type"] = "類型"
L["Colour"] = "顏色"
L["Alert"] = "警報"
L["Sound"] = "聲音"
L["Off"] = "關閉"
L["On you"] = "僅限你"
L["Whole group"] = "整個隊伍"
L["Boss or role debuff"] = "首領或角色"
L["Listen"] = "試聽"
L["Sound channel"] = "音量"
L["The game's volume the alerts' sounds follow."] = "警報聲音所跟隨的遊戲音量。"
L["The border's colour for this type. At first, the game's own colour for it."] = "此類型的邊框顏色。預設為遊戲本身的顏色。"
L["The border's colour for it. At first, the game's red for a debuff without a type."] = "它的邊框顏色。預設為遊戲給無類型減益效果的紅色。"
L["A line at the top of the screen while the debuff lasts: its icon, its type, the spell and who has it, in the class colour. On you: only when it is on you."] =
    "減益效果持續期間，畫面頂端顯示一行：圖示、類型、法術和中招者（職業顏色）。僅限你：只在你身上時顯示。"
L["Played when the debuff lands, on the alert's members. The game plays it only for the season's debuffs of this type that the game's tables list: one missing from them shows its line without the sound."] =
    "減益效果生效時，對警報範圍內的成員播放。遊戲只為遊戲資料表列出的本賽季此類減益效果播放聲音：未列出的只顯示文字行，沒有聲音。"
L["The game plays an alert's sound only for exact spells, and a boss's debuff has no type to list them by: this alert is the text only."] =
    "遊戲只為確切的法術播放警報聲音，而首領的減益效果沒有可供列出的類型：此警報僅顯示文字。"
L["Voice: \"Dispel\""] = "語音：「Dispel」"
L["Voice: \"Magic\""] = "語音：「Magic」"
L["Voice: \"Curse\""] = "語音：「Curse」"
L["Voice: \"Poison\""] = "語音：「Poison」"
L["Voice: \"Disease\""] = "語音：「Disease」"
L["Voice: \"Bleed\""] = "語音：「Bleed」"
L["Voice: \"Debuff\""] = "語音：「Debuff」"
L["Raid warning"] = "團隊警告"
L["Boss warning"] = "首領警報"
L["Ready check"] = "準備確認"
L["Alarm clock 1"] = "鬧鐘 1"
L["Alarm clock 2"] = "鬧鐘 2"
L["Alarm clock 3"] = "鬧鐘 3"
L["Battle.net toast"] = "Battle.net 通知"
L["Magic: dispel"] = "魔法：驅散"
L["Magic: arcane burst"] = "魔法：秘法爆發"
L["Magic: arcane charge"] = "魔法：秘法充能"
L["Magic: arcane cast"] = "魔法：秘法施法"
L["Curse 1"] = "詛咒 1"
L["Curse 2"] = "詛咒 2"
L["Curse: shadow 1"] = "詛咒：暗影 1"
L["Curse: shadow 2"] = "詛咒：暗影 2"
L["Poison 1"] = "毒 1"
L["Poison 2"] = "毒 2"
L["Poison: spores 1"] = "毒：孢子 1"
L["Poison: spores 2"] = "毒：孢子 2"
L["Disease 1"] = "疾病 1"
L["Disease: plague 1"] = "疾病：瘟疫 1"
L["Disease: plague 2"] = "疾病：瘟疫 2"
L["Bleed 1"] = "流血 1"
L["Bleed 2"] = "流血 2"
L["Bleed 3"] = "流血 3"
L["Bleed 4"] = "流血 4"
L["Boss defeated"] = "首領被擊敗"
L["Countdown end"] = "倒數結束"
L["Right click: the game's colour"] = "右鍵點擊：恢復遊戲顏色"
L["Party"] = "隊伍"

L["Profile"] = "設定檔"
L["Threat"] = "威脅"
L["A line at the top of the screen while an enemy casts at you: the spell's icon and name. Only on you: the game tells whom a cast goes to only for you."] =
    "敵人對你施法期間，畫面頂端顯示一行：法術的圖示和名稱。僅限你：遊戲只在施法目標是你時才告知。"
L["Alerts: all"] = "警報：全部"
L["Cast"] = "施法"
L["Cast animation"] = "施法動畫"
L["Cast at you"] = "對你施法"
L["Channel"] = "引導"
L["Every row of the table, shown or not beside the party frame."] = "表格中的所有行，無論是否顯示在隊伍框架旁。"
L["Icon"] = "圖示"
L["Letters"] = "縮寫"
L["On"] = "開啟"
L["Sets the alert of every row at once. The casts take \"On you\" (the game tells whom a cast goes to only for you)."] =
    "一次設定所有行的警報。施法設為「僅限你」（遊戲只在施法目標是你時才告知）。"
L["The game does not let an addon play a sound for a cast at you: what is secret in a fight cannot start a sound."] =
    "遊戲不允許插件為對你的施法播放聲音：戰鬥中被暴雪封鎖的資料無法觸發聲音。"
L["The border's colour for it. At first, the colour of the game's own cast bar art."] = "它的邊框顏色。預設為遊戲施法條圖樣的顏色。"
L["Turn all on"] = "全部開啟"
L["Uninterruptible"] = "不可中斷"
L["What it is"] = "說明"
L["Whether it shows beside the party frame."] = "是否顯示在隊伍框架旁。"
L["— (no list of spells)"] = "—（無法術清單）"
L["— (the game does not allow it)"] = "—（遊戲不允許）"
L["Debuffs"] = "減益效果"
L["Alerts"] = "警報"
L["Beside the party frame"] = "隊伍框架旁"
L["Alerts on the screen"] = "畫面警報"
L["What to do"] = "應對"
L["an enemy casting"] = "敵人施法中"
L["an enemy channelling"] = "敵人引導中"
L["cannot be interrupted"] = "不可中斷"
L["from a boss or a mechanic"] = "來自首領或機制"
L["can be removed"] = "可驅散"
L["you can remove it"] = "可被你驅散"
L["interrupt"] = "中斷"
L["defensive and heal"] = "減傷和治療"
L["remove"] = "驅散"
L["no dispel type"] = "無驅散類型"
L["free it"] = "解除"
L["Frees a teammate:"] = "可解除隊友："
L["Frees only themselves:"] = "只能解除自己："
L["Without the talent, the class does not have the spell. The icon uses the game's crowd control filter: a stun or a fear without a type can show in it too."] = "沒有該天賦，職業就沒有該法術。圖示使用遊戲的控場效果過濾：沒有類型的昏迷或恐懼也可能顯示在其中。"
L["The border's colour for it. At first, a light blue: the game has no colour for it."] = "邊框的顏色。預設為淺藍色：遊戲沒有這種效果的顏色。"
L["No class removes it: a boss's or a mechanic's debuff. Defensive and heal."] = "沒有職業能驅散：首領或機制的減益效果。減傷和治療。"
L["No class spell in the game's tables removes it."] = "遊戲資料表中沒有職業法術能驅散它。"
L["Without the specialization or the talent, the class does not have the spell."] = "沒有該專精或天賦，此職業就沒有這個法術。"

L["Example"] = "範例"
L["Party frame"] = "隊伍框架"
L["Casting"] = "施法中"
L["Channelling"] = "引導中"
L["Left: defensives and bursts (lit = on; dark with a sweep = recharging)."] = "左側：減傷技能和爆發（亮 = 生效；暗並旋轉 = 冷卻中）。"
L["Right: the cast coming | what you remove | the boss's or the role's."] = "右側：即將到來的施法 | 你可驅散的 | 首領或角色的。"
L["The cast: the border fills, the time in the middle."] = "施法：邊框逐漸填滿，中間顯示時間。"
L["the type's symbol (the game's)"] = "類型符號（遊戲的）"
L["the stacks (above 1)"] = "層數（大於1）"
L["the type's letters (the game's)"] = "類型縮寫（遊戲的）"
L["the border: the type's colour, emptying"] = "邊框：類型顏色，逐漸減少"
L["the time left"] = "剩餘時間"

L["Plates"] = "名條"
L["The tabs"] = "分頁"
L["Each tab shows one part, with its example on top: the enemy plates, the threat, the party frame, the debuffs and the alerts."] =
    "每個分頁顯示一部分，上方附範例：敵方名條、威脅、隊伍框架、減益效果和警報。"
L["Using another nameplate addon? Turn off \"Mark whoever is casting\": the Radar then touches no plate."] =
    "在用其他名條插件？關閉「標記正在施法的敵人」：Radar就不會碰任何名條。"
L["Yours use the game's exact recharge. A teammate who deals damage shows up after the inspection, out of combat; a tank and a healer, at once."] =
    "你自己的使用遊戲的精確冷卻。傷害輸出隊友在脫戰觀察後才顯示；坦克和治療者立即顯示。"
L["Nothing goes on the game's frame. The cast is exact for you; for the others it is still a test. Types and colours: the \"Debuffs\" tab; warnings: the \"Alerts\" tab."] =
    "不會覆蓋在遊戲框架上。施法對你是精確的；對其他人仍在測試中。類型和顏色：「減益效果」分頁；警報：「警報」分頁。"
L["Colour: a click picks one, a right click goes back to the game's. The symbol and the letters are the game's own."] =
    "顏色：點擊選擇，右鍵點擊恢復遊戲顏色。符號和縮寫都是遊戲本身的。"
L["The line stays while the debuff lasts. The sound plays only for the season's debuffs the game's tables list. Every alert starts off."] =
    "減益效果持續期間該行一直顯示。只有遊戲資料表列出的本賽季減益效果才會播放聲音。所有警報預設關閉。"
L["casting: the outline fills in the cast's colour, in front of the other plates"] = "施法中：輪廓以施法顏色填滿，顯示在其他名條前方"
L["channelling: the game's green art, emptying"] = "引導中：遊戲的綠色圖樣，逐漸減少"
L["cannot be interrupted: the game's grey (an option, off at first)"] = "不可中斷：遊戲的灰色（選項，預設關閉）"
L["Not casting"] = "未施法"
L["not casting: the game's plate, nothing of ours"] = "未施法：遊戲的名條，沒有任何添加"
L["The cast bar under the health is the game's own: the Radar only adds the outline."] = "生命條下方的施法條是遊戲本身的：Radar只添加輪廓。"
L["Playing a tank"] = "作為坦克"
L["Playing damage or healer (in a group)"] = "作為傷害輸出或治療者（組隊時）"
L["Mob"] = "敵人"
L["green: the mob is with you and safe"] = "綠色：敵人穩定在你身上"
L["orange: with you, about to be lost"] = "橘色：在你身上，即將失去"
L["red and blinking: loose, with the name of who took it"] = "紅色閃爍：已脫離，顯示搶走者的名字"
L["white: with the other tank"] = "白色：在另一名坦克身上"
L["red: the mob turned to you"] = "紅色：敵人轉向了你"
L["Safe with you"] = "穩定在你身上"
L["About to be lost"] = "即將失去"
L["Loose (or turned to you)"] = "已脫離（或轉向你）"
L["With the other tank"] = "在另一名坦克身上"
L["The shield's colour in this state. At first, the game's own."] = "此狀態下盾牌的顏色。預設為遊戲本身的顏色。"

L["Follows your specialization: a tank specialization plays as tank, any other as damage or healer."] =
    "跟隨你的專精：坦克專精按坦克，其他專精按傷害輸出或治療者。"
L["The shield beside every enemy plate says who holds it: green, safe with you; orange, about to be lost; red and blinking, loose, with the name of who took it; white, with the other tank."] =
    "每個敵方名條旁的盾牌顯示敵人在誰身上：綠色，穩定在你身上；橘色，即將失去；紅色閃爍，已脫離，顯示搶走者的名字；白色，在另一名坦克身上。"
L["casting: the outline fills in the cast's colour"] = "施法中：輪廓以施法顏色填滿"
L["uninterruptible: the game's grey (an option)"] = "不可中斷：遊戲的灰色（選項）"
L["green: safe with you"] = "綠色：穩定在你身上"
L["red and blinking: loose, with who took it"] = "紅色閃爍：已脫離，顯示搶走者"
L["Left: defensives and bursts (lit = on; dark with a sweep = recharging). Right: the cast coming | what you remove | the boss's."] =
    "左側：減傷技能和爆發（亮 = 生效；暗並旋轉 = 冷卻中）。右側：即將到來的施法 | 你可驅散的 | 首領的。"

-- (22/11/2026) the yellow state's colour (24/11: the player passed the tank's threat)

-- (24/11/2026) the threat without the percentage: only the states
L["Tank: green is yours and safe, orange and blinking is yours about to be lost, red is loose, white is with another tank. Damage and healers, in a group: yellow when you passed the tank's threat, red when a mob turned to you or to another player."] =
    "坦克：綠色為穩定在你身上，橘色閃爍為在你身上但即將失去，紅色為已脫離，白色為在另一名坦克身上。傷害輸出和治療者，在隊伍中：你的威脅值超過坦克時為黃色，敵人轉向你或其他玩家時為紅色。"
L["In a group, only the dangers: yellow and blinking when you passed the tank's threat; red when an enemy turned to you or when another player took it from the tank, with the name."] =
    "在隊伍中只顯示危險：你的威脅值超過坦克時黃色閃爍；敵人轉向你或其他玩家從坦克身上搶走時為紅色，並顯示名字。"
L["yellow and blinking: you passed the tank's threat"] =
    "黃色閃爍：你的威脅值超過了坦克"
L["red: another player took it from the tank"] =
    "紅色：其他玩家從坦克身上搶走了敵人"
L["You passed the tank's threat"] = "你的威脅值超過了坦克"

-- (27/11/2026) the player's own frame (PlayerDebuffs.lua); the game's words where it has them
L["Player frame"] = "玩家框架"
L["Debuffs above the frame"] = "框架上方的減益效果"
L["Above your own frame, the same icons as beside the party frame. The game itself reads the debuff: it works in a fight."] =
    "在你自己的框架上方顯示與隊伍框架旁相同的圖示。減益效果由遊戲本身讀取：戰鬥中也有效。"
L["Light the frame in the type's colour"] = "以類型顏色點亮框架"
L["While something that can be removed is on you, your frame lights up in its type's colour. With two types, the first one's."] =
    "當你身上有可以驅散的效果時，你的框架會以其類型的顏色亮起。有兩種類型時，使用第一種的顏色。"
L["In a group"] = "組隊時"
L["Automatic: hidden while the party frame already shows you with these icons, so nothing shows twice."] =
    "自動：當隊伍框架已用這些圖示顯示你時隱藏，避免重複顯示。"
L["Always"] = "永遠"
L["Hide"] = "隱藏"
