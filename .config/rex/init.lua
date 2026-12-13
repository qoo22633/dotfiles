rex.bind("cmd+up", "client.scroll.page_up")
rex.bind("cmd+down", "client.scroll.page_down")

rex.action{
  name = "clipboard_markdown",
  title = "Open Clipboard as Markdown in Neovim",
  run = function()
    local layer, err = rex.session.new_layer{
      bounds = { 0.1, 0.1, 0.8, 0.8 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        label = "Clipboard Markdown",
        options = {
          command = { "zsh", "-o", "pipefail", "-c", [[
            pbpaste | nvim -u NONE -i NONE -n -R \
              -c 'setlocal buftype=nofile filetype=markdown nomodifiable nomodified' \
              -c 'set clipboard=unnamedplus' -
          ]] },
        },
      },
    }
    if err then error(err, 0) end
    return layer
  end,
}
rex.bind("alt+cmd+y", "clipboard_markdown")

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

if has_config_file(rex_config_dir .. "/leaf/init.lua") then
  local home = os.getenv("HOME")
  local mise_shims = home .. "/.local/share/mise/shims"
  local leaf_path = { mise_shims }
  local user = os.getenv("USER")
  if user and user ~= "" then
    leaf_path[#leaf_path + 1] = "/etc/profiles/per-user/" .. user .. "/bin"
  end
  local inherited_path = os.getenv("PATH")
  if inherited_path and inherited_path ~= "" then
    leaf_path[#leaf_path + 1] = inherited_path
  end
  -- Leaf replaces PATH for Rex-launched commands, and GUI launches may not inherit shell setup.
  leaf_path[#leaf_path + 1] = home .. "/.local/bin"
  leaf_path[#leaf_path + 1] = home .. "/.cargo/bin"
  leaf_path[#leaf_path + 1] = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
  dofile(rex_config_dir .. "/leaf/init.lua").setup{
    bin = { mise_shims .. "/leaf" },
    path = table.concat(leaf_path, ":"),
  }
end
