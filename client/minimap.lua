-- The place of the minimap, for everything drawn next to it. The same file in every resource.
--
--   local map = MinimapPlace()     the four edges, when they changed since the last call; else nil
--   SendNUIMessage(map)            pose.js moves the page
--
-- g, d, b, h: its left, right, bottom and top edges, in hundredths of the height of the screen; b and h from the bottom.
-- One rule for every screen: the place is the one of the minimap ON FOOT, and it stays there. In a vehicle the game draws the
-- minimap lower; it can also hide it, on the ground or behind a camera. Nothing of ours moves then: nil, the page keeps the last place.
local EMPTY = { left = .069, top = .446, right = .28, bottom = .08 }   -- the empty edges of the box of the game, around the map
local last, tell   -- tell: the page has just loaded, give it the last place again

-- A recent ZexM gives the four edges, on foot and in a vehicle, and says when they change: read once, then nothing is asked.
-- Hidden: shown is false, and the edges stay the last ones.
local edgesNow
local function keep(shown, left, right, bottom, top) edgesNow = top and { shown, left, right, bottom, top } or nil end
AddEventHandler('sixm:minimapChanged', keep)

-- It moves by a hair when it turns: we do not follow.
local function moved(now)
  if last and math.max(math.abs(now.g - last.g), math.abs(now.d - last.d), math.abs(now.b - last.b), math.abs(now.h - last.h)) < .3 then return end
  last = now
  tell = nil
  return now
end

-- ZexM gives the edges of the vehicle for a moment after the player gets out, and the pause menu can move the map: they are only read once that moment is over.
local CALM = 400   -- milliseconds
local GAP = 1500   -- not looked for longer than that: the player may have been in a vehicle since, the moment starts again
local onFoot, looked
local function calm()
  local now = GetGameTimer()
  if looked and now - looked > GAP then onFoot = nil end
  looked = now
  if GetVehiclePedIsIn(PlayerPedId(), false) ~= 0 or IsPauseMenuActive() then onFoot = nil return false end
  onFoot = onFoot or now
  return now - onFoot >= CALM
end

-- again: the next call gives the place even if it did not change. edges: other empty edges than EMPTY, only for an older ZexM.
function MinimapPlace(again, edges)
  if again then tell = true return end
  if tell and last then tell = nil return last end
  if not calm() then return end
  if SixM and SixM.GetMinimapEdges then
    if not edgesNow then keep(SixM.GetMinimapEdges()) end
    local e = edgesNow
    return e and e[1] and moved({ action = 'carte', g = e[2], d = e[3], b = e[4], h = e[5] }) or nil
  end
  if not SixM or not SixM.GetMinimapRect then return end
  local x, y, w, h = SixM.GetMinimapRect()
  if not h or w <= 0 or h <= 0 or x < -0.01 or y <= 0 or x + w > 1.01 or y + h > 1.01 then return end
  if x < 0.005 and y + h > 0.995 then   -- the whole box, up to the corner of the screen: only the map
    local right, bottom = edges and edges.right or EMPTY.right, edges and edges.bottom or EMPTY.bottom
    x, y, w, h = x + w * EMPTY.left, y + h * EMPTY.top, w * (1 - EMPTY.left - right), h * (1 - EMPTY.top - bottom)
  end
  local across, high = GetActiveScreenResolution()
  local wide = (high or 0) > 0 and across / high * 100 or 16 / 9 * 100
  return moved({ action = 'carte', g = x * wide, d = (x + w) * wide, b = (1 - y - h) * 100, h = (1 - y) * 100 })
end

-- For a page that does not look all the time, like a notification: looks until the place is sure, and as long as it is on the screen.
-- Then nothing is read. give: called with the edges, each time they changed. time: how long it stays, in milliseconds.
local left   -- milliseconds still to look
function MinimapPlaceSoon(give, time)
  local long = math.max(600, math.min(60000, tonumber(time) or 0))
  if left then left = math.max(left, long) return end
  left = long
  CreateThread(function()
    local n = 0
    while left > 0 do
      local map = MinimapPlace()
      if map then give(map) end
      n = n + 1
      local step = n <= 6 and 100 or 250
      Wait(step)
      left = left - step
    end
    left = nil
  end)
end
