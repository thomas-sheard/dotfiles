-- live theme reload: when the theme engine rewrites palette.lua, re-apply the
-- colourscheme in this running nvim. nothing external has to know about nvim.
local M = {}

function M.reload()
  -- roles/groups/ui capture palette values at require-time, so drop them all
  for name in pairs(package.loaded) do
    if (name == "core.theme" or name:find("^core%.theme%.")) and name ~= "core.theme.reload" then
      package.loaded[name] = nil
    end
  end
  -- runs colors/system.lua (-> load()) and fires ColorScheme, so lualine etc. follow
  local ok, err = pcall(vim.cmd.colorscheme, "system")
  if not ok then vim.notify("theme reload failed: " .. tostring(err), vim.log.levels.WARN) end
end

function M.watch()
  local uv = vim.uv or vim.loop
  local path = vim.fn.stdpath("config") .. "/lua/core/theme/palette.lua"
  local handle, timer = uv.new_fs_event(), uv.new_timer()
  if not handle or not timer then return end

  -- the generator rewrites the file in place; debounce so we never read it half-written
  handle:start(path, {}, vim.schedule_wrap(function()
    timer:stop()
    timer:start(150, 0, vim.schedule_wrap(M.reload))
  end))
end

return M
