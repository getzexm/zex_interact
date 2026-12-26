-- What to press, at the bottom right of the screen.
--
--   exports.zex_interact:ShowPrompt(38, 'Open the garage')      one choice
--   exports.zex_interact:ShowPrompt({ { key = 38, text = 'Open the garage' },  several, one card each
--                                   { key = 23, text = 'Lock it' } })
--   exports.zex_interact:ShowPrompt({ key = 38, text = 'Search', hold = 2000, done = function() … end })
--   exports.zex_interact:HidePrompt()
--
-- key: a control number of FiveM (the real key of the player is shown), or the name of a key: 'E'.
-- vehicle = true: also shown in a vehicle. Without it, a card waits until the player is on foot.
-- film = true: also shown while a script hides the whole display (DisplayHud(false)), like a film. Without it, a card waits for the end.
-- hold: milliseconds to keep it down; a ring fills around the key, then done() is called. It needs a control number.
-- Showing again changes it; the same text again costs nothing. Each resource has its own, and it goes
-- away when the resource stops. The help texts of FiveM scripts come here too.
-- While this runs, the game no longer shows its own prompts, nor does what they offered (tills, cameras, alarms), even with
-- 6m_interactions_jeu 1. Doors and getting in a vehicle stay with the game. Given back by itself when this stops.
if SixM and SixM.TakeInteractions then SixM.TakeInteractions(true) end

local HELP = 'sixm:help'         -- a help text of the game, next to the resources
local shown, order = {}, {}      -- resource → its cards; the first to ask is on top
local drawn = ''
local watching = false
local ready = false              -- the page is there
local driving = false            -- in a vehicle: only the cards that asked for it
local scene = false              -- a script hides the whole display (DisplayHud(false)), like a film: only the cards that asked for it

local server = GetConvar('zex_language', '')   -- zexframework: one language for all its scripts
local style = { accent = Config.Accent, lang = server ~= '' and server or Config.Language }
if type(style.accent) ~= 'string' or not style.accent:match('^#%x%x%x%x%x%x$') then
  print(("^3zex_interact: config.lua: Accent = '%s' is not a colour like '#cf1236'.^7"):format(tostring(style.accent)))
  style.accent = '#cf1236'
end

local function keyName(key)
  if type(key) ~= 'number' then return key and tostring(key) or nil end
  return (tostring(GetControlInstructionalButton(0, key, true)):gsub('^t_', ''))
end

local function visible(c) return (c.film or not scene) and (c.vehicle or not driving) end

