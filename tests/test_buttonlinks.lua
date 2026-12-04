--[[
  Issue #8 — keypad button links.

  The driver exposes four BUTTON_LINK connections: Open (500), Off (501),
  Hold (502), Auto (503). A keypad button bound to one of them sends DO_CLICK
  on that binding. Each must perform its own action; before #8 every one of
  them opened the door, because the handler ignored the binding ID.
--]]

local OPEN_RELAY, ARM_RELAY, SENSOR, PROXY = 100, 101, 200, 5001
local BL_OPEN, BL_OFF, BL_HOLD, BL_AUTO = 500, 501, 502, 503
local ALL = { OPEN_RELAY, ARM_RELAY, SENSOR }

return function(T)

  T.test("#8: click on the Hold link sets Hold (does not just pulse the door)", function()
    local h = T.driver({ bound = ALL })
    h.env.ReceivedFromProxy(BL_HOLD, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Hold")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE")
    T.contains(h.log.events, "Mode Changed to Hold")
    T.eq(h.activeTimerCount(), 0, "Hold must not start an Open-for-N timer")
  end)

  T.test("#8: click on the Auto link sets Auto", function()
    local h = T.driver({ bound = ALL })
    h.env.ReceivedFromProxy(BL_AUTO, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Auto")
    T.eq(h.lastProxy(ARM_RELAY).cmd, "CLOSE")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "OPEN")
    T.contains(h.log.events, "Mode Changed to Auto")
  end)

  T.test("#8: click on the Off link sets Off from Hold and from Auto", function()
    for _, cmd in ipairs({ "SET_MODE_HOLD", "SET_MODE_AUTO" }) do
      local h = T.driver({ bound = ALL })
      h.env.ExecuteCommand(cmd, {})
      h.clearLogs()
      h.env.ReceivedFromProxy(BL_OFF, "DO_CLICK", {})
      T.eq(h.env.Properties["Mode"], "Off", "after " .. cmd)
      T.eq(h.lastProxy(OPEN_RELAY).cmd, "OPEN")
      T.eq(h.lastProxy(ARM_RELAY).cmd, "OPEN")
      T.contains(h.log.events, "Mode Changed to Off")
    end
  end)

  T.test("#8: click on the Off link while already Off does not open the door", function()
    local h = T.driver({ bound = ALL })
    h.clearLogs()
    h.env.ReceivedFromProxy(BL_OFF, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY, "CLOSE"), nil, "Off link must never close the open relay")
    T.eq(#h.log.events, 0)
  end)

  T.test("#8: click on the Open link pulses the door and leaves the mode alone", function()
    local h = T.driver({ bound = ALL })
    h.env.ReceivedFromProxy(BL_OPEN, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE")
    h.fireLatest()
    T.eq(h.lastProxy(OPEN_RELAY).cmd, "OPEN")
  end)

  T.test("#8: Navigator tile tap still opens the door without changing mode", function()
    for _, cmd in ipairs({ "DO_CLICK", "SELECT" }) do
      local h = T.driver({ bound = ALL })
      h.env.ReceivedFromProxy(PROXY, cmd, {})
      T.eq(h.env.Properties["Mode"], "Off", cmd)
      T.eq(h.lastProxy(OPEN_RELAY).cmd, "CLOSE", cmd)
    end
  end)

  T.test("#8: a click on an unrelated binding does nothing", function()
    local h = T.driver({ bound = ALL })
    h.clearLogs()
    h.env.ReceivedFromProxy(SENSOR, "DO_CLICK", {})
    T.eq(h.env.Properties["Mode"], "Off")
    T.eq(h.lastProxy(OPEN_RELAY, "CLOSE"), nil)
  end)
end
