--[[
  Issue #10 — Tile Tap Action property.

  A tap on the Navigator tile (proxy binding 5001, DO_CLICK or SELECT) either
  opens the door once ("Open Door", the default) or steps the mode
  Off -> Auto -> Hold -> Off ("Cycle Mode"). The keypad button links are not
  affected by the property.
--]]

local OPEN_RELAY, ARM_RELAY, SENSOR, PROXY = 100, 101, 200, 5001
local BL_OPEN = 500
local ALL = { OPEN_RELAY, ARM_RELAY, SENSOR }

local T_driver
local function cycling()
  local h = T_driver({ bound = ALL })
  h.env.Properties["Tile Tap Action"] = "Cycle Mode"
  h.env.OnPropertyChanged("Tile Tap Action")
  h.clearLogs()
  return h
end

return function(T)
  T_driver = T.driver

  T.test("#10: Tile Tap Action defaults to Open Door", function()
    local h = T.driver({ bound = ALL })
    T.eq(h.env.Properties["Tile Tap Action"], "Open Door")
    h.env.ReceivedFromProxy(PROXY, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE")
  end)

  T.test("#10: Cycle Mode steps Off -> Auto -> Hold -> Off with events", function()
    local h = cycling()
    h.env.ReceivedFromProxy(PROXY, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Auto")
    T.eq(h.lastProxy(ARM_RELAY).cmd, "CLOSE")
    T.eq(h.lastProxy(OPEN_RELAY, "CLOSE"), nil, "Off -> Auto must not open the door")
    T.contains(h.log.events, "Mode Changed to Auto")

    h.env.ReceivedFromProxy(PROXY, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Hold")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE")
    T.contains(h.log.events, "Mode Changed to Hold")

    h.env.ReceivedFromProxy(PROXY, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "OPEN")
    T.eq(h.lastProxy(ARM_RELAY).cmd, "OPEN")
    T.contains(h.log.events, "Mode Changed to Off")
  end)

  T.test("#10: Cycle Mode works for SELECT as well as DO_CLICK", function()
    local h = cycling()
    h.env.ReceivedFromProxy(PROXY, "SELECT", {})
    T.eq(h.env.Properties["Mode"], "Auto")
  end)

  T.test("#10: Cycle Mode tap starts no Open-for-N timer", function()
    local h = cycling()
    h.env.ReceivedFromProxy(PROXY, "DO_CLICK", {})
    T.eq(h.activeTimerCount(), 0)
  end)

  T.test("#10: Cycle Mode does not change the Open button link", function()
    local h = cycling()
    h.env.ReceivedFromProxy(BL_OPEN, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE")
  end)

  T.test("#10: switching back to Open Door restores the one-off open", function()
    local h = cycling()
    h.env.Properties["Tile Tap Action"] = "Open Door"
    h.env.OnPropertyChanged("Tile Tap Action")
    h.env.ReceivedFromProxy(PROXY, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE")
  end)

  T.test("#10: an unknown or missing value behaves as Open Door", function()
    local h = T.driver({ bound = ALL })
    h.env.Properties["Tile Tap Action"] = nil
    h.env.OnPropertyChanged("Tile Tap Action")
    h.env.ReceivedFromProxy(PROXY, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE")
  end)
end