local function draw()
  if not ready then return end
  local cards, same = {}, {}
  for _, who in ipairs(order) do
    for i, c in ipairs(shown[who]) do
      c.id = who .. ':' .. i
      if visible(c) then
        cards[#cards + 1] = { id = c.id, key = c.name, text = c.text, keys = c.keys, hold = c.hold and true or nil }
        same[#same + 1] = table.concat({ c.id, c.name or '', c.text, c.hold or '' }, '\1')
      end
    end
  end
  local now = table.concat(same, '\2')
  if now == drawn then return end
  drawn = now
  SendNUIMessage({ action = 'prompt', cards = cards })
end

-- While a card is there: the page follows the minimap (same bottom line, same margin), and the player may get in a vehicle.
local function look()
  local now, film = GetVehiclePedIsIn(PlayerPedId(), false) ~= 0, IsHudHidden() and true or false
  if now ~= driving or film ~= scene then driving, scene = now, film return true end
end
local following = false
local function follow()
  if following then return end
  following = true
  CreateThread(function()
    while #order > 0 do
      local map = ready and MinimapPlace()
      if map then SendNUIMessage(map) end
      if look() then draw() end
      Wait(250)
    end
    following = false
  end)
end

-- Something else in the corner, like zex_speedo: the prompts go above it. height: in hundredths of the height of the screen,
-- 0 when it is gone. who: a name, if several scripts do it; the highest counts.
local lifts, lifted = {}, 0
AddEventHandler('zex_interact:lift', function(height, who)
  lifts[tostring(who)] = math.max(0, math.min(80, tonumber(height) or 0))
  local most = 0
  for _, h in pairs(lifts) do most = math.max(most, h) end
  if most == lifted then return end
  lifted = most
  if ready then SendNUIMessage({ action = 'carte', pousse = lifted }) end
end)

-- A key to hold is read at each image, only while its card is there.
local function watch()
  if watching then return end
  watching = true
  CreateThread(function()
    while true do
      local any = false
      for _, who in ipairs(order) do
        for _, c in ipairs(shown[who] or {}) do
          if c.hold then
            any = true
            local down = visible(c) and not IsNuiFocused() and (IsControlPressed(0, c.key) or IsDisabledControlPressed(0, c.key))
            if not down then
              if c.since then SendNUIMessage({ action = 'hold', id = c.id }) end
              c.since, c.over = nil, nil
            elseif not c.since then
              c.since = GetGameTimer()
              SendNUIMessage({ action = 'hold', id = c.id, ms = c.hold })
            elseif not c.over and GetGameTimer() - c.since >= c.hold then
              c.over = true   -- once per press
              if c.done then CreateThread(c.done) end
            end
          end
        end
      end
      if not any then break end
      Wait(0)
    end
    watching = false
  end)
end

local function set(who, cards)
  if not cards or #cards == 0 then
    if not shown[who] then return end
    shown[who] = nil
    for i, name in ipairs(order) do if name == who then table.remove(order, i) break end end
  else
    if not shown[who] then order[#order + 1] = who end
    for i, c in ipairs(cards) do   -- the same card again: a key already held goes on
      local old = shown[who] and shown[who][i]
      if old and old.key == c.key and old.hold == c.hold then c.since, c.over = old.since, old.over end
    end
    shown[who] = cards
    for _, c in ipairs(cards) do if c.hold then watch() break end end
    if not following then look() end
    follow()
  end
  draw()
end

local function show(who, key, text)
  local list = type(key) == 'table' and (key[1] and key or { key }) or { { key = key, text = text } }
  local cards = {}
  for i, c in ipairs(list) do
    if type(c) ~= 'table' or c.text == nil then error('ShowPrompt: { key = 38, text = \'Open the garage\' }', 3) end
    local hold = tonumber(c.hold)
    if hold and type(c.key) ~= 'number' then error('ShowPrompt: hold needs a control number, like key = 38', 3) end
    cards[i] = { key = c.key, name = keyName(c.key), text = tostring(c.text), hold = hold, done = c.done, vehicle = c.vehicle == true, film = c.film == true }
  end
  set(who, cards)
  return true
end

local function caller() return GetInvokingResource() or GetCurrentResourceName() end
exports('ShowPrompt', function(key, text) return show(caller(), key, text) end)
exports('HidePrompt', function() set(caller()) end)
-- For a framework that shows them for other resources: who is the resource the prompt belongs to.
exports('ShowPromptFor', function(who, key, text) return show(tostring(who), key, text) end)
exports('HidePromptFor', function(who) set(tostring(who)) end)

AddEventHandler('onClientResourceStop', function(resource) set(resource) end)

-- The colour and the language. zexframework gives its own.
local function sendStyle()
  if ready then SendNUIMessage({ action = 'settings', accent = style.accent, lang = style.lang }) end
end
AddEventHandler('zex_interact:style', function(s)
  if type(s) ~= 'table' then return end
  local accent = type(s.accent) == 'string' and s.accent:match('^#%x%x%x%x%x%x$') or style.accent
  local lang = type(s.lang) == 'string' and s.lang or style.lang
  if accent == style.accent and lang == style.lang then return end
  style.accent, style.lang = accent, lang
  sendStyle()
end)
RegisterNUICallback('ready', function(_, answer)
  answer({})
  ready, drawn = true, ''
  MinimapPlace(true)   -- a page that has just loaded knows no place yet
  if lifted > 0 then SendNUIMessage({ action = 'carte', pousse = lifted }) end
  TriggerEvent('zex_interact:ready')
  sendStyle()
  draw()
end)

-- The help texts of FiveM scripts, also in a vehicle: the script asks for them at each moment. Sent by ZexM only when they change. Nobody cancels: ZexM draws them.
AddEventHandler('sixm:help', function(text, keys)
  if not text then return set(HELP) end
  if not ready or Config.HelpTexts == false then return end
  local names = {}
  for _, k in ipairs(keys or {}) do names[k.code] = k.key end
  set(HELP, { { text = tostring(text), keys = names, vehicle = true } })
  CancelEvent()
end)
