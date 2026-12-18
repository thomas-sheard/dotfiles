local ls = require('luasnip')

local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local sn = ls.snippet_node
local f = ls.function_node
local d = ls.dynamic_node

local fmt = require("luasnip.extras.fmt").fmt
local fmta = require("luasnip.extras.fmt").fmta

local as = ls.extend_decorator.apply(s, { snippetType = "autosnippet" })

local in_math = require("core.mathzone")

local events = require("luasnip.util.events")

-- text-only snippets expanded inside another snippet's node leave an extra jump stop
-- (tab jumps back out into the parent node, selecting it), so unlink them after expansion
local function text_only_opts()
  return {
    condition = in_math,
    callbacks = { [-1] = { [events.enter] = function()
      vim.schedule(function() pcall(ls.unlink_current) end)
    end } },
  }
end

local snippets = {}
local function add(snip) table.insert(snippets, snip) end

-- keep triggers prefix-free: an autosnippet fires the moment its trigger is
-- typed, so ";i" would make any ";in..." trigger unreachable. all the
-- ";<letter>" triggers below are single characters, and the ";v<letter>"
-- variants work because ";v" itself is deliberately unused.

local greek = {
  -- lowercase
  a = "alpha",   b = "beta",   g = "gamma",  d = "delta",  e = "epsilon",
  z = "zeta",    h = "eta",    t = "theta",  i = "iota",   k = "kappa",
  l = "lambda",  m = "mu",     n = "nu",     x = "xi",     p = "pi",
  r = "rho",     s = "sigma",  u = "upsilon", f = "phi",   c = "chi",
  y = "psi",     w = "omega", q = "tau",
  -- uppercase (only the ones that differ from a latin letter)
  G = "Gamma",   D = "Delta",  T = "Theta",  L = "Lambda", X = "Xi",
  P = "Pi",      S = "Sigma",  U = "Upsilon", F = "Phi",   Y = "Psi",
  W = "Omega",
  -- variants
  ve = "varepsilon", vt = "vartheta", vf = "varphi", vs = "varsigma", vr = "varrho",
}

-- fixed replacements: full trigger -> text
local symbols = {
  -- number sets / logic
  [";R"] = "\\mathbb{R}", [";N"] = "\\mathbb{N}", [";Z"] = "\\mathbb{Z}",
  [";Q"] = "\\mathbb{Q}", [";C"] = "\\mathbb{C}",
  [";A"] = "\\forall",    [";E"] = "\\exists",
  [";8"] = "\\infty",     [";0"] = "\\varnothing",
  -- arrows / relations
  ["->"] = "\\to",  ["=>"] = "\\implies",
  ["<="] = "\\le",  [">="] = "\\ge",  ["!="] = "\\neq",
  ["..."] = "\\dots",
}

for key, name in pairs(greek) do
  add(as({ trig = ";" .. key, wordTrig = false }, t("\\" .. name), text_only_opts()))
end

for trig, text in pairs(symbols) do
  add(as({ trig = trig, wordTrig = false }, t(text), text_only_opts()))
end

-- core constructs

local function m_opts() return { condition = in_math } end

-- display environments (text mode, so no in_math condition)
add(as("eqn", fmta(
  [[
  \begin{equation*}
    <>
  \end{equation*}
  ]], { i(0) }
)))

add(s("ali", fmta(
  [[
  \begin{align*}
    <>
  \end{align*}
  ]], { i(0) }
)))

-- wrappers. each has a single field, so when one is expanded inside another
-- snippet's field the Tab handler (core/tab.lua) unlinks it at its boundary.
add(as("mbb",  fmta("\\mathbb{<>}", { i(0) }), m_opts()))
add(as("mbf",  fmta("\\mathbf{<>}", { i(0) }), m_opts()))
add(as("sqrt", fmta("\\sqrt{<>}",  { i(0) }), m_opts()))
add(as({ trig = "_", wordTrig = false }, fmta("_{<>}", { i(0) }), m_opts()))
add(as({ trig = "^", wordTrig = false }, fmta("^{<>}", { i(0) }), m_opts()))
add(as({ trig = '"', wordTrig = false }, fmta("\\text{<>}", { i(0) }), m_opts()))

-- fraction 
add(as("mf", fmta("\\frac{<>}{<>}<>", { i(1, "num"), i(2, "den"), i(0) }), m_opts()))

add(s("dot", t("\\cdot"), m_opts()))
add(s("d",   fmta("\\d{<>}", { i(0) }), m_opts()))

add(s("int",  fmta("\\int_{<>}^{<>}", { i(1), i(0) }), m_opts()))
add(s("ud",   fmta("^{<>}_{<>}",      { i(1), i(0) }), m_opts()))
add(s("eval", fmta("\\left[ <> \\right]_{<>}^{<>}", { i(1), i(2), i(0) }), m_opts()))

