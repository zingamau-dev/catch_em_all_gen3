-- Catch 'em All Gen 3 - 1.0.0, for RUBY, SAPPHIRE and EMERALD
-- 1. Gifts: the nine starters as badges are won, then POKéMON, fossils, items.
-- 2. Legends and other single encounters, after the League.
-- 3. BIRCH's scholar, with a clue for all of them, and the NATIONAL DEX.
-- 4. Wild POKéMON.
local mod = ...

local function engine(name) return require("src.core.game3." .. name) end

local EDITIONS = { emerald = true, ruby = true, sapphire = true }

-- The game being played, or nil when it isn't one of these.
local function edition()
  local version = require("src.core.GameVersion").get()
  return EDITIONS[version] and version or nil
end

local function isEmerald() return edition() == "emerald" end

-- "EM_ROUTE104", "ROUTE_104" and "ROUTE104" are the same place.
local function key(mapId)
  return (tostring(mapId):upper():gsub("^EM_", ""):gsub("^RU_", ""):gsub("^SA_", "")
    :gsub("[^A-Z0-9]", ""))
end

---------------------------------------------------------------------------
-- Gifts. "own" is the value of VAR_STARTER_MON for the Hoenn trio: the one
-- picked from Birch's bag is never offered again.
-- Everybody tells the same "story"; then comes either the question or, with
-- too few badges, "early".
---------------------------------------------------------------------------
local GIFTS = {
  { species = "TREECKO", level = 10, badges = 1, own = 0,
    map = "ROUTE104_PRETTY_PETAL_FLOWER_SHOP", x = 9, y = 4, facing = "down", sprite = 47,
    story = "This TREECKO sneaked in and won't\nleave our plants alone.",
    ask = "Would you take it with you?",
    yes = "Thank you! Take good care of it!",
    no = "Oh… If you change your mind,\nit will be here.",
    after = "How is TREECKO doing?\nOur plants are safe at last!",
    early = "But it's a proud little thing…\nIt turns its back on everybody!\fIt only perks up when it sees a\nshiny BADGE on someone's jacket.\fMaybe once you've beaten your\nfirst GYM, it will notice you!" },
  { species = "MUDKIP", level = 10, badges = 2, own = 2,
    map = "SLATEPORT_CITY_HARBOR", x = 14, y = 11, facing = "down", sprite = 49,
    story = "This MUDKIP followed our ship all\nthe way into port.\fIt wants to see the world!",
    ask = "Will you take it along?",
    yes = "Good! Fair winds to you both!",
    no = "No? Then it can help me scrub\nthe deck for now.",
    after = "Is MUDKIP enjoying the trip?\nThe deck has never been so dirty!",
    early = "But the sea teaches you one thing:\nnever sail with a green crew.\fEvery sailor here has a couple of\nstorms behind him.\fWin a couple of BADGES, two would\ndo, and I'll call you a sailor!" },
  { species = "TORCHIC", level = 15, badges = 3, own = 1,
    map = "ROUTE113_GLASS_WORKSHOP", x = 8, y = 6, facing = "down", sprite = 21,
    story = "TORCHIC here keeps the furnace\nlit, but it dreams of battles.",
    ask = "Will you train it?",
    yes = "Off you go, little one.\nStay warm!",
    no = "Then the furnace stays hot\na while longer.",
    after = "Without TORCHIC I'm back to\nusing matches!",
    early = "Glass and POKéMON are alike, you\nknow. Rush them, and they crack.\fI've shaped this one with care for\nyears. I can't let just anyone…\fLet three GYM LEADERS test you\nfirst. Then we'll talk again." },
  { species = "CHARMANDER", level = 15, badges = 4,
    map = "LAVARIDGE_TOWN", x = 12, y = 11, facing = "up", sprite = 55,
    story = "I found this CHARMANDER near the\ncrater. It isn't from HOENN.",
    ask = "It needs a strong TRAINER.\nIs that you?",
    yes = "I knew it! Keep that flame\nburning!",
    no = "I see. The hot springs will keep\nit cozy until you're ready.",
    after = "CHARMANDER's flame must be\nburning bright by now!",
    early = "If the flame on its tail goes out,\nit's over. I can't stop worrying!\fOur LEADER, FLANNERY, knows all\nabout fire.\fIf you had her BADGE and three\nmore, I'd sleep soundly at last." },
  { species = "BULBASAUR", level = 15, badges = 5,
    map = "FORTREE_CITY", x = 3, y = 9, facing = "down", sprite = 32,
    story = "A BULBASAUR in FORTREE! It must\nhave come from far away.",
    ask = "It likes you. Will you take it?",
    yes = "It looks so happy!\nTake it into the sun often!",
    no = "All right. It loves napping in\nthe grass here anyway.",
    after = "Has BULBASAUR's bulb grown?\nI hope I'll see it bloom!",
    early = "It's still a bit scared, though.\nIt hides at every noise.\fI promised I'd find it someone\nwho never backs down.\fSomeone with five BADGES, say.\nIs that too much to dream of?" },
  { species = "SQUIRTLE", level = 15, badges = 5,
    map = "ROUTE118", x = 40, y = 11, facing = "up", sprite = 50,
    story = "I was fishing for MAGIKARP and\nup came this SQUIRTLE!",
    ask = "It's no use to me.\nDo you want it?",
    yes = "Ha! The best thing I ever caught!\nTreat it well!",
    no = "Suit yourself! It eats all\nmy bait, though…",
    after = "I'm still fishing for MAGIKARP.\nHow's that SQUIRTLE?",
    early = "Little rascal soaked the last\nTRAINER who tried to pet it!\fPoor kid ran off crying, and with\nfour BADGES on him, too!\fSo I'd say it takes five to stand\nup to this one. Ha ha!" },
  { species = "CHIKORITA", level = 15, badges = 6,
    map = "ROUTE123_BERRY_MASTERS_HOUSE", x = 9, y = 3, facing = "down", sprite = 12,
    story = "Grandpa's BERRIES smell so good\nthat CHIKORITA moved in!",
    ask = "It wants to travel now.\nCan it go with you?",
    yes = "Bye-bye, CHIKORITA!\nCome back for BERRIES!",
    no = "Okay! We'll water the BERRIES\ntogether!",
    after = "I saved some BERRIES for\nCHIKORITA!",
    early = "But Grandpa says the road is full\nof scary POKéMON…\fHe told me a hero with six BADGES\nwould come for it one day.\fAre you still on your way to being\na hero? We'll wait for you!" },
  { species = "CYNDAQUIL", level = 15, badges = 6,
    map = "LILYCOVE_CITY_HARBOR", x = 14, y = 11, facing = "down", sprite = 48,
    story = "I came from JOHTO with this\nCYNDAQUIL.\fI'm too old for adventures now.",
    ask = "Will you show it HOENN?",
    yes = "Splendid! It has waited so long\nfor this.",
    no = "Take your time. We are in\nno hurry.",
    after = "Write to me about CYNDAQUIL's\nadventures, will you?",
    early = "We crossed the sea together, it\nand I. It's all I have from home.\fForgive an old man, but I must be\nsure it will be in good hands.\fCome and see me when your sixth\nBADGE is shining on your chest." },
  { species = "TOTODILE", level = 15, badges = 7,
    map = "MOSSDEEP_CITY", x = 17, y = 11, facing = "down", sprite = 54,
    story = "This TOTODILE swam here all by\nitself! It bites everything!",
    ask = "Can you handle it?",
    yes = "Wow! Watch your fingers!",
    no = "Ouch! It bit me again!",
    after = "My fingers are fine now.\nHow are yours?",
    early = "It chewed my float, my shorts and\neven the GYM's front door!\fMy big sister has six BADGES, and\nit bit her, too!\fI bet it would only behave with\nsomeone who has seven!" },
}

