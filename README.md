# handouts-presentation - LaTeX Class for Combined Slides and Handouts

LaTeX class for typesetting both presentation slides and handouts from a single source.

**Requirements:** LuaLaTeX, latexmk, xparse, ifthen, shellesc, etoolbox, kvoptions, luaemptyenv.

**Installation:** Place `handouts-presentation.cls` in LaTeX path or document folder. You can clone **standalone** branch, where all deps are collected.

## Quick Start

```latex
\documentclass[slides=presentation,handouts=handout]{handouts-presentation}

\title{My Talk}
\author{Author}
\begin{abstract}Summary for handout.\end{abstract}

\begin{document}
\section{Introduction}

\begin{slide}{slide-label}
  Slide content (beamer frame in presentation).
\end{slide}

\begin{summary}
  Handout text appearing alongside slide preview.
\end{summary}

\mode<article>{\section*{Extra notes for handout}}
\end{document}
```

Compile with: `latexmk -shell-escape document.tex`

**Note:** latexmk should use LuaLaTeX. See example on **standalone** branch

Produces two PDFs: `presentation.pdf` (slides) and `handout.pdf`. `document.pdf` will contain only title and abstract.

## Commands

- `\begin{slide}[label]{...}` - slide environment
- `\begin{summary}[overlay]{...}` - handout description
- `\semisection{...}` - section visible only in handout
- `\ShowSlide{label}[overlay]` - insert slide into handout
- `\ShowThisSlide[overlay]`, `\ShowPreviousSlide[overlay]` - show current/previous slide

## Mode Control

```latex
\mode<all>{ ... }    % Both versions
\mode<beamer>{ ... } % Slides only  
\mode<article>{ ... } % Handout only
```

**Note:** Requires `-shell-escape` for automatic compilation. Configure latexmk for LuaLaTeX.

**Version:** 1.0.0 (2024) | **Author:** Des
```
