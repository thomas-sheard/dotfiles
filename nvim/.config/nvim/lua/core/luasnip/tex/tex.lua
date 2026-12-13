-- general LaTeX snippets (structure, text formatting, figures, tables).
-- anything mathematical lives in maths.lua.
local ls = require('luasnip')

local s = ls.snippet
local i = ls.insert_node

local as = ls.extend_decorator.apply(s, { snippetType = "autosnippet" })

local fmta = require("luasnip.extras.fmt").fmta

return {

  s("begin", fmta(
  [[
  \begin{<a>}
    <>
  \end{<a>}
  ]], {
    a = i(1, "env"), i(0)
  }, {
    repeat_duplicates = true
  })),

  s("usepackage", fmta(
  [[
  \usepackage{<>}
  ]],
  {
    i(0, "pkg")
  })),

  s("ausepackage", fmta(
  [[
  \usepackage<>{<>}
  ]],
  {
    i(1), i(0, "pkg")
  })),

  s("iverb", fmta(
  [[
  \verb|<>|
  ]],
  {
    i(0)
  }
)),

s("dverb", fmta(
  [[
  \begin{Verbatim}[frame=single, baselinestretch=1, breaklines=true]
  <>
  \end{Verbatim}
  ]],
  {i(0)}
)),

as("*", fmta(
  [[
  \textbf{<>}
  ]],
  {
    i(0)
  }
)),

as("_", fmta(
  [[
  \textit{<>}
  ]],
  {
    i(0)
  }
)),

s("ttt", fmta(
  [[
  \texttt{<>}
  ]],
  {
    i(0)
  }
)),

s("tsc", fmta(
  [[
  \textsc{<>}
  ]],
  {
      i(0)
  }
)),

s("sec", fmta(
  [[
  \section{<>}
  \label{sec:<>}
  ]],
  {
    i(1), i(0)
  }
)),

s("ssec", fmta(
  [[
  \subsection{<>}
  \label{sec:<>}
  ]],
  {
    i(1), i(0)
  }
)),

s("sssec", fmta(
  [[
  \subsubsection{<>}
  \label{sec:<>}
  ]],
  {
    i(1), i(0)
  }
)),

s("nq", fmta(
  [[
  \newquestion{<>}
  ]],
  {
    i(0)
  }
)),

s("nsq", fmta(
  [[
  \newsubquestion{<>}
  ]],
  {
    i(0)
  }
)),

s("nssq", fmta(
  [[
  \newsubsubquestion{<>}
  ]],
  {
    i(0)
  }
)),

s("img", fmta(
  [[
  \includegraphics[width=<>\linewidth]{<>}
  ]],
  {
    i(1, '\\scalefactor'), i(0, 'path')
  }
)),

s("fig", fmta(
    [[
    \begin{figure}[<>]
      \centering
      <>
      \caption{<>}
      \label{fig:<>}
    \end{figure}
    ]],
    {
      i(1, 'htbp'), i(0), i(2, 'Caption'), i(3, 'label')
    }
  )),

s("subfig", fmta(
    [[
    \begin{subfigure}{<>\textwidth}
      \centering
      <>
      \subcaption{<>}
      \label{subfig:<>}
    \end{subfigure}
    ]],
    {
      i(1, '0.2'), i(0), i(2, 'Subcaption'), i(3, 'label')
    }
  )),


s("tab", fmta(
    [[
    \begin{table}[<>]
      \caption{<>}
      \label{tab:<>}
      \centering
      \begin{<a>}{<>}
        <>
      \end{<a>}
    \end{table}
    ]],
    {
      i(1, 'htbp'), i(2, 'Caption'), i(3, 'label'), a = i(4, 'tabular'), i(5, 'c|c'), i(0)
    }
  )),

}
