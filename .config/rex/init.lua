rex.bind("cmd+up", "client.scroll.page_up")
rex.bind("cmd+down", "client.scroll.page_down")

local config_home = os.getenv("XDG_CONFIG_HOME")
if not config_home or config_home == "" then
  config_home = os.getenv("HOME") .. "/.config"
end

local function has_config_file(path)
  local file = io.open(path, "r")
  if not file then return false end
  file:close()
  return true
end

local rex_config_dir = config_home .. "/rex"
local github_panel = rex_config_dir .. "/rex-extensions/github/rex-github.lua"
if has_config_file(github_panel) then
  dofile(github_panel)
  rex.bind("alt+cmd+g", "github_panel")
end

if has_config_file(rex_config_dir .. "/rexdiff.lua") then
  require("rexdiff")
  rex.unbind("shift+cmd+r")
  rex.bind("alt+cmd+r", "rexdiff_toggle")
end

if has_config_file(rex_config_dir .. "/rex-worktrunk/init.lua") then
  require("rex-worktrunk").setup{ picker = "native", base = false }
  rex.bind("alt+cmd+w", "worktree")
end

if has_config_file(rex_config_dir .. "/rexweb/init.lua") then
  require("rexweb").setup{ key = "alt+cmd+b" }
end
