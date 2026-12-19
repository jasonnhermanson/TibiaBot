local buttons,report,edit,notice={},nil,nil,nil
function setDefaultTab()end
function macro()end
function HuntSection()return function()end end
now=0 storage={rpSets={["1"]={weapon=110,ammo=111}}}
UI={Button=function(k,f)buttons[k]=f end,Label=function(text)
 local w={setText=function(self,v)self.text=v end}
 if text=="Preview only" then notice=w end
 return w end,
 MultilineEditorWindow=function(text,_,cb)report=text edit=cb end}
local function item(id,name,tip)
 return {getId=function()return id end,getName=function()return name end,getTooltip=function()return tip end,
 isContainer=function()return false end,isStackable=function()return false end}
end
local items={item(100,"Rare sword"),item(101,"Hat","Rarity: Epic"),item(102,"Mythic bow"),
 item(103,"[Legendary] axe"),item(104,"Sword"),item(105,"Rare armor","Rarity: Legendary"),
 item(106,"Rare wand"),item(107,"Rare hammer"),item(110,"Epic crossbow")}
local bag={getName=function()return "Backpack"end,getItems=function()return items end}
local corpse={getName=function()return "Dead rat"end,getItems=function()error("unexpected loot window")end}
InventorySlotFirst=1 InventorySlotLast=10
function getInventoryItem(slot)if slot==1 then return items[7] end end
g_game={getLocalPlayer=function()return {}end,getContainers=function()return {bag,corpse}end}
local root="client/cavebot_1.4/"
for _,module in ipairs({"inventory","organizer","exchange"})do dofile(root..module..".lua")end
buttons["Upgrade keep IDs"]() edit("107")
assert(Bags172.protected(107))
buttons["Rarity preview"]()
assert(report:find("Review (2)",1,true) and report:find("Keep (5)",1,true) and report:find("Unknown rarity (2)",1,true),report)
InventorySlotFirst=nil
buttons["Rarity preview"]() assert(report:find("Review (0)",1,true))
buttons["Read forge dust"]() assert(notice.text=="Window API unavailable")
local function widget(title,children)
 return {isVisible=function()return true end,getText=function()return title end,getChildren=function()return children or {}end}
end
local parts={widget("Increase Dust Limit"),widget("500/735")}
local windows={widget("Exaltation Forge",parts),widget("Rarity Exchange",{widget("Dust Yield: 15"),widget("Classification: I")})}
g_ui={getRootWidget=function()return widget("root",windows)end}
buttons["Read forge dust"]() assert(report:find("At or below threshold",1,true))
parts[2]=widget("501/735")
buttons["Read forge dust"]() assert(report:find("Above threshold",1,true))
parts[3]=widget("5/10")
buttons["Read forge dust"]() assert(notice.text=="Use manual dust")
buttons["Enter dust"]() edit("501/735,330")
assert(report:find("After upgrade  171",1,true))
buttons["Enter dust"]() edit("736/735")
assert(notice.text=="Check dust values")
buttons["Dust threshold"]() edit("600")
assert(storage.exchange177.threshold==600)
buttons["Exchange labels"]() assert(report:find("Dust Yield: 15",1,true))
windows[3]=windows[2]
buttons["Exchange labels"]() assert(notice.text=="Multiple windows")
print("PASS: rarity protection, unreadable slots, ambiguous windows, manual cost and strict dust threshold")
