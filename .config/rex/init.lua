rex.bind("cmd+up", "client.scroll.page_up")
rex.bind("cmd+down", "client.scroll.page_down")

local config_home = os.getenv("XDG_CONFIG_HOME")
if not config_home or config_home == "" then
  config_home = os.getenv("HOME") .. "/.config"
end

local github_panel = config_home .. "/rex/rex-extensions/github/rex-github.lua"
local github_panel_file = io.open(github_panel, "r")
if github_panel_file then
  github_panel_file:close()
  dofile(github_panel)
  rex.bind("cmd+shift+g", "github_panel")
end
