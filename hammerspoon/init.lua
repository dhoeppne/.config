-- Hammerspoon config
-- Reload config automatically when this file changes
local configWatcher = hs.pathwatcher.new(hs.configdir, function(files)
  local doReload = false
  for _, file in pairs(files) do
    if file:sub(-4) == ".lua" then
      doReload = true
    end
  end
  if doReload then
    hs.reload()
  end
end):start()

hs.notify.show("Hammerspoon", "", "Config loaded")

-- Load work-only modules from the work repo (~/.config/work, work machines only).
-- pcall: on a personal machine the modules are missing and require fails quietly.
package.path = os.getenv("HOME") .. "/.config/work/hammerspoon/?.lua;" .. package.path
-- pcall(require, "slack")
pcall(require, "work")