---------------------------------------------------------------------------
-- Single gifts and items. Same texts as above, plus:
--   native   local id of somebody who already lives there: they keep all their
--            own lines and only speak up when the gift is due
--   after    left out for them, so they go back to their own lines
--   pre      game flags that must already be set (their own gift comes first)
--   badge    one precise badge;  league = after the Hall of Fame
--   items    items instead of a POKéMON;  egg = the POKéMON is in an EGG
--   chain    once received, the same person goes straight on to the next gift
--   rs       what is different in RUBY and SAPPHIRE;  only = "rs": just there
--   lacks    only for who has none of these species and not this item
---------------------------------------------------------------------------
local SINGLES = {
  { species = "EEVEE", level = 20,
    map = "ROUTE114_LANETTES_HOUSE", x = 5, y = 4, facing = "down",
    native = 1, pre = { "FLAG_RECEIVED_DOLL_LANETTE" },
    unhide = "FLAG_HIDE_LANETTES_HOUSE_LANETTE", rs = { unhide = "FLAG_HIDE_LANETTE" },
    story = "LANETTE: Oh, one more thing!\fMy friend BILL sent me an EEVEE\nthrough the PC. From KANTO!\fIt loves the mess in here, but it\nkeeps chewing on my cables…",
    ask = "Could you give it a better home?",
    yes = "LANETTE: What a relief!\fBILL says it can evolve in many\nways. Tell me which one you pick!",
    no = "LANETTE: I understand…\nI'll hide the cables, then." },

  { species = "TYROGUE", level = 15, badge = 2,
    map = "DEWFORD_TOWN", x = 4, y = 16, facing = "down", sprite = 44,
    story = "Hoo-hah! TYROGUE and I train on\nthis beach every single day!",
    ask = "You beat BRAWLY, so it wants to\nlearn from you! Will you teach it?",
    yes = "Hoo-hah! Show no mercy!\fHow it grows depends on how you\ntrain it. Remember that!",
    no = "Then we run ten more laps!\nHoo-hah!",
    early = "Its dream is to match BRAWLY, the\nGYM LEADER, blow for blow.\fSo far it has only matched him in\nfalling off a surfboard…\fIf you ever beat him, come back!\nIt would follow you anywhere!",
    after = "My laps are lonely without\nTYROGUE… Hoo… hah…" },

  { species = "LAPRAS", level = 30,
    map = "PACIFIDLOG_TOWN", x = 4, y = 13, facing = "down", sprite = 29,
    story = "Some nights you can hear singing\nfrom under our floating houses.\fIt's this LAPRAS. It lost its herd\nin the currents, long ago.",
    ask = "It wants to look for them.\nWill you carry on the search?",
    yes = "Listen… It's singing again.\nIt sounds happy this time.",
    no = "The sea is patient.\nSo is LAPRAS.",
    after = "The nights are quiet now.\nI hope LAPRAS finds its herd." },

  { species = "TOGEPI", egg = true, league = true,
    map = "ROUTE117_POKEMON_DAY_CARE", x = 8, y = 4, facing = "down", sprite = 34,
    story = "I carried this EGG all the way\nfrom JOHTO.",
    ask = "They say it hatches smiling if a\nkind CHAMPION holds it. Will you?",
    yes = "Keep it close and walk a lot.\nIt will hear your footsteps!",
    no = "I'll keep it warm a bit longer.",
    early = "An old tale says such an EGG\nshares its joy with kind people.\fThe couple here is so gentle, but\nthey told me to wait.\f“One day a new CHAMPION will come\nthrough that door,” they said.",
    after = "I'm sure it was born smiling!",
    rumor = "A traveler brought an EGG from\nJOHTO to the DAY CARE.\fShe only wants to give it to\na CHAMPION!" },

  { species = "UP-GRADE", items = { { "UP-GRADE", 218 } }, league = true,
    map = "RUSTBORO_CITY_DEVON_CORP_3F", x = 17, y = 5, facing = "down",
    native = 1, pre = { "FLAG_RECEIVED_EXP_SHARE" },
    story = "MR. STONE: So the CHAMPION is the\nyoungster who ran errands for me!\fWe received this from SILPH CO.\nin KANTO.\fIt's meant for a POKéMON made\nentirely of data!",
    ask = "Our labs have no use for it.\nWould you like it?",
    yes = "MR. STONE: They say it works when\nthat POKéMON is traded.",
    no = "MR. STONE: Then it stays on my\ndesk as a paperweight. Ha ha!",
    rumor = "MR. STONE of the DEVON CORP. has\na curious gift from KANTO.\fHe says it's for the CHAMPION." },

  { species = "DEEP SEA", items = { { "DEEPSEATOOTH", 192 }, { "DEEPSEASCALE", 193 } }, league = true,
    map = "SLATEPORT_CITY_HARBOR", x = 6, y = 13, facing = "down",
    native = 4, pre = { "FLAG_EXCHANGED_SCANNER" },
    unhide = "FLAG_HIDE_SLATEPORT_CITY_HARBOR_CAPTAIN_STERN",
    rs = { unhide = "FLAG_HIDE_STERN_SLATEPORT_HARBOR" },
    story = "CAPT. STERN: Your SCANNER is a\nmarvel!\fIt led us to a trench full of\nDEEPSEATEETH and DEEPSEASCALES!",
    ask = "It's only fair to share them.\nWill you take one of each?",
    yes = "CAPT. STERN: A CLAMPERL would\nknow what to do with those!",
    no = "CAPT. STERN: No? I'll keep them\nsafe for you, then.",
    rumor = "CAPT. STERN found a trench full\nof teeth and scales!\fHe's back in SLATEPORT HARBOR." },

  { species = "EON TICKET", items = { { "EON TICKET", 275 } }, league = true,
    map = "PETALBURG_CITY_GYM", x = 4, y = 2, facing = "down",
    native = 1, pre = { "FLAG_BADGE05_GET" }, sets = { "FLAG_ENABLE_SHIP_SOUTHERN_ISLAND" },
    rs = { sets = { "FLAG_SYS_HAS_EON_TICKET" } },
    story = "DAD: So my child is the CHAMPION!\nI'm so proud of you.\fI've been keeping something for\nthis day. It's a ferry ticket.",
    ask = "It leads to an island that isn't\non any map. Do you want it?",
    yes = "DAD: The ferry leaves from\nLILYCOVE CITY.\fThey say two POKéMON are bound to\nthat place, brother and sister.",
    no = "DAD: I'll keep it safe for you.",
    rumor = "Your father NORMAN was looking\nfor you!\fHe's in his GYM, and he has some\nsort of ticket in his hand." },

  -- EMERALD has the second HOENN FOSSIL in the DESERT UNDERPASS.
  { species = "LILEEP", level = 20, league = true, chain = true, only = "rs",
    map = "ROUTE114_FOSSIL_MANIACS_TUNNEL", x = 6, y = 5, facing = "down", native = 1,
    pre = { "FLAG_HIDE_ROOT_FOSSIL" }, lacks = { 388, 389, item = 286 },
    story = "I'm the FOSSIL MANIAC…\nYou took a FOSSIL in the desert…\fI dug up the other one…\nI kept it under my pillow…\fBut my brother took it to DEVON…\nNow it's a LILEEP, and it sways…",
    ask = "Its arms are in my soup again…\nWill you take it…?",
    yes = "Goodbye, LILEEP… The soup is all\nmine now…",
    no = "It likes my soup, I think…" },

  { species = "ANORITH", level = 20, league = true, chain = true, only = "rs",
    map = "ROUTE114_FOSSIL_MANIACS_TUNNEL", x = 6, y = 5, facing = "down", native = 1,
    pre = { "FLAG_HIDE_ROOT_FOSSIL" }, lacks = { 390, 391, item = 287 },
    story = "I'm the FOSSIL MANIAC…\nYou took a FOSSIL in the desert…\fI dug up the other one…\nI kept it under my pillow…\fBut my brother took it to DEVON…\nNow it's an ANORITH, and it swims…",
    ask = "It sleeps in my teapot…\nWill you take it…?",
    yes = "Goodbye, ANORITH… I can make tea\nagain…",
    no = "Then no tea for me tonight…" },

  { species = "OMANYTE", level = 20, league = true, chain = true,
    map = "ROUTE114_FOSSIL_MANIACS_TUNNEL", x = 6, y = 5, facing = "down", native = 1,
    rs = { story = "I did something terrible…\nI had some FOSSILS from KANTO…\fMy brother took them to DEVON…\nNow they swim, and look at me…\fOne is an OMANYTE…" },
    story = "I'm the FOSSIL MANIAC…\nI did something terrible…\fI had some FOSSILS from KANTO…\nMy brother took them to DEVON…\fNow they swim, and blink, and look\nat me… One is an OMANYTE…",
    ask = "It misses the sea, down here…\nWill you take it…?",
    yes = "So nice… So dreamy…\fBut wait… That's not all…",
    no = "Then it stays in my bucket…\nWe both like buckets…",
    rumor = "The FOSSIL MANIAC on ROUTE 114\ntalks to someone in his tunnel…\fI'm told that they answer him!" },

  { species = "KABUTO", level = 20, league = true, chain = true,
    map = "ROUTE114_FOSSIL_MANIACS_TUNNEL", x = 6, y = 5, facing = "down", native = 1,
    after_gift = "omanyte",
    story = "There's KABUTO, too… It lives in\nthe sand under my bed…\fIt grabs my foot when I sleep…\nIt's so dreamy…",
    ask = "But a tunnel is no place to grow…\nWill you take it…?",
    yes = "Goodbye, KABUTO… My foot will\nmiss you…",
    no = "It's holding my foot anyway…" },

  { species = "AERODACTYL", level = 20, league = true, chain = true,
    map = "ROUTE114_FOSSIL_MANIACS_TUNNEL", x = 6, y = 5, facing = "down", native = 1,
    after_gift = "kabuto",
    story = "This is the last one… It came out\nof a piece of old amber…\fIt's an AERODACTYL… It keeps\nbumping its head on my ceiling…",
    ask = "It needs the sky… I only have\nrocks… Will you take it…?",
    yes = "Fly, AERODACTYL… Fly…\fI'll go back to my FOSSILS… The\nones that stay still…",
    no = "Bump… There it goes again…" },
}

