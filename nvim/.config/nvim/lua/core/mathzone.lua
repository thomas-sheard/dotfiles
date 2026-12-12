-- treesitter-based math zone detection: vimtex's version reads regex syntax,
-- which treesitter highlighting replaces

local math_nodes = { displayed_equation = true, inline_formula = true, math_environment = true }
local text_nodes = { text_mode = true } -- \text{...} inside math

return function()
  local ok, parser = pcall(vim.treesitter.get_parser, 0, "latex")
  if not ok or not parser then return false end
  parser:parse() -- bring the tree up to date with what was just typed
  local node = vim.treesitter.get_node()
  while node do
    local t = node:type()
    if text_nodes[t] then return false end
    if math_nodes[t] then return true end
    node = node:parent()
  end
  return false
end
