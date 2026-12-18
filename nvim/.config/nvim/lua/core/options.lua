-- system

vim.opt.timeoutlen = 300 -- delay for key chord inputs (eg. after leader is pressed)
vim.opt.filetype = "on" -- detects filetype
vim.opt.backupcopy = "yes" -- write in place

-- saving / edit history

vim.opt.undofile = true -- whether nvim should save an undotree file
vim.opt.updatetime = 250 -- time (ms) without an edit for a swap file to be written

-- navigation

vim.opt.mouse = 'nv' -- disable mouse (learn thy motions)
vim.opt.scrolloff = 8 -- forces 8 row buffer between cursor and screen bounds
vim.opt.mousescroll = 'ver:10' -- increase scroll event sensitivity

-- line numbers / gutter

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = 'no'   -- nothing but numbers in the column
vim.opt.numberwidth = 1     -- drop the 4-column minimum so the width below decides
vim.opt.cursorline = true
vim.opt.cursorlineopt = 'number'

local gap = 1 -- spaces between the number and the text

function _G.StatusCol()
  local buf = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
  local width = #tostring(vim.api.nvim_buf_line_count(buf)) -- digits in the largest possible number
  if vim.v.virtnum ~= 0 then -- wrapped lines: blank, same width
    return string.rep(' ', width + gap)
  end
  local current = vim.v.relnum == 0
  local n = current and vim.v.lnum or vim.v.relnum -- absolute on the cursor line, relative elsewhere
  local hl = current and 'CursorLineNr' or 'LineNr'
  return ('%%#%s#%-' .. width .. 'd' .. string.rep(' ', gap)):format(hl, n)
end

vim.opt.statuscolumn = '%!v:lua.StatusCol()'

-- indenting

vim.opt.tabstop = 4 -- tab = 4 spaces (when writing a file)
vim.opt.softtabstop = 4 -- tab = 4 spaces (when performing editor commands)
vim.opt.shiftwidth = 2 -- width in spaces of shifting (<<, >>)
vim.opt.expandtab = true -- converts tabs to spaces

vim.opt.autoindent = true -- auto indent lines following an indented line
vim.opt.smartindent = true -- makes autodindent smarter (idk how lol) a very very long msg

-- line wrapping

vim.opt.wrap = true -- allows line wrapping
vim.opt.linebreak = true -- only breaks a line on a word boundary
vim.opt.showbreak = "" -- text inserted before broken lines

vim.opt.breakindent = true -- indented multi-lines retain indenting on broken text

-- searching

vim.opt.hlsearch = true -- highlight on search
vim.opt.incsearch = true -- live search highlighting updates

vim.opt.ignorecase = true -- case-insensitive searching (override with \C)
vim.opt.smartcase = true -- also override with capitalised query

-- completion

vim.opt.completeopt = 'menuone,noselect' -- will show completion menu if there is at least one completion option, and will not select an option by default

-- spell check

vim.opt.spelllang = 'en_au' -- australian spelling (en_au, en_gb, en_us)
vim.opt.spell = false -- no spellcheck by default (use ':set spell' and ':set nospell' to toggle on the fly)

-- aesthetics 

vim.opt.guicursor = "r-c-v-sm:block,i-ci-ve:ver25,n-cr-o:hor10"
vim.opt.conceallevel = 0 -- level of syntax replacement, for example math symbol macros being replaced with the actual symbol unicode in a .tex file

-- disable autocomments on newline

vim.cmd('autocmd BufEnter * set formatoptions-=cro')
vim.cmd('autocmd BufEnter * setlocal formatoptions-=cro')

-- syntax highlighting for nested sway config files
-- done manually because recursive methods often spill out into e.g oil
vim.filetype.add({
  extension = {
    sway = 'swayconfig',
  },
  pattern = {
    ['.*/sway/profiles/.*'] = 'swayconfig',
    ['.*/sway/.*[^/.]+$'] = 'swayconfig',
  },
})
-- todo comments (?)
--vim.fn.matchadd("DiagnosticInfo", "\\(TODO:\\)")
--vim.fn.matchadd("DiagnosticWarn", "\\(HACK:\\)")
--vim.fn.matchadd("DiagnosticWarn", "\\(WARN:\\)")
--vim.fn.matchadd("DiagnosticWarn", "\\(WARNING:\\)")
--vim.fn.matchadd("DiagnosticWarn", "\\(XXX:\\)")
--vim.fn.matchadd("Identifier", "\\(PERF:\\)")
--vim.fn.matchadd("Identifier", "\\(PERFORMANCE:\\)")
--vim.fn.matchadd("Identifier", "\\(OPTIM:\\)")
--vim.fn.matchadd("Identifier", "\\(OPTIMIZE:\\)")
--vim.fn.matchadd("DiagnosticHint", "\\(NOTE:\\)")
--vim.fn.matchadd("Identifier", "\\(TEST:\\)")
--vim.fn.matchadd("Identifier", "\\(TESTING:\\)")
--vim.fn.matchadd("Identifier", "\\(PASSED:\\)")
--vim.fn.matchadd("Identifier", "\\(FAILED:\\)")
