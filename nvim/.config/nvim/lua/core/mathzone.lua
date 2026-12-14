-- math zone detection for latex buffers.
--
-- 1. treesitter (accurate when the file parses): vimtex's version reads regex syntax,
--    which treesitter highlighting replaces.
-- 2. lexical fallback: a broken parse (unbalanced `$` earlier in the file, a half-typed
--    \begin, ...) turns the surrounding tree into ERROR nodes, so there is no math ancestor
--    even when the cursor is plainly inside \begin{equation*}...\end{equation*}.
--    count the math environments opened and not yet closed above the cursor instead.

local math_nodes = { displayed_equation = true, inline_formula = true, math_environment = true }
local text_nodes = { text_mode = true } -- \text{...} inside math

-- environments tree-sitter-latex treats as math (starred variants handled by stripping `*`)
local math_envs = {
  math = true, displaymath = true, equation = true, multline = true, eqnarray = true,
  align = true, aligned = true, array = true, split = true, alignat = true,
  alignedat = true, gather = true, gathered = true, flalign = true,
}

-- true/false when treesitter can tell, nil when it has no opinion
local function by_treesitter()
  local ok, parser = pcall(vim.treesitter.get_parser, 0, "latex")
  if not ok or not parser then return nil end
  parser:parse() -- bring the tree up to date with what was just typed
  local node = vim.treesitter.get_node()
  while node do
    local t = node:type()
    if text_nodes[t] then return false end
    if math_nodes[t] then return true end
    node = node:parent()
  end
  return nil
end

local function strip_comment(line)
  line = line:gsub("\\%%", "  ") -- escaped percent
  return (line:gsub("%%.*$", ""))
end

-- is the end of `prefix` inside an unclosed \text{ ... }?
local function inside_text_command(prefix)
  local from = 1
  while true do
    local s, e = prefix:find("\\text{", from, true)
    if not s then return false end
    local depth, closed = 1, false
    for i = e + 1, #prefix do
      local c = prefix:sub(i, i)
      if c == "{" then depth = depth + 1
      elseif c == "}" then
        depth = depth - 1
        if depth == 0 then closed = true break end
      end
    end
    if not closed then return true end
    from = e + 1
  end
end

-- `lines` = buffer lines up to and including the cursor line, the last one cut at the cursor
local function by_environments(lines)
  local stack = {}
  for _, raw in ipairs(lines) do
    for kind, name in strip_comment(raw):gmatch("\\(%a+){(%a+)%*?}") do
      if math_envs[name] then
        if kind == "begin" then
          stack[#stack + 1] = name
        elseif kind == "end" then
          for i = #stack, 1, -1 do
            if stack[i] == name then table.remove(stack, i) break end
          end
        end
      end
    end
  end
  return #stack > 0 and not inside_text_command(strip_comment(lines[#lines] or ""))
end

return function()
  local r = by_treesitter()
  if r ~= nil then return r end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local lines = vim.api.nvim_buf_get_lines(0, 0, row, false)
  lines[#lines] = lines[#lines]:sub(1, col)
  return by_environments(lines)
end