-- arr<rows><cols>: bare array body, e.g. arr23
add(as({ trig = "arr(%d)(%d)", regTrig = true, name = "array" }, {
  d(1, function(_, snip)
    local rows = tonumber(snip.captures[1])
    local cols = tonumber(snip.captures[2])
    local nodes, n, parts = {}, 1, {}
    for row = 1, rows do
      local cells = {}
      for _ = 1, cols do
        cells[#cells + 1] = " {} "
        nodes[#nodes + 1] = i(n)
        n = n + 1
      end
      parts[#parts + 1] = table.concat(cells, "&")
    end
    return sn(nil, fmt(table.concat(parts, " \\\\\n"), nodes))
  end),
}, m_opts()))

-- math snippets (expand with the completion menu / tab)

local function ms(trig, body, nodes)
  add(s(trig, fmta(body, nodes), { condition = in_math }))
end

-- big operators
ms("sum",  "\\sum_{<>}^{<>} <>",         { i(1, "i=1"), i(2, "n"), i(0) })
ms("prod", "\\prod_{<>}^{<>} <>",        { i(1, "i=1"), i(2, "n"), i(0) })
ms("bcup", "\\bigcup_{<>}^{<>} <>",      { i(1, "i=1"), i(2, "n"), i(0) })
ms("bcap", "\\bigcap_{<>}^{<>} <>",      { i(1, "i=1"), i(2, "n"), i(0) })
ms("lim",  "\\lim_{<> \\to <>} <>",      { i(1, "n"), i(2, "\\infty"), i(0) })

-- derivatives
ms("dd",   "\\frac{d <>}{d <>}",         { i(1, "y"), i(0, "x") })
ms("pd",   "\\frac{\\partial <>}{\\partial <>}", { i(1, "f"), i(0, "x") })

-- delimiters
ms("lrp",  "\\left( <> \\right)",        { i(0) })
ms("lrb",  "\\left[ <> \\right]",        { i(0) })
ms("lrc",  "\\left\\{ <> \\right\\}",    { i(0) })
ms("lra",  "\\left\\langle <> \\right\\rangle", { i(0) })
ms("abs",  "\\left| <> \\right|",        { i(0) })
ms("norm", "\\left\\| <> \\right\\|",    { i(0) })
ms("ang",  "\\langle <>, <> \\rangle",   { i(1), i(0) })
ms("set",  "\\{ <> \\mid <> \\}",        { i(1, "x"), i(0, "P(x)") })

-- maps
ms("fun",  "<> \\colon <> \\to <>",      { i(1, "f"), i(2, "X"), i(0, "Y") })
ms("mt",   "<> \\mapsto <>",             { i(1, "x"), i(0, "f(x)") })

-- accents / small constructs
ms("bin",  "\\binom{<>}{<>}",            { i(1, "n"), i(0, "k") })
ms("hat",  "\\hat{<>}",                  { i(0) })
ms("bar",  "\\overline{<>}",             { i(0) })
ms("vec",  "\\vec{<>}",                  { i(0) })
ms("til",  "\\widetilde{<>}",            { i(0) })
ms("txt",  "\\text{<>}",                 { i(0) })
ms("inv",  "^{-1}",                      {})

-- cases
add(s("cases", fmta(
  [[
  \begin{cases}
    <> & \text{if } <> \\
    <> & \text{otherwise}
  \end{cases}
  ]],
  { i(1), i(2), i(0) }
), { condition = in_math }))

-- pmat2x2, bmat3x3, Bmat2x3, vmat2x2, Vmat2x2 -> matrices of that size
local function matrix_body(_, snip)
  local rows, cols = tonumber(snip.captures[2]), tonumber(snip.captures[3])
  local nodes, n = {}, 1
  for r = 1, rows do
    for c = 1, cols do
      nodes[#nodes + 1] = i(n)
      n = n + 1
      if c < cols then nodes[#nodes + 1] = t(" & ") end
    end
    if r < rows then nodes[#nodes + 1] = t({ " \\\\", "  " }) end
  end
  return sn(nil, nodes)
end

add(as({ trig = "([pbBvV])mat(%d)x(%d)", regTrig = true, name = "matrix", dscr = "{p,b,B,v,V}mat<rows>x<cols>" },
  fmta(
    [[
    \begin{<>matrix}
      <>
    \end{<>matrix}
    ]],
    {
      f(function(_, snip) return snip.captures[1] end),
      d(1, matrix_body),
      f(function(_, snip) return snip.captures[1] end),
    }
  ), { condition = in_math }))

-- theorem-like environments (need amsthm definitions in the preamble)

local envs = {
  thm  = "theorem",   lem = "lemma",   prop = "proposition", cor = "corollary",
  defn = "definition", rem = "remark", ex   = "example",     prf = "proof",
}

for trig, env in pairs(envs) do
  add(s(trig, fmta("\\begin{" .. env .. "}\n  <>\n\\end{" .. env .. "}", { i(0) })))
end

return snippets
