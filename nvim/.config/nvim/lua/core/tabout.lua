require('tabout').setup{
  lazy = true,
  tabkey = '',
  backwards_tabkey = '',
  act_as_tab = true,

  enable_backwards = true,
  completion = true,

  tabouts = {
    { open = "'", close = "'" },
    { open = '"', close = '"' },
    { open = '`', close = '`' },
    --{ open = "`", close = "'" },
    { open = '(', close = ')' },
    { open = '[', close = ']' },
    { open = '{', close = '}' },
    { open = '$', close = '$' },
  },

  ignore_beginning = true,

  dependencies = {
    'nvim-treesitter/nvim-treesitter',
    'hrsh7th/nvim-cmp'
  },

  debug = true,

}

