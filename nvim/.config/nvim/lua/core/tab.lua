-- Tab / Shift-Tab: scope-aware movement with LuaSnip jumps.
--
-- Tab:   [cmp entry selected] -> confirm
--        [Select mode]        -> snippet jump
--        closer under cursor, and the snippet's next stop lies beyond it
--                             -> step over ONE closer
--        snippet stop ahead   -> jump to it
--        closer under cursor  -> step over ONE closer (outside snippets)
--        otherwise            -> literal Tab
-- S-Tab: closer before cursor -> step back inside it
--        snippet stop behind (cursor still inside the snippet) -> jump back
--        otherwise            -> fallback

local M = {}

local pairs_ = { [')'] = '(', [']'] = '[', ['}'] = '{', ['$'] = '$', ['"'] = '"', ['`'] = '`', ["'"] = "'" }

local function escaped(line, i) -- is char i (1-based) preceded by an odd number of backslashes?
  local n = 0
  while i - 1 - n >= 1 and line:sub(i - 1 - n, i - 1 - n) == '\\' do n = n + 1 end
  return n % 2 == 1
end

-- Is the char at 1-based index i a closer with a matching opener earlier on the line?
function M._is_closer(line, i)
  local c = line:sub(i, i)
  local open = pairs_[c]
  if not open or escaped(line, i) then return false end
  if open == c then -- same-char pair: closer only if an odd number precede it
    local n = 0
    for j = 1, i - 1 do
      if line:sub(j, j) == c and not escaped(line, j) then n = n + 1 end
    end
    return n % 2 == 1
  end
  local depth = 0
  for j = i - 1, 1, -1 do
    local ch = line:sub(j, j)
    if not escaped(line, j) then
      if ch == c then depth = depth + 1
      elseif ch == open then
        if depth == 0 then return true end
        depth = depth - 1
      end
    end
  end
  return false
end

local function cursor() -- row (1-based), col (0-based byte)
  local p = vim.api.nvim_win_get_cursor(0)
  return p[1], p[2]
end

local function move_to(row, col) vim.api.nvim_win_set_cursor(0, { row, col }) end

-- Position (row, col) tuples; 0-based, as returned by node:get_buf_position().
local function before(a, b) return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2]) end

local function node_range(node)
  local ok, from, to = pcall(function() return node:get_buf_position() end)
  if ok and from and to then return from, to end
end

local function dest(ls, dir)
  if type(ls.jump_destination) ~= 'function' then return nil end
  local ok, d = pcall(ls.jump_destination, dir)
  return ok and d or nil
end

-- A nested snippet (e.g. `^{}` inside a frac field) is a trap: LuaSnip's next stop
-- from its last field is its exit node, and from there the ENCLOSING field,
-- which gets selected. Whenever the next stop in `dir` is the boundary node of the
-- nested snippet we are in, unlink that snippet so the enclosing field becomes
-- current, then re-evaluate. Returns the (possibly new) jump destination.
local function settle(ls, dir)
  local session = require('luasnip.session')
  for _ = 1, 4 do
    if not ls.in_snippet() then return nil end
    local cur = session.current_nodes[vim.api.nvim_get_current_buf()]
    local d = dest(ls, dir)
    local snip = cur and cur.parent and cur.parent.snippet
    local nested = snip and snip.parent_node ~= nil
    -- (a) next stop is this nested snippet's own exit/start node, or
    -- (b) we ARE on its exit node ($0) going forward: LuaSnip's next stop is then
    --     the enclosing field, which would be selected. Snippets like `^{$0}`
    --     whose only stop is i(0) hit this immediately.
    local is_boundary = nested and (
      (d and d.parent and d.parent.snippet == snip and (d.pos == 0 or d.pos == -1))
      or (dir == 1 and cur.pos == 0)
    )
    if not is_boundary then return d end
    if not pcall(ls.unlink_current) then return d end
  end
  return dest(ls, dir)
end

-- After stepping over the closer at (row, col), would the next stop sit inside a
-- scope that opens between the closer and the stop (e.g. `}|{<stop>}`)?
-- If so the closer is the field's own delimiter, so we should jump, not step.
local function opens_scope_before(row, col, from)
  if from[1] ~= row - 1 then return false end
  local line = vim.api.nvim_get_current_line()
  local between = line:sub(col + 2, from[2])
  local depth = 0
  for i = 1, #between do
    local ch = between:sub(i, i)
    if not escaped(between, i) then
      if ch == '{' or ch == '(' or ch == '[' then depth = depth + 1
      elseif (ch == '}' or ch == ')' or ch == ']') and depth > 0 then depth = depth - 1 end
    end
  end
  return depth > 0
end

local function leave_select()
  local k = vim.api.nvim_replace_termcodes('<Esc>a', true, false, true)
  vim.api.nvim_feedkeys(k, 'n', false)
end

-- Tab: step over a closer at the cursor?
local function closer_ahead()
  local row, col = cursor()
  local line = vim.api.nvim_get_current_line()
  if M._is_closer(line, col + 1) then return row, col end
end

function M.tab(fallback)
  local ok_cmp, cmp = pcall(require, 'cmp')
  if ok_cmp and cmp.visible() and cmp.get_active_entry() then
    return cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })
  end

  local ls = require('luasnip')
  local mode = vim.fn.mode()
  if mode:sub(1, 1) == 's' then
    if ls.jumpable(1) then return ls.jump(1) end
    return leave_select()
  end

  local crow, ccol = closer_ahead()
  settle(ls, 1)
  local jumpable = ls.locally_jumpable(1)

  if jumpable then
    local d = dest(ls, 1)
    local from = d and node_range(d)
    -- Step over one closer if the next stop lies strictly beyond it.
    if crow and from and before({ crow - 1, ccol + 1 }, from)
        and not opens_scope_before(crow, ccol, from) then
      return move_to(crow, ccol + 1)
    end
    return ls.jump(1)
  end

  if crow then return move_to(crow, ccol + 1) end
  return fallback()
end

function M.stab(fallback)
  local ls = require('luasnip')
  local mode = vim.fn.mode()
  if mode:sub(1, 1) == 's' then
    if ls.jumpable(-1) then return ls.jump(-1) end
    return leave_select()
  end
  do
    local row, col = cursor()
    local line = vim.api.nvim_get_current_line()
    if col > 0 and M._is_closer(line, col) then return move_to(row, col - 1) end
  end

  settle(ls, -1)
  if ls.locally_jumpable(-1) then
    -- Never re-enter a snippet from outside: cursor must be before its end.
    local d = dest(ls, -1)
    local snip = d and d.parent and d.parent.snippet
    local _, to = snip and node_range(snip)
    if to then
      local row, col = cursor()
      if not before({ row - 1, col }, to) then return fallback() end
    end
    return ls.jump(-1)
  end
  return fallback()
end

return M