local ALL, byMap, byNative = {}, {}, {}
for _, list in ipairs({ GIFTS, SINGLES }) do
  for _, gift in ipairs(list) do
    ALL[#ALL + 1] = gift
    gift.flag = "mod:gift_" .. gift.species:lower():gsub("[^a-z]", "_")
    local place = key(gift.map)
    if gift.native then
      byNative[place] = byNative[place] or {}
      table.insert(byNative[place], gift)
    else
      byMap[place] = byMap[place] or {}
      table.insert(byMap[place], gift)
    end
  end
end

-- Swaps in what is different in RUBY and SAPPHIRE, and back.
-- An entry can carry "rs", "ruby" or "sapphire": fields that replace its own.
local adapted, replaced = "emerald", {}
local ADAPTED = { ALL }
local function adapt()
  local now = edition()
  if not now or now == adapted then return end
  adapted = now
  for i = #replaced, 1, -1 do
    local change = replaced[i]
    change[1][change[2]] = change[3]
  end
  replaced = {}
  for _, list in ipairs(ADAPTED) do
    for _, entry in ipairs(list) do
      for _, fields in ipairs({ now ~= "emerald" and entry.rs or {}, entry[now] or {} }) do
        for field, value in pairs(fields) do
          replaced[#replaced + 1] = { entry, field, entry[field] }
          entry[field] = value
        end
      end
    end
  end
end

-- "only": the one edition something exists in, or "rs" for both of them.
local function isHere(entry)
  return not entry.only or entry.only == adapted or (entry.only == "rs" and adapted ~= "emerald")
end

-- RUBY and SAPPHIRE don't note which FOSSIL was picked: look at what's there.
local function lacks(list)
  if not list then return true end
  local session = engine("runtime").getSession()
  if engine("bag").has(session.bag, list.item, 1) then return false end
  for _, species in ipairs(list) do
    if engine("dex").isOwned(session.dex, species) then return false end
  end
  return true
end

local function badgeCount()
  local count = 0
  for i = 1, 8 do
    if mod.world:getFlag(("FLAG_BADGE0%d_GET"):format(i)) then count = count + 1 end
  end
  return count
end

local function ownStarter()
  return engine("rse.init").var("VAR_STARTER_MON")
end

local function earned(gift)
  if gift.badges and badgeCount() < gift.badges then return false end
  if gift.badge and not mod.world:getFlag(("FLAG_BADGE0%d_GET"):format(gift.badge)) then return false end
  if gift.league and not mod.world:getFlag("FLAG_SYS_GAME_CLEAR") then return false end
  return true
end

local function giftScript(gift)
  if mod.world:getFlag(gift.flag) then return { { "show_text", gift.after } } end
  if not earned(gift) then
    return { { "show_text", gift.story .. "\f" .. gift.early } }
  end
  local rows = { { "ask", gift.story .. "\f" .. gift.ask }, { "jump_if_false", "no" } }
  local function add(...) rows[#rows + 1] = { ... } end
  if gift.items then
    -- A full bag ends the script here; what was already handed over is noted.
    for _, item in ipairs(gift.items) do
      local got = "mod:item_" .. item[2]
      if not mod.world:getFlag(got) then
        add("give_item", item[2], 1, "You received the " .. item[1] .. "!")
        add("set_flag", got)
      end
    end
  elseif gift.egg then
    add("set_flag", "mod:egg_wanted")
    add("end")
  else
    add("give_pokemon", gift.species, gift.level)
    add("jump_if_false", "full")
  end
  add("set_flag", gift.flag)
  add("show_text", gift.yes)
  add("end")
  add("label", "full")
  add("show_text", "You have no room for it.\nCome back later!")
  add("end")
  add("label", "no")
  add("show_text", gift.no)
  add("end")
  return rows
end

local function run(rows, onDone)
  local ok, why = mod.world:queueScript(rows, onDone and { onDone = onDone } or nil)
  if not ok then mod.log:error("script refused: %s", tostring(why)) end
end

-- There is no script row for EGGS, so it is handed over between two scripts.
local function giveEgg(gift)
  if not mod.world:getFlag("mod:egg_wanted") then return end
  mod.world:setFlag("mod:egg_wanted", false)
  local session = engine("runtime").getSession()
  local species = require("src.mods.Gen3Compat").speciesId(gift.species)
  local given, code = engine("party").giveEgg(session, species, { toPC = true })
  if given then
    mod.world:setFlag(gift.flag, true)
    local rows = { { "show_text", "You received the EGG!" } }
    -- With a full party, the game's own line about the BOX it was sent to.
    if code == engine("party").MON_GIVEN_TO_PC then
      rows[#rows + 1] = { "show_text", engine("storage").pcTransferMessage(session, "EGG") }
    end
    rows[#rows + 1] = { "show_text", gift.yes }
    run(rows)
  else
    run({ { "show_text", "You have no room for it.\nCome back later!" } })
  end
end

---------------------------------------------------------------------------
-- People on the map
---------------------------------------------------------------------------
local live = {} -- npc id -> gift

-- Added straight to the map's object list: mod.world:spawnNpc refuses while
-- the screen is still changing map, which is exactly when this runs.
local function refresh()
  if not edition() then return end
  adapt()
  local mapId = engine("map").current
  for _, gift in ipairs(byMap[key(mapId)] or {}) do
    for id, other in pairs(live) do
      if other == gift then engine("objects").removeRuntimeObject(id, mod.id); live[id] = nil end
    end
    local mine = gift.own and gift.own == ownStarter() and not mod.world:getFlag(gift.flag)
    if not mine then
      local id, why = engine("objects").addRuntimeObject(mapId, {
        x = gift.x, y = gift.y, facing = gift.facing, graphicsId = gift.sprite,
        movementType = gift.facing == "up" and 7 or 8, -- MOVEMENT_TYPE_FACE_UP / _DOWN
      }, mod.id)
      if id then live[id] = gift
      else mod.log:error("%s: %s", tostring(mapId), tostring(why)) end
    end
  end
end

mod.events:on("map.entered", refresh)

-- The gift somebody who already lives here has to offer right now, if any.
local function nativeGift(target)
  if not edition() or target.runtime then return nil end
  for _, gift in ipairs(byNative[key(engine("map").current)] or {}) do
    if gift.native == target.localId and not mod.world:getFlag(gift.flag)
      and isHere(gift) then
      local due = earned(gift) and lacks(gift.lacks)
        and not (gift.after_gift and not mod.world:getFlag("mod:gift_" .. gift.after_gift))
      for _, flag in ipairs(gift.pre or {}) do due = due and mod.world:getFlag(flag) end
      if due then return gift end
    end
  end
end

local function offer(gift, target)
  run(giftScript(gift), function()
    if mod.world:getFlag(gift.flag) then
      for _, flag in ipairs(gift.sets or {}) do mod.world:setFlag(flag, true) end
    end
    if gift.egg then giveEgg(gift) end
    if gift.chain and mod.world:getFlag(gift.flag) then
      local more = nativeGift(target)
      if more then offer(more, target) end
    end
  end)
end

---------------------------------------------------------------------------
-- Legends and other one-time encounters, all after the Hall of Fame.
--   icon     drawn with its own party icon: there is no map picture of it
--   object   always there: a rock, a tree or a ball that only gives a "hint"
--            until it is time; without it the POKéMON itself appears
--   need     encounters that must be over first;  flag = the same, a game flag
--   rumor    what BIRCH's aide says when it is time;  lore = before that
--   wake     shown when the last encounter it needed is over
--   only, rs, ruby, sapphire: as for the gifts
--   stage    it waits out of reach and comes forward when the player steps on
--            { x, y };  layout = the map to show meanwhile
--   approach where the test tool should drop the player
---------------------------------------------------------------------------
local LEGENDS = {
  { species = "SNORLAX", id = 143, level = 30, sprite = 177,
    map = "ROUTE118", x = 58, y = 8, facing = "down",
    ask = "SNORLAX is fast asleep, right in\nthe way.\fTry to wake it up?",
    rumor = "Somebody very big has fallen\nasleep on ROUTE 118.\fPeople have to squeeze past it to\nreach ROUTE 119!" },

  { species = "ARTICUNO", id = 144, level = 50, icon = true, sprite = 86,
    map = "SHOAL_CAVE_LOW_TIDE_ICE_ROOM", x = 13, y = 18, facing = "down",
    ask = "The air itself is freezing around\nit.\fDo you step forward?",
    rumor = "SHOAL CAVE is freezing over, even\nin summer.\fThey say the cold comes from its\nicy chamber, at low tide." },

  { species = "ZAPDOS", id = 145, level = 50, icon = true, sprite = 86,
    map = "NEW_MAUVILLE_INSIDE", x = 34, y = 7, facing = "left",
    ask = "Sparks jump from its wings to the\ngenerator.\fDo you step forward?",
    rumor = "MAUVILLE CITY gets power nobody\nis making!\fIt must come from the generator of\nNEW MAUVILLE, under ROUTE 110." },

  { species = "MOLTRES", id = 146, level = 50, icon = true, sprite = 86,
    map = "FIERY_PATH", x = 9, y = 2, facing = "down",
    ask = "The heat makes the air around it\nshimmer.\fDo you step forward?",
    rumor = "Hikers saw a bird of flames dive\ninto FIERY PATH.\fIt's nesting in a corner that only\nSTRENGTH can reach." },

  { species = "RAIKOU", id = 243, level = 50, icon = true, sprite = 86,
    map = "ROUTE110", x = 34, y = 25, facing = "down",
    ask = "Thunder rumbles, but there isn't\na cloud in the sky.\fDo you step forward?",
    rumor = "Lightning keeps striking the same\nspot on ROUTE 110.\fIt's the little island below the\nCYCLING ROAD." },

  { species = "ENTEI", id = 244, level = 50, icon = true, sprite = 86,
    map = "JAGGED_PASS", x = 18, y = 19, facing = "down",
    rs = { facing = "left" },
    ask = "The ground is burning hot under\nits paws.\fDo you step forward?",
    rumor = "Each time MT. CHIMNEY rumbles, a\nroar answers from JAGGED PASS!" },

  { species = "SUICUNE", id = 245, level = 50, icon = true, sprite = 86,
    map = "ROUTE120", x = 17, y = 13, facing = "right",
    ask = "A cold wind blows over the pond.\nIt's looking right at you.\fDo you step forward?",
    rumor = "The pond on ROUTE 120 has turned\nas clear as crystal.\fIt happens where a certain beast\nhas passed, they say in JOHTO." },

  { species = "CELEBI", id = 251, level = 30, object = true, sprite = 82,
    map = "PETALBURG_WOODS", x = 17, y = 24, facing = "down",
    hint = "A small tree. For a moment, you\nthought you heard a voice…",
    ask = "Something is rustling among\nthe leaves…\fTake a closer look?",
    after = "The leaves are still.\nWhatever was here is gone.",
    rumor = "In PETALBURG WOODS there's a tree\nthat isn't on my old maps.\fIt's as if it came from another\ntime…" },

  { species = "JIRACHI", id = 409, level = 30, object = true, sprite = 86,
    map = "METEOR_FALLS_B1F_2R", x = 3, y = 3, facing = "down",
    hint = "A stone that fell from the sky.\fIt looks like someone wrote on it,\nlong ago.",
    ask = "The stone is humming a lullaby…\fWill you make a wish?",
    after = "A silent stone.\nMay your wish come true.",
    rumor = "A star fell a thousand years ago,\nin the depths of METEOR FALLS.\fThey say it's about to wake up,\nand that it grants wishes!" },

  { species = "MEW", id = 151, level = 30, sprite = 229, event = true,
    map = "AQUA_HIDEOUT_B1F", x = 25, y = 17, facing = "down",
    rs = { icon = true, sprite = 86 },
    ruby = { map = "MAGMA_HIDEOUT_B1F", x = 35, y = 18,
      rumor = "TEAM MAGMA's old base in LILYCOVE\nis empty, but it isn't silent.\fPeople hear giggles coming from\nits laboratory!" },
    ask = "It tilts its head and looks at\nyou.\fIt wants to play! Will you?",
    rumor = "TEAM AQUA's old base in LILYCOVE\nis empty, but it isn't silent.\fPeople hear giggles coming from\nits laboratory!" },

  { species = "LUGIA", id = 249, level = 70, sprite = 237, event = true,
    need = { "ARTICUNO", "ZAPDOS", "MOLTRES" },
    map = "SEAFLOOR_CAVERN_ROOM9", x = 19, y = 42, facing = "down",
    rs = { icon = true, sprite = 86 },
    ruby = { rumor = "DIVERS hear a song from SEAFLOOR\nCAVERN, where GROUDON slept!" },
    ask = "The guardian of the sea opens its\neyes.\fDo you step forward?",
    lore = "There's an old tale about three\nbirds: ice, lightning and fire.\fWho has faced them all, it says,\nwill meet the guardian of the sea.",
    wake = "Far away, the sea let out a deep\nsong…\fIt came from the bottom of the\nocean.",
    rumor = "DIVERS hear a song from SEAFLOOR\nCAVERN, where KYOGRE slept!" },

  { species = "HO_OH", id = 250, level = 70, sprite = 238, event = true,
    need = { "RAIKOU", "ENTEI", "SUICUNE" },
    map = "MT_PYRE_SUMMIT", x = 23, y = 20, facing = "down",
    rs = { icon = true, sprite = 86 },
    ask = "Its feathers shine in seven\ncolors.\fDo you step forward?",
    lore = "In JOHTO they say three beasts\nrose again from the ashes.\fWho has faced them all, it says,\nwill meet the one who woke them.",
    wake = "A rainbow feather floated down\nin front of you…\fThe wind carried it away, toward\nMT. PYRE.",
    rumor = "There's a rainbow over the summit\nof MT. PYRE, day and night!" },

  { species = "DEOXYS", id = 410, level = 30, sprite = 232, event = true,
    flag = "FLAG_DEFEATED_RAYQUAZA",
    map = "SKY_PILLAR_TOP", x = 14, y = 7, facing = "down",
    rs = { icon = true, sprite = 86, flag = "FLAG_HIDE_RAYQUAZA" },
    ask = "It came from beyond the sky.\nIt is studying you.\fDo you step forward?",
    lore = "RAYQUAZA guards our sky from atop\nSKY PILLAR.\fIf someone ever got past it, who\nknows what would come down…",
    rumor = "A meteorite stopped in midair\nabove SKY PILLAR!\fNow that RAYQUAZA is gone, nobody\nkeeps it away…" },

  { species = "MEWTWO", id = 150, level = 70, icon = true, sprite = 86,
    need = { "MEW" },
    map = "VICTORY_ROAD_B2F", x = 21, y = 6, facing = "right",
    ask = "A voice speaks inside your head.\f“So it was you who met MEW.\nShow me your strength.”\fDo you accept?",
    lore = "In KANTO, someone made a copy of\nMEW and lost control of it.\fIf you ever met MEW, that copy\nmight come looking for you…",
    wake = "For a moment, you felt another\nmind watching you.\fIt was cold and immense, and it\nwaited beyond a waterfall…",
    rumor = "TRAINERS come back from VICTORY\nROAD with terrible headaches.\fThey all went up the waterfall, on\nthe lowest floor." },

  -- Where the other one was fought, and in the same way. The cave is shown as in
  -- the other version: a lake for KYOGRE (163), lava for GROUDON (313).
  { species = "KYOGRE", id = 404, level = 45, sprite = 197, only = "ruby",
    map = "CAVE_OF_ORIGIN_B4F", x = 9, y = 10, facing = "down",
    stage = { x = 9, y = 13, layout = 163 }, approach = { 8, 13, "right" },
    ask = "Its call echoes all around the\ncave.\fDo you step forward?",
    rumor = "GROUDON left the CAVE OF ORIGIN,\nbut the cave isn't empty.\fWhoever goes down there comes back\nsoaking wet, as if from a storm!" },

  { species = "GROUDON", id = 405, level = 45, sprite = 198, only = "sapphire",
    map = "CAVE_OF_ORIGIN_B4F", x = 9, y = 10, facing = "down",
    stage = { x = 9, y = 13, layout = 313 }, approach = { 8, 13, "right" },
    ask = "The ground trembles under its\nclaws.\fDo you step forward?",
    rumor = "KYOGRE left the CAVE OF ORIGIN,\nbut the cave isn't empty.\fWhoever goes down there comes back\nsunburned, as if from a desert!" },

  -- EMERALD has its own, at the BATTLE FRONTIER.
  { species = "SUDOWOODO", id = 185, level = 40, icon = true, sprite = 82, only = "rs",
    map = "BATTLE_TOWER_OUTSIDE", x = 18, y = 13, facing = "down",
    ask = "SUDOWOODO is holding its breath.\nIt wants to pass for a tree!\fGive it a little poke?",
    rumor = "There's a tree by the BATTLE TOWER\nthat wasn't there before.\fIt sways without any wind, and it\nhates the rain!" },
}
ADAPTED[#ADAPTED + 1] = LEGENDS

local legendBySpecies = {}
for _, legend in ipairs(LEGENDS) do
  legend.done = "mod:done_" .. legend.species:lower()
  legendBySpecies[legend.species] = legend
end

local function isOver(legend) return mod.world:getFlag(legend.done) == true end

local function isAwake(legend)
  if not mod.world:getFlag("FLAG_SYS_GAME_CLEAR") then return false end
  if legend.flag and not mod.world:getFlag(legend.flag) then return false end
  for _, species in ipairs(legend.need or {}) do
    if not isOver(legendBySpecies[species]) then return false end
  end
  return true
end

-- Runtime ids: legends in "liveLegends", BIRCH's aide in "liveAide".
local liveLegends, liveAide = {}, nil
local AIDE = { map = "LITTLEROOT_TOWN_PROFESSOR_BIRCHS_LAB", x = 3, y = 10, facing = "right", sprite = 46 }
local MOVEMENT = { up = 7, down = 8, left = 9, right = 10 } -- MOVEMENT_TYPE_FACE_*

local function spawn(mapId, what)
  local id, why = engine("objects").addRuntimeObject(mapId, {
    x = what.x, y = what.y, facing = what.facing, graphicsId = what.sprite,
    movementType = MOVEMENT[what.facing],
  }, mod.id)
  if not id then mod.log:error("%s: %s", tostring(mapId), tostring(why)) end
  return id
end

-- Party icons on the map. They borrow the slot of a doll that the game never
-- shows ("UNUSED_NATU_DOLL"); there is at most one of them on a map.
local ICON_SLOT = 76
local icon -- { sprite, id, object, clock }

local function iconSprite(species)
  local ok, art = pcall(engine("pokemon").icon, species)
  if not ok or not art or not art.image or not art.quads then return nil end
  return { graphicsId = ICON_SLOT, image = art.image, quads = art.quads, width = art.w,
    height = art.h, frameCount = art.frames, drawOffY = 2 }
end

local function objectOf(id)
  for _, object in pairs(engine("objects")._byId or {}) do
    if (object.publicId or object.id) == id then return object end
  end
end

local function animateIcon(dt)
  local loaded = engine("ow_sprites")._loaded
  if loaded and loaded[ICON_SLOT] ~= icon.sprite then loaded[ICON_SLOT] = icon.sprite end
  icon.object = icon.object or objectOf(icon.id)
  icon.clock = icon.clock + (tonumber(dt) or 0)
  if icon.object then
    icon.object.customFrame = math.floor(icon.clock / 0.25) % icon.sprite.frameCount
  end
end

mod.hooks:wrap("core.update", function(next, game, dt)
  if icon then animateIcon(dt) end
  return next(game, dt)
end)

-- The map's own script picks lake or lava right after "map.entered": ours has to
-- come later. Twice, in case that script takes a few frames; the screen is dark.
local repaint -- { layout, map, frame }

mod.hooks:wrap("core.update", function(next, game, dt)
  if repaint then
    repaint.frame = repaint.frame + 1
    if repaint.map ~= engine("map").current then
      repaint = nil
    elseif repaint.frame == 1 or repaint.frame == 12 then
      engine("scripting.ops_a").setMapLayout(repaint.layout)
      if repaint.frame == 12 then repaint = nil end
    end
  end
  return next(game, dt)
end)

local function refreshLegends()
  if not edition() then return end
  local mapId = engine("map").current
  local place = key(mapId)
  icon = nil
  for id, legend in pairs(liveLegends) do
    if key(legend.map) == place then
      engine("objects").removeRuntimeObject(id, mod.id)
      liveLegends[id] = nil
    end
  end
  for _, legend in ipairs(LEGENDS) do
    if key(legend.map) == place and isHere(legend)
      and (legend.object or (isAwake(legend) and not isOver(legend))) then
      local art = legend.icon and iconSprite(legend.id)
      -- Party icons look down and to the left; facing right mirrors them, for
      -- those who are reached from that side.
      local id = spawn(mapId, { x = legend.x, y = legend.y,
        facing = art and legend.facing == "right" and "right" or "down",
        sprite = art and ICON_SLOT or legend.sprite })
      if id then
        liveLegends[id] = legend
        if art then icon = { sprite = art, id = id, clock = 0 }; animateIcon(0) end
        if legend.stage then repaint = { layout = legend.stage.layout, map = mapId, frame = 0 } end
      end
    end
  end
  if place == key(AIDE.map) then
    if liveAide then engine("objects").removeRuntimeObject(liveAide, mod.id); liveAide = nil end
    if mod.world:getFlag("FLAG_SYS_GAME_CLEAR") then liveAide = spawn(mapId, AIDE) end
  end
end

mod.events:on("map.entered", refreshLegends)

local fighting -- the legend being examined, until its script is over

-- Outside of its events the game makes MEW and DEOXYS disobey for ever: the
-- mark it gives to its own event POKéMON is needed.
local function markEvent(legend)
  local session = engine("runtime").getSession()
  if not session then return end
  local function mark(mon)
    if type(mon) == "table" and tonumber(mon.species) == legend.id then mon.modernFatefulEncounter = true end
  end
  for _, mon in pairs(session.party or {}) do mark(mon) end
  for _, box in pairs((session.storage or {}).boxes or {}) do
    for _, mon in pairs(box.mons or {}) do mark(mon) end
  end
end

-- Caught or knocked out: gone for good. Run away or black out: still there.
-- (Gen 3 reports a capture as "catch", which check_battle_result never matches.)
mod.events:on("battle.ended", function(ev)
  local result = ev and ev.result
  if fighting and (result == "win" or result == "catch" or result == "caught") then
    mod.world:setFlag(fighting.done, true)
  end
end)

-- Scripts that start by themselves: the world may be busy, so they are offered
-- again until it accepts them, as long as they still make sense.
local waiting -- { rows, onDone, valid }

local function offerWaiting()
  if waiting.valid and not waiting.valid() then waiting = nil return end
  if mod.world:queueScript(waiting.rows, waiting.onDone and { onDone = waiting.onDone } or nil) then
    waiting = nil
  end
end

mod.hooks:wrap("core.update", function(next, game, dt)
  if waiting then offerWaiting() end
  return next(game, dt)
end)

mod.events:on("map.entered", function() waiting = nil end)

-- KYOGRE and GROUDON: from the middle of the cave to the shore, then the fight.
local function comeForward(legend, id)
  local function onShore()
    local player = engine("player")
    return liveLegends[id] == legend and player.cellX == legend.stage.x and player.cellY == legend.stage.y
  end
  mod.world:setFlag("mod:coming", false)
  waiting = { valid = onShore, rows = {
    { "ask", legend.ask },
    { "jump_if_false", "no" },
    { "set_flag", "mod:coming" },
    { "label", "no" },
    { "end" },
  }, onDone = function()
    if not mod.world:getFlag("mod:coming") then return end
    mod.world:setFlag("mod:coming", false)
    local weather, object = engine("weather"), objectOf(id)
    weather.setWeather(0)
    weather.doWeather()
    mod.world:setFlag("mod:arrived", object == nil)
    if object then
      engine("objects").startTrack(object.localId, {
        { kind = "sleep", frames = 40 },
        { kind = "step", dir = "down", frames = 32 },
        { kind = "sleep", frames = 24 },
        { kind = "step", dir = "down", frames = 32 },
      }, function() mod.world:setFlag("mod:arrived", true) end)
    end
    fighting = legend
    run({
      { "face_player_dir", "up" },
      { "wait_flag", "mod:arrived", 1200 }, -- not a fixed time: the game can be sped up
      { "play_cry", legend.id },
      { "wait", 40 },
      { "start_battle", "wild", legend.id, legend.level },
    }, function()
      fighting = nil
      if isOver(legend) then
        engine("objects").removeRuntimeObject(id, mod.id)
        liveLegends[id] = nil
      else
        refreshLegends() -- back to the middle
      end
    end)
  end }
  offerWaiting()
end

mod.events:on("world.stepped", function(ev)
  if fighting or not ev then return end
  local place = key(engine("map").current)
  for id, legend in pairs(liveLegends) do
    local stage = legend.stage
    if stage and key(legend.map) == place and ev.x == stage.x and ev.y == stage.y then
      return comeForward(legend, id)
    end
  end
end)

local function examine(legend, id)
  if isOver(legend) then return run({ { "show_text", legend.after } }) end
  if not isAwake(legend) then return run({ { "show_text", legend.hint } }) end
  local asleep = {}
  for _, other in ipairs(LEGENDS) do
    if other.wake and not isAwake(other) then asleep[#asleep + 1] = other end
  end
  fighting = legend
  run({
    { "ask", legend.ask },
    { "jump_if_false", "no" },
    { "play_cry", legend.id },
    { "start_battle", "wild", legend.id, legend.level },
    { "label", "no" },
    { "end" },
  }, function()
    fighting = nil
    if not isOver(legend) then return end
    if legend.event then markEvent(legend) end
    if not legend.object then
      engine("objects").removeRuntimeObject(id, mod.id)
      liveLegends[id] = nil
      icon = nil
    end
    for _, other in ipairs(asleep) do
      if isAwake(other) then return run({ { "show_text", other.wake } }) end
    end
  end)
end

---------------------------------------------------------------------------
-- BIRCH's aide: a scholar to ask about whatever is still out there. The
-- topics never say who is behind them.
---------------------------------------------------------------------------
local TOPICS = {
  { "THREE BIRDS", { "ICE", "ARTICUNO" }, { "LIGHTNING", "ZAPDOS" }, { "FIRE", "MOLTRES" } },
  { "THREE BEASTS", { "THUNDER", "RAIKOU" }, { "VOLCANO", "ENTEI" }, { "CLEAR WATER", "SUICUNE" } },
  { "MYTHS", { "TIME", "CELEBI" }, { "WISHES", "JIRACHI" }, { "LAUGHTER", "MEW" } },
  { "OLD LEGENDS", { "THE SEA", "LUGIA" }, { "THE RAINBOW", "HO_OH" }, { "THE SKY", "DEOXYS" },
    { "THE COPY", "MEWTWO" }, { "THE DEEP", "KYOGRE", only = "ruby" },
    { "THE EARTH", "GROUDON", only = "sapphire" } },
  { "OTHER NEWS", { "ROUTE 118", "SNORLAX" }, { "MY FATHER", "EON TICKET" }, { "DAY CARE", "TOGEPI" },
    { "DEVON CORP.", "UP-GRADE" }, { "SLATEPORT", "DEEP SEA" }, { "ROUTE 114", "OMANYTE", "AERODACTYL" },
    { "BATTLE TOWER", "SUDOWOODO", only = "rs" },
    -- Nothing of ours here, but nobody in the game tells about it.
    { "BATTLE FRONTIER", only = "emerald",
      text = "At the BATTLE FRONTIER a strange\ntree is blocking a path.\fWater it with a WAILMER PAIL, and\nyou'll see how strange it is!\fPast it, over the water, there's a\ncave covered in fresh paintings…" } },
}

local singleBySpecies = {}
for _, gift in ipairs(SINGLES) do singleBySpecies[gift.species] = gift end

local function answer(topic)
  if topic.text then return topic.text end
  local legend = legendBySpecies[topic[2]]
  if legend then
    if isOver(legend) then return "You've already solved that one!\nIt's all here in my notes." end
    return isAwake(legend) and legend.rumor or legend.lore
  end
  -- topic[3]: the last of several gifts from the same person
  if mod.world:getFlag(singleBySpecies[topic[3] or topic[2]].flag) then
    return "You've already been there!\nIt's all here in my notes."
  end
  return singleBySpecies[topic[2]].rumor
end

local function pickFrom(labels, onPick)
  require("src.ui.game3.choice").multi(labels, 0, function(index)
    onPick(index ~= 127 and index + 1 or #labels) -- B is the last entry
  end, { left = 1, top = 1 })
end

local askAide

local function askTopic(group)
  local labels, topics = {}, {}
  for i = 2, #group do
    if isHere(group[i]) then
      topics[#topics + 1] = group[i]
      labels[#topics] = group[i][1]
    end
  end
  labels[#labels + 1] = "BACK"
  pickFrom(labels, function(at)
    if at == #labels then return askAide() end
    run({ { "show_text", answer(topics[at]) } }, function() askTopic(group) end)
  end)
end

askAide = function()
  local labels = {}
  for i, group in ipairs(TOPICS) do labels[i] = group[1] end
  labels[#labels + 1] = "BYE"
  pickFrom(labels, function(at)
    if at == #labels then
      return run({ { "show_text", "Come back anytime. I'll be here\nwith my notes!" } })
    end
    askTopic(TOPICS[at])
  end)
end

local function meetAide()
  local rows = {}
  if not mod.world:getFlag("mod:met_aide") then
    rows[1] = { "show_text", "The new CHAMPION! I'm a scholar,\nand I'm helping PROF. BIRCH.\fPOKéMON never seen in HOENN are\nshowing up all over the region!\fI've filled whole notebooks with\nreports and old tales." }
    rows[2] = { "set_flag", "mod:met_aide" }
  end
  rows[#rows + 1] = { "show_text", "What would you like to know\nabout?" }
  run(rows, askAide)
end

---------------------------------------------------------------------------
-- RUBY and SAPPHIRE never hand over the NATIONAL DEX: it takes a trade with
-- another game. Here PROF. BIRCH does it after the League, as in EMERALD.
---------------------------------------------------------------------------
local BIRCH = 2 -- his local id in the lab

local function needsNational()
  local version = edition()
  if not version or version == "emerald" then return false end
  return mod.world:getFlag("FLAG_SYS_GAME_CLEAR") == true
    and not engine("dex").nationalEnabled(engine("runtime").getSession())
end

mod.events:on("map.entered", function()
  if not needsNational() then return end
  engine("rse.init").setVar("VAR_BIRCH_STATE", 0) -- he waits in the lab, not on the road
  if key(engine("map").current) == "LITTLEROOTTOWN" and not mod.world:getFlag("mod:birch_called") then
    waiting = { rows = {
      { "show_text", "You got a message from\nPROF. BIRCH!\f“CHAMPION! Come and see me in my\nLAB, and bring your POKéDEX!”" },
      { "set_flag", "mod:birch_called" },
    } }
  end
end)

local function giveNational()
  run({
    { "show_text", "PROF. BIRCH: There's our new\nCHAMPION! I've been waiting!\fPOKéMON I have never seen here\nare showing up all over HOENN.\fYour POKéDEX has no pages for\nthem. Let me see it for a moment…" },
  }, function()
    engine("dex").enableNational(engine("runtime").getSession())
    run({
      { "show_text", "The POKéDEX was upgraded to the\nNATIONAL DEX!" },
      { "show_text", "PROF. BIRCH: There! Now it has room\nfor every POKéMON in the world.\fMy scholar friend here collects\nstrange stories. Ask him!\fOh, how I envy you! Go and meet\nthem all, and tell me about it!" },
    })
  end)
end

mod.hooks:wrap("world.talk", function(next, game, target)
  local id = target and (target.publicId or target.id)
  if target and not target.runtime and target.localId == BIRCH
    and key(engine("map").current) == key(AIDE.map) and needsNational() then
    engine("objects").facePlayer(target.localId, game)
    giveNational()
    return true
  end
  if id and liveLegends[id] then
    examine(liveLegends[id], id)
    return true
  end
  if id and id == liveAide then
    engine("objects").facePlayer(target.localId, game)
    meetAide()
    return true
  end
  local gift = target and (id and live[id] or nativeGift(target))
  if not gift then return next(game, target) end
  engine("objects").facePlayer(target.localId, game)
  offer(gift, target)
  return true
end)

---------------------------------------------------------------------------
-- Wild POKéMON: { slot, species id [, lowest level, highest level] }.
-- The game's own table is edited before it picks, so odds, levels and rates
-- stay its own. Every slot taken belongs to a species that keeps others.
---------------------------------------------------------------------------
-- DITTO, next to the DAY CARE as in JOHTO, so that EGGS don't have to wait for
-- the League. And HOENN's own species missing from this version, in the places
-- and at the odds of RUBY and SAPPHIRE (a few points off where slots are short).
local HOENN = {
  ROUTE102 = { { 11, 311, 3, 3 } },                                      -- Surskit
  ROUTE114 = { { 4, 380 }, { 6, 380 }, { 11, 311, 15, 15 } },            -- Zangoose, Surskit
  ROUTE117 = { { 2, 363 }, { 3, 363 }, { 10, 132 }, { 12, 311, 13, 13 } }, -- Roselia, Ditto, Surskit
  ROUTE120 = { { 8, 311, 25, 25 } },                                     -- Surskit
  MT_PYRE_EXTERIOR = { { 2, 356 }, { 4, 356 } },                         -- Meditite
  METEOR_FALLS_1F_1R = { { 4, 348 }, { 5, 348 } },                       -- Lunatone
  METEOR_FALLS_1F_2R = { { 2, 348 }, { 3, 348 }, { 7, 348 } },           -- Lunatone
  METEOR_FALLS_B1F_1R = { { 2, 348 }, { 3, 348 }, { 7, 348 } },          -- Lunatone
  METEOR_FALLS_B1F_2R = { { 2, 348 }, { 9, 348 } },                      -- Lunatone
  VICTORY_ROAD_B1F = { { 4, 357 }, { 7, 356, 38, 38 } },                 -- Medicham, Meditite
  VICTORY_ROAD_B2F = { { 4, 357 }, { 7, 357 } },                         -- Medicham
  SKY_PILLAR_1F = { { 4, 362, 38, 38 }, { 8, 362, 38, 38 } },            -- Dusclops
  SKY_PILLAR_3F = { { 4, 362, 38, 38 }, { 8, 362, 38, 38 } },            -- Dusclops
  SKY_PILLAR_5F = { { 4, 362, 38, 38 }, { 8, 362, 38, 38 } },            -- Dusclops
}
-- Everybody else: after the League, or from the start with the option.
local FOREIGN = {
  ROUTE101 = { { 3, 16 }, { 5, 161 } },                                  -- Pidgey, Sentret
  ROUTE102 = { { 3, 187 } },                                             -- Hoppip
  ROUTE103 = { { 3, 19 } },                                              -- Rattata
  ROUTE104 = { { 3, 21 } },                                              -- Spearow
  PETALBURG_WOODS = { { 4, 10 }, { 7, 13 }, { 8, 46 } },                 -- Caterpie, Weedle, Paras
  RUSTURF_TUNNEL = { { 9, 206 } },                                       -- Dunsparce
  GRANITE_CAVE_1F = { { 3, 104 } },                                      -- Cubone
  GRANITE_CAVE_B2F = { { 3, 95 } },                                      -- Onix
  ROUTE116 = { { 3, 52 } },                                              -- Meowth
  ROUTE112 = { { 4, 56 }, { 9, 58 } },                                   -- Mankey, Growlithe
  ROUTE113 = { { 4, 96 } },                                              -- Drowzee
  ROUTE114 = { { 5, 23 } },                                              -- Ekans
  ROUTE111 = { { 3, 50 } },                                              -- Diglett
  ROUTE117 = { { 4, 29 } },                                              -- Nidoran F
  ROUTE118 = { { 9, 83 } },                                              -- Farfetchd
  ROUTE119 = { { 3, 69 }, { 7, 123 } },                                  -- Bellsprout, Scyther
  ROUTE120 = { { 7, 193 }, { 6, 114 } },                                 -- Yanma, Tangela
  ROUTE121 = { { 4, 48 }, { 7, 198 } },                                  -- Venonat, Murkrow
  ROUTE123 = { { 7, 122 } },                                             -- Mr Mime
  MT_PYRE_1F = { { 3, 92 } },                                            -- Gastly
  MT_PYRE_2F = { { 3, 92 } },                                            -- Gastly
  MT_PYRE_3F = { { 3, 92 } },                                            -- Gastly
  MT_PYRE_4F = { { 3, 92 } },                                            -- Gastly
  MT_PYRE_5F = { { 3, 92 } },                                            -- Gastly
  MT_PYRE_6F = { { 3, 92 } },                                            -- Gastly
  MT_PYRE_SUMMIT = { { 7, 200 } },                                       -- Misdreavus
  METEOR_FALLS_1F_1R = { { 9, 35 } },                                    -- Clefairy
  JAGGED_PASS = { { 4, 77 } },                                           -- Ponyta
  FIERY_PATH = { { 9, 126 } },                                           -- Magmar
  NEW_MAUVILLE_INSIDE = { { 9, 125 }, { 10, 137 } },                     -- Electabuzz, Porygon
  SHOAL_CAVE_LOW_TIDE_LOWER_ROOM = { { 4, 220 } },                       -- Swinub
  SHOAL_CAVE_LOW_TIDE_ENTRANCE_ROOM = { { 10, 225 } },                   -- Delibird
  SHOAL_CAVE_LOW_TIDE_ICE_ROOM = { { 8, 215 }, { 9, 124 } },             -- Sneasel, Jynx
  CAVE_OF_ORIGIN_1F = { { 3, 201 } },                                    -- Unown
  VICTORY_ROAD_1F = { { 7, 246 } },                                      -- Larvitar
  VICTORY_ROAD_B1F = { { 8, 246 } },                                     -- Larvitar
  VICTORY_ROAD_B2F = { { 8, 246 } },                                     -- Larvitar
  SAFARI_ZONE_SOUTH = { { 3, 102 }, { 12, 113 } },                       -- Exeggcute, Chansey
  SAFARI_ZONE_SOUTHWEST = { { 3, 102 }, { 10, 108 } },                   -- Exeggcute, Lickitung
  SAFARI_ZONE_NORTH = { { 8, 115 }, { 11, 113 } },                       -- Kangaskhan, Chansey
  SAFARI_ZONE_NORTHWEST = { { 8, 128 } },                                -- Tauros
  ROUTE110 = { { 4, 32 } },                                              -- Nidoran M
}

-- The same for Surf (5 slots: 60, 30, 5, 4, 1%) and for the rods (10 slots:
-- 1-2 Old, 3-5 Good, 6-10 Super: 40, 40, 15, 4, 1%).
local HOENN_SURF = {
  ROUTE102 = { { 4, 311, 20, 30 } },                                     -- Surskit
  ROUTE111 = { { 4, 311, 20, 30 } },                                     -- Surskit
  ROUTE114 = { { 4, 311, 20, 30 } },                                     -- Surskit
  ROUTE117 = { { 4, 311, 20, 30 } },                                     -- Surskit
  ROUTE120 = { { 4, 311, 20, 30 } },                                     -- Surskit
  METEOR_FALLS_1F_1R = { { 4, 348 }, { 5, 348 } },                       -- Lunatone
  METEOR_FALLS_1F_2R = { { 4, 348 }, { 5, 348 } },                       -- Lunatone
  METEOR_FALLS_B1F_1R = { { 4, 348 }, { 5, 348 } },                      -- Lunatone
  METEOR_FALLS_B1F_2R = { { 4, 348 }, { 5, 348 } },                      -- Lunatone
}
local FOREIGN_SURF = {
  ROUTE117 = { { 2, 60 } },                                              -- Poliwag
  ROUTE105 = { { 3, 98 } },                                              -- Krabby
  ROUTE109 = { { 3, 79 } },                                              -- Slowpoke
  ROUTE125 = { { 3, 90 } },                                              -- Shellder
  ROUTE129 = { { 3, 226 } },                                             -- Mantine
  ROUTE132 = { { 3, 211 } },                                             -- Qwilfish
  SOOTOPOLIS_CITY = { { 3, 147 } },                                      -- Dratini
  SHOAL_CAVE_LOW_TIDE_ENTRANCE_ROOM = { { 3, 86 } },                     -- Seel
  SHOAL_CAVE_LOW_TIDE_INNER_ROOM = { { 3, 86 } },                        -- Seel
}
local FOREIGN_FISHING = {
  ROUTE105 = { { 8, 98 } },                                              -- Krabby
  ROUTE109 = { { 8, 79 } },                                              -- Slowpoke
  ROUTE125 = { { 8, 90 } },                                              -- Shellder
  SOOTOPOLIS_CITY = { { 9, 147 } },                                      -- Dratini
  SHOAL_CAVE_LOW_TIDE_ENTRANCE_ROOM = { { 8, 86 } },                     -- Seel
  SHOAL_CAVE_LOW_TIDE_INNER_ROOM = { { 8, 86 } },                        -- Seel
}

-- RUBY and SAPPHIRE: whoever lives only in the other one shares the places of
-- its counterpart, from the start. The slots are the same in both.
local function counterparts(nut, bigNut, cave, stone, rival, ghost)
  local origin, pillar = { { 5, cave } }, { { 4, cave }, { 7, ghost } }
  return {
    ROUTE102 = { { 6, nut } },
    ROUTE117 = { { 10, 132 } }, -- Ditto
    ROUTE114 = { { 8, bigNut }, { 9, rival }, { 10, rival }, { 11, rival } },
    GRANITE_CAVE_B1F = { { 10, cave }, { 12, cave } },
    GRANITE_CAVE_B2F = { { 8, cave }, { 10, cave }, { 12, cave } },
    METEOR_FALLS_1F_1R = { { 7, stone }, { 8, stone } },
    METEOR_FALLS_1F_2R = { { 5, stone }, { 8, stone } },
    METEOR_FALLS_B1F_1R = { { 5, stone }, { 8, stone } },
    METEOR_FALLS_B1F_2R = { { 6, stone } },
    CAVE_OF_ORIGIN_1F = origin, CAVE_OF_ORIGIN_B1F = origin,
    CAVE_OF_ORIGIN_B2F = origin, CAVE_OF_ORIGIN_B3F = origin,
    VICTORY_ROAD_B2F = { { 6, cave } },
    SKY_PILLAR_1F = pillar, SKY_PILLAR_3F = pillar, SKY_PILLAR_5F = pillar,
  }
end

local function counterpartsSurf(stone)
  local pond = { { 4, stone }, { 5, stone } }
  return { METEOR_FALLS_1F_1R = pond, METEOR_FALLS_1F_2R = pond,
    METEOR_FALLS_B1F_1R = pond, METEOR_FALLS_B1F_2R = pond }
end

-- The same foreign species as above, but for these places. The JOHTO POKéMON
-- of EMERALD's bigger SAFARI ZONE live in the four areas there are here.
local function but(list, changes)
  local copy = {}
  for zone, slots in pairs(list) do copy[zone] = slots end
  for zone, slots in pairs(changes) do copy[zone] = slots or nil end
  return copy
end

local FOREIGN_RS = but(FOREIGN, {
  SAFARI_ZONE_SOUTH = false, SAFARI_ZONE_NORTH = false,
  SAFARI_ZONE_SOUTHEAST = { { 2, 179 }, { 4, 102 }, { 7, 209 }, { 10, 234 }, { 12, 113 } }, -- Mareep, Exeggcute, Snubbull, Stantler, Chansey
  SAFARI_ZONE_SOUTHWEST = { { 2, 191 }, { 4, 167 }, { 5, 163 }, { 7, 207 }, { 10, 108 } },  -- Sunkern, Spinarak, Hoothoot, Gligar, Lickitung
  SAFARI_ZONE_NORTHEAST = { { 4, 216 }, { 6, 190 }, { 7, 204 }, { 8, 115 }, { 11, 113 } },  -- Teddiursa, Aipom, Pineco, Kangaskhan, Chansey
  SAFARI_ZONE_NORTHWEST = { { 3, 228 }, { 4, 165 }, { 7, 241 }, { 8, 128 } },               -- Houndour, Ledyba, Miltank, Tauros
  ROUTE116 = { { 4, 52 } },                                              -- Meowth
  ROUTE117 = { { 3, 29 } },                                              -- Nidoran F
  ROUTE120 = { { 3, 114 }, { 7, 193 } },                                 -- Tangela, Yanma
  ROUTE121 = { { 4, 48 }, { 7, 198 }, { 9, 235 } },                      -- Venonat, Murkrow, Smeargle
})
local FOREIGN_SURF_RS = but(FOREIGN_SURF, { SAFARI_ZONE_SOUTHWEST = { { 2, 194 } } })               -- Wooper
local FOREIGN_FISHING_RS = but(FOREIGN_FISHING, { SAFARI_ZONE_SOUTHWEST = { { 5, 223 }, { 8, 223 } } }) -- Remoraid
local FOREIGN_ROCKS_RS = { SAFARI_ZONE_NORTHEAST = { { 2, 213 } } }                                 -- Shuckle

local function terrains(hoenn, hoennSurf, foreign, foreignSurf, foreignFishing, foreignRocks)
  return {
    { area = "land", size = 12, hoenn = hoenn, foreign = foreign },
    { area = "water", size = 5, hoenn = hoennSurf, foreign = foreignSurf },
    { area = "fishing", size = 10, hoenn = {}, foreign = foreignFishing },
    { area = "rocks", size = 5, hoenn = {}, foreign = foreignRocks },
  }
end

local TERRAINS = {
  emerald = terrains(HOENN, HOENN_SURF, FOREIGN, FOREIGN_SURF, FOREIGN_FISHING, {}),
  -- Lotad, Lombre, Sableye, Lunatone, Seviper, Banette
  ruby = terrains(counterparts(295, 296, 322, 348, 379, 378), counterpartsSurf(348),
    FOREIGN_RS, FOREIGN_SURF_RS, FOREIGN_FISHING_RS, FOREIGN_ROCKS_RS),
  -- Seedot, Nuzleaf, Mawile, Solrock, Zangoose, Dusclops
  sapphire = terrains(counterparts(298, 299, 355, 349, 380, 362), counterpartsSurf(349),
    FOREIGN_RS, FOREIGN_SURF_RS, FOREIGN_FISHING_RS, FOREIGN_ROCKS_RS),
}

mod.options:define({
  { key = "foreign", type = "choice", label = "FOREIGN POKéMON",
    choices = { { "AFTER LEAGUE", "league" }, { "FROM START", "start" } },
    default = "league" },
})

local function fromStart() return mod.options:get("foreign") == "start" end

local vanilla = setmetatable({}, { __mode = "k" }) -- slot list -> { [slot] = original }

local function writeSlots(slots, size, list, on)
  if type(slots) ~= "table" or #slots ~= size then return end
  local saved = vanilla[slots]
  if not saved then saved = {}; vanilla[slots] = saved end
  for _, entry in ipairs(list or {}) do
    local index = entry[1]
    local slot = slots[index]
    if not saved[index] then
      saved[index] = { slot.species, slot.minLevel, slot.maxLevel }
    end
    local original = saved[index]
    slot.species = on and entry[2] or original[1]
    slot.minLevel = on and entry[3] or original[2]
    slot.maxLevel = on and entry[4] or original[3]
  end
end

local function updateWild()
  local places = TERRAINS[edition() or ""]
  if not places then return end
  local Encounters = engine("encounters")
  Encounters.ensureLoaded()
  local foreign = fromStart() or mod.world:getFlag("FLAG_SYS_GAME_CLEAR") == true
  local byKey = {}
  for _, terrain in ipairs(places) do
    for zone in pairs(terrain.hoenn) do byKey[key(zone)] = zone end
    for zone in pairs(terrain.foreign) do byKey[key(zone)] = zone end
  end
  -- The same map can be listed under several names and as "group:number".
  local numbers = {}
  for name, area in pairs(Encounters._tables) do
    local zone = byKey[key(name)]
    if zone and area.mapGroup then numbers[area.mapGroup .. ":" .. area.mapNum] = zone end
  end
  for name, area in pairs(Encounters._tables) do
    local zone = byKey[key(name)] or numbers[name]
    for _, terrain in ipairs(zone and places or {}) do
      local found = area[terrain.area] or (terrain.area == "land" and area.grass)
      if found then
        writeSlots(found.slots, terrain.size, terrain.hoenn[zone], true)
        writeSlots(found.slots, terrain.size, terrain.foreign[zone], foreign)
      end
    end
  end
end

-- FROM START leaves the POKéDEX alone: foreign catches are recorded, and show
-- up once BIRCH hands over the NATIONAL DEX after the League.
mod.events:on("map.entered", updateWild)
mod.events:on("mod.options_changed", function(ev)
  if ev.mod == mod.id and engine("runtime").getSession() then updateWild() end
end)

-- Used by the private test mod.
mod.exports.starters = GIFTS
mod.exports.singles = SINGLES
mod.exports.legends = LEGENDS
mod.exports.aide = AIDE
mod.exports.isHere = isHere
mod.exports.refresh = function() refresh(); refreshLegends() end
mod.exports.updateWorld = updateWild
mod.exports.script = giftScript
mod.exports.forget = function()
  for _, legend in ipairs(LEGENDS) do mod.world:setFlag(legend.done, false) end
  mod.world:setFlag("mod:met_aide", false)
  mod.world:setFlag("mod:birch_called", false)
  for _, gift in ipairs(ALL) do
    mod.world:setFlag(gift.flag, false)
    for _, item in ipairs(gift.items or {}) do mod.world:setFlag("mod:item_" .. item[2], false) end
  end
end
