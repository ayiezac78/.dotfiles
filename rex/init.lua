-- Rex config, migrated from ~/.config/zellij/config.kdl.
-- zellij's normal mode is Rex with no mode active; its other modes are Rex key modes.

-- Runs an action, then leaves every mode (zellij: `<action>; SwitchToMode "Normal"`).
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

-- Leaves every mode, then enters one (zellij: SwitchToMode from one mode to another).
rex.action{
  name  = "switch_mode",
  title = "Switch to a key mode",
  args  = { name = "string" },
  run   = function(ctx, args)
    rex.client.queue("client.mode.exit_all")
    rex.client.queue("client.mode.enter", { name = args.name })
  end,
}

local function then_normal(key, action, args)
  rex.bind(key, "then_normal", { action = action, args = args })
end

-- Keys that enter a mode (zellij shared_except "<mode>" "locked", config.kdl:217-237).
local mode_keys = {
  { key = "ctrl+p", mode = "pane" },
  { key = "ctrl+n", mode = "resize" },
  { key = "ctrl+s", mode = "scroll" },
  { key = "ctrl+o", mode = "session" },
  { key = "ctrl+t", mode = "tab" },
  { key = "ctrl+h", mode = "move" },
  { key = "ctrl+b", mode = "tmux" },
}

-- Keys that act in every mode but locked (zellij shared_except "locked", config.kdl:196-213).
local shared = {
  { "alt+n",     "pane.split",      { direction = "auto" } },
  { "alt+i",     "client.tab.move", { direction = "backward" } },
  { "alt+o",     "client.tab.move", { direction = "forward" } },
  { "alt+h",     "pane.focus",      { direction = "left" } },
  { "alt+left",  "pane.focus",      { direction = "left" } },
  { "alt+l",     "pane.focus",      { direction = "right" } },
  { "alt+right", "pane.focus",      { direction = "right" } },
  { "alt+j",     "pane.focus",      { direction = "down" } },
  { "alt+down",  "pane.focus",      { direction = "down" } },
  { "alt+k",     "pane.focus",      { direction = "up" } },
  { "alt+up",    "pane.focus",      { direction = "up" } },
}

-- No mode active (zellij normal).
rex.bind("ctrl+g", "client.mode.enter", { name = "locked" })
for _, m in ipairs(mode_keys) do
  rex.bind(m.key, "client.mode.enter", { name = m.mode })
end
for _, b in ipairs(shared) do
  rex.bind(b[1], b[2], b[3])
end

-- The modes zellij stays in: every unbound key does nothing.
for _, m in ipairs(mode_keys) do
  local mode = m.mode
  rex.mode(mode, { exclusive = true })
  rex.bind(mode .. "/enter", "client.mode.exit_all")
  rex.bind(mode .. "/esc", "client.mode.exit_all")
  rex.bind(mode .. "/ctrl+g", "switch_mode", { name = "locked" })
  for _, b in ipairs(shared) do
    rex.bind(mode .. "/" .. b[1], b[2], b[3])
  end
  for _, other in ipairs(mode_keys) do
    if other.mode == mode then
      if mode ~= "tmux" then -- tmux/ctrl+b sends ctrl+b instead, below
        rex.bind(mode .. "/" .. other.key, "client.mode.exit_all")
      end
    else
      rex.bind(mode .. "/" .. other.key, "switch_mode", { name = other.mode })
    end
  end
end

-- locked: ctrl+g unlocks; every other key Rex binds above goes to the program instead.
rex.bind("locked/ctrl+g", "client.mode.exit_all")
rex.bind("locked/esc", "pane.send_key", { key = "esc" })
for _, m in ipairs(mode_keys) do
  rex.bind("locked/" .. m.key, "pane.send_key", { key = m.key })
end
for _, b in ipairs(shared) do
  rex.bind("locked/" .. b[1], "pane.send_key", { key = b[1] })
end

-- resize
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
  rex.bind("resize/" .. direction, "pane.resize", { direction = direction })
end

-- pane
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("pane/" .. key, "pane.focus", { direction = direction })
  rex.bind("pane/" .. direction, "pane.focus", { direction = direction })
end
rex.bind("pane/p", "pane.focus_next")
then_normal("pane/n", "pane.split", { direction = "auto" })
then_normal("pane/d", "pane.split", { direction = "down" })
then_normal("pane/r", "pane.split", { direction = "right" })
then_normal("pane/x", "pane.close")
then_normal("pane/f", "pane.zoom")
then_normal("pane/c", "pane.rename")

-- move
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("move/" .. key, "pane.move", { direction = direction })
  rex.bind("move/" .. direction, "pane.move", { direction = direction })
end

-- tab
then_normal("tab/r", "client.tab.rename")
for _, key in ipairs({ "h", "left", "up", "k" }) do
  rex.bind("tab/" .. key, "client.tab.previous")
end
for _, key in ipairs({ "l", "right", "down", "j" }) do
  rex.bind("tab/" .. key, "client.tab.next")
end
then_normal("tab/n", "client.tab.new")
then_normal("tab/x", "client.tab.close")
then_normal("tab/b", "pane.move_to_new_tab")
for i = 1, 9 do
  then_normal("tab/" .. i, "client.tab.goto", { index = i })
end

-- scroll
rex.bind("scroll/[", "client.prompt.previous")
rex.bind("scroll/]", "client.prompt.next")

-- tmux
rex.bind("tmux/[", "switch_mode", { name = "scroll" })
then_normal("tmux/ctrl+b", "pane.send_key", { key = "ctrl+b" })
then_normal("tmux/shift+'", "pane.split", { direction = "down" })
then_normal("tmux/shift+5", "pane.split", { direction = "right" })
then_normal("tmux/z", "pane.zoom")
then_normal("tmux/c", "client.tab.new")
then_normal("tmux/,", "client.tab.rename")
then_normal("tmux/p", "client.tab.previous")
then_normal("tmux/n", "client.tab.next")
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  then_normal("tmux/" .. key, "pane.focus", { direction = direction })
  then_normal("tmux/" .. direction, "pane.focus", { direction = direction })
end
rex.bind("tmux/o", "pane.focus_next")
then_normal("tmux/x", "pane.close")
