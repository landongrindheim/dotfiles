local prefix = "ctrl+a"

local function pbind(key, action, args)
  rex.bind(prefix .. ">" .. key, action, args)
end

pbind("a", "pane.send_key", { key = "ctrl+a" })
pbind(prefix, "pane.send_key", { key = "ctrl+a" })

pbind("-", "pane.split", { direction = "down" })
pbind("shift+\\", "pane.split", { direction = "right" })
pbind("\\", "pane.split", { direction = "right" })

pbind("c", "client.tab.new")
pbind("n", "client.tab.next")
pbind("p", "client.tab.previous")
pbind(",", "client.tab.rename")
for i = 1, 9 do
  pbind(tostring(i), "client.tab.goto", { index = i })
end

pbind("z", "pane.zoom")
pbind("x", "pane.close")
pbind("s", "session.switch")
pbind("[", "client.find.open")

for _, step in ipairs({ { "shift", 2 }, { "ctrl", 10 } }) do
  for _, dir in ipairs({ "left", "down", "up", "right" }) do
    rex.bind(step[1] .. "+" .. dir, "pane.resize", { direction = dir, amount = step[2] })
  end
end

local vim_names = {
  vi = true, vim = true, nvim = true, view = true,
  gvim = true, vimdiff = true, nvimdiff = true, gview = true,
}

local function in_vim(block_id)
  local info = rex.block.call("com.superlogical.terminal", "process", { block_id = block_id })
  local fg = info and info.foreground
  if not fg then
    return false
  end
  local name = (fg.argv0 or fg.name or ""):match("[^/]*$")
  return vim_names[name] == true
end

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    if in_vim(ctx.block_id) then
      return false
    end
    rex.session.focus_direction({ direction = dir })
    return true
  end)
end
