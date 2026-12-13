local rule = require('nvim-autopairs.rule')
local autopairs = require('nvim-autopairs')

autopairs.setup({
  event = "InsertEnter",
  config = true,
  check_ts = true,
  ignored_next_char = [=[[%w%%%'%[%"%.%`]]=],
  fast_wrap = {
    map = '<C-s>',
    chars = { '{', '[', '(', '"', "'" },
    pattern = [=[[%'%"%>%]%)%}%,]]=],
    end_key = '$',
    before_key = 'h',
    after_key = 'l',
    cursor_pos_before = true,
    keys = 'qwertyuiopzxcvbnmasdfghjkl',
    manual_position = true,
    highlight = 'Search',
    highlight_grey='Comment'
  },
})

autopairs.add_rules({
  -- with_move allows passthrough on double type
  rule("$", "$", {"tex", "latex", "md", "markdown", "typ", "typst"}),
--  :with_move(function(opts)
--         return opts.next_char == opts.char
--      end),
  rule("`", "'", {"tex", "latex"}),

  --rule("*", "*", {"typst", "typ"}),
  --rule("_", "_", {"typst", "typ"}),

  rule("$$", "$", {"md", "markdown"}),

  rule("{", "}", {"md", "markdown"}),
  rule("(", ")", {"tex", "latex", "md", "markdown", "typ", "typst"}),
})

-- in tex math, `"` is an autosnippet for \text{}; if autopairs also inserts a closing
-- quote the snippet expands with a stray `"` left after the cursor. so don't pair it there.
-- (inside \text{} the mathzone check is false again, so quotes pair normally in prose)
local in_math = require("core.mathzone")
for _, r in ipairs(autopairs.get_rules('"')) do
  r:with_pair(function() return not (vim.bo.filetype == "tex" and in_math()) end)
end

-- enables autopairs after a function completion

local cmp = require('cmp')
local cmp_autopairs = require('nvim-autopairs.completion.cmp')
cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())
