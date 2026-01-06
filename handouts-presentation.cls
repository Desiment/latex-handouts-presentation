% ==============================================================================
% HANDOUTS-PRESENTATION CLASS
% A LaTeX class for typesetting both handouts and slides from the same source
% ==============================================================================

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{handouts-presentation}[2012/08/30 Presentation Class]

% ==============================================================================
% REQUIRED PACKAGES
% ==============================================================================
\RequirePackage{xparse}      % Advanced document command definitions
\RequirePackage{ifthen}      % Conditional commands
\RequirePackage{shellesc}    % Shell escape functionality
\RequirePackage{etoolbox}    % Toolbox for LaTeX programming
\RequirePackage{kvoptions}   % Key-value options for classes/packages
\RequirePackage{luaemptyenv} % Environment that discards its content

% ==============================================================================
% CLASS OPTIONS
% ==============================================================================
\SetupKeyvalOptions{prefix=hp@option@}
\DeclareStringOption{slides}     % Filename for slides output
\DeclareStringOption{handouts}   % Filename for handouts output
\ProcessKeyvalOptions*           % Process the options

% ==============================================================================
% MODE DETECTION AND SETUP
% ==============================================================================

% Boolean flags for different compilation modes
\newif\if@hpmode@main            % Main mode: compiles both slides and handouts
\newif\if@hpmode@handouts        % Handouts-only mode
\newif\if@hpmode@presentation    % Presentation-only mode
\newif\if@hp@base@article        % Whether we're using article as base class

% Initialize flags
\@hpmode@maintrue                 % Start in main mode by default
\@hp@base@articletrue             % Use article as base by default
\@hpmode@handoutsfalse
\@hpmode@presentationfalse

% Store slide and handout filenames from options
\newcommand{\hp@slides@name}{\expandafter\detokenize\expandafter{\hp@option@slides}}
\newcommand{\hp@handouts@name}{\expandafter\detokenize\expandafter{\hp@option@handouts}}

% Determine current compilation mode based on jobname
\ifthenelse{\equal{\jobname}{\hp@handouts@name}}{%
    \@hpmode@mainfalse            % Not in main mode
    \@hpmode@handoutstrue         % In handouts mode
}{}%

\ifthenelse{\equal{\jobname}{\hp@slides@name}}{%
    \@hpmode@mainfalse            % Not in main mode
    \@hpmode@presentationtrue     % In presentation mode
}{}%

% ==============================================================================
% COMMAND DECLARATIONS (will be defined differently per mode)
% ==============================================================================

% Semi-section: appears only in handouts, not indexed or numbered
\NewDocumentCommand{\semisection}{om}{}

% Slide environment (arguments: slide label, slide options)
%\newenvironment{slide}[2][NoLabelName]{}{}

% Summary environment (argument: overlay number)
%\newenvironment{summary}[1][1]{}{}

% Show a specific slide in handouts
% Arguments: [optional width, mandatory label, optional overlay]
\NewDocumentCommand{\ShowSlide}{omO{1}}{}

% Show current slide in handouts (with optional overlay)
\NewDocumentCommand{\ShowThisSlide}{O{1}}{}

% Show previous slide in handouts (with optional overlay)
\NewDocumentCommand{\ShowPreviousSlide}{O{1}}{}

% Slide repetition commands for presentation mode
\NewDocumentCommand{\repeatslide}{O{1}m}{}
\NewDocumentCommand{\repeatoverlay}{m}{}

% ==============================================================================
% GLOBAL COUNTERS AND VARIABLES
% ==============================================================================

\newcounter{SlideNumber}          % Counter for slide numbering

% Token lists for slide tracking
\xdef\SlideLabel{EMPTY}           % Current slide label
\xdef\PreviousSlideLabel{EMPTY}   % Previous slide label

% Length variables for layout
\newlength{\normalparindent}
\newlength{\handoutstext}         % Width for text in handouts
\newlength{\handoutsslide}        % Width for slides in handouts

\setlength{\normalparindent}{\parindent}  % Store default paragraph indent

% ==============================================================================
% UTILITY COMMANDS
% ==============================================================================

% Update slide labels for tracking
\newcommand{\updateslidelabel}[1]{%
    \xdef\PreviousSlideLabel{\SlideLabel}%  % Save current as previous
    \ifthenelse{\equal{#1}{NoLabelName}}{%
        \xdef\SlideLabel{slide\arabic{SlideNumber}}%  % Generate default label
    }{%
        \xdef\SlideLabel{#1}%  % Use provided label
    }%
}

% ==============================================================================
% MAIN MODE: COMPILE BOTH SLIDES AND HANDOUTS
% ==============================================================================
\if@hpmode@main
    % Compile slides and handouts automatically
    \immediate\write18{latexmk -jobname=\hp@slides@name  \space \jobname.tex}%
    \immediate\write18{latexmk -jobname=\hp@handouts@name \space \jobname.tex}%
    
    % Load article class with beamerarticle for abstract handling
    \LoadClassWithOptions{article}
    \RequirePackage{beamerarticle}
    
    % At document start: make title, put abstract, end document
    \AtBeginDocument{\maketitle\putabstract\end{document}}
\fi

% ==============================================================================
% HANDOUTS MODE: ARTICLE-BASED HANDOUTS WITH SLIDE PREVIEWS
% ==============================================================================
\if@hpmode@handouts
    % Load article class with beamerarticle
    \LoadClassWithOptions{article}
    \RequirePackage{beamerarticle}
    \RequirePackage{pgf}  % Required for including slides
    
    % Setup handout layout dimensions
    \AtBeginDocument{%
        \setlength{\handoutstext}{0.5\linewidth}   % Text column width
        \setlength{\handoutsslide}{0.31\linewidth} % Slide column width
    }
    
    % Define semisection for handouts (unnumbered section)
    \DeclareDocumentCommand{\semisection}{om}{%
        \IfNoValueTF{#1}{\section*{#2}}{\section*[#1]{#2}}%
    }
    
    % Show a specific slide in handouts
    \DeclareDocumentCommand{\ShowSlide}{omO{1}}{%
        \noindent%
        \begin{minipage}[t]{\IfNoValueTF{#1}{0.3\linewidth}{#1}}%
            \setlength\fboxsep{0pt}%
            \vspace{0pt}\fbox{\includeslide[width=\linewidth]{#2<#3>}}%
        \end{minipage}%
    }
    
    % Show previous slide in handouts
    \DeclareDocumentCommand{\ShowPreviousSlide}{O{1}}{%
        \ShowSlide{\PreviousSlideLabel}[#1]%
    }
    
    % Slide environment for handouts (content is ignored, only label tracked)
    \emptyenvironment{slide}[2][NoLabelName]{%
        \updateslidelabel{#1}%      % Update slide labels
        \stepcounter{SlideNumber}%  % Increment slide counter
    }{%
        % Body is empty in handouts mode
    }
    
    % Summary environment: shows slide preview alongside text
    \newenvironment{summary}[1][1]{%
        \ShowSlide[\handoutsslide]{\SlideLabel}[#1]%  % Show slide preview
        \hfill%
        \begin{minipage}[t]{\handoutstext}%
            \vspace{.5ex}%
            \setlength{\parindent}{\normalparindent}%  % Restore paragraph indent
            \noindent\ignorespaces%
    }{%
        \end{minipage}%
        \vspace{2ex}%
    }
    
    % Tell beamerarticle which presentation file to use
    \setjobnamebeamerversion{\hp@slides@name}
\fi

% ==============================================================================
% PRESENTATION MODE: BEAMER-BASED SLIDES
% ==============================================================================
\if@hpmode@presentation
    % Load beamer class for presentation
    \LoadClassWithOptions{beamer}
    \@hp@base@articlefalse  % Not using article base in presentation mode
    
    % Slide repetition commands for presentations
    \DeclareDocumentCommand{\repeatslide}{O{1}m}{\againframe<#1>{#2}}
    \DeclareDocumentCommand{\repeatoverlay}{m}{\againframe<#1>{\SlideLabel}}
    
    % Slide environment for presentations
    \newenvironment{slide}[2][NoLabelName]{%
        \updateslidelabel{#1}%      % Update slide labels
        \stepcounter{SlideNumber}%  % Increment slide counter
        \begin{frame}[label=\SlideLabel, #2]%  % Create beamer frame
    }{%
        \end{frame}%
    }
    
    % Summary environment for presentations (content is ignored)
    \emptyenvironment{summary}[1][1]{%
        % Environment is empty in presentation mode
    }{%
        % Body is ignored in presentation mode
    }
\fi

% ==============================================================================
% ABSTRACT HANDLING (for main mode)
% ==============================================================================
\if@hp@base@article
  \RequirePackage{abstract}  % Package for abstract formatting
\fi

% Save original abstract environment
\NewEnvironmentCopy{abstractbase}{abstract}

% Use expl3 for robust sequence handling
\ExplSyntaxOn
	\seq_new:N \g_saved_abstract_seq  % Global sequence for abstract content
	
	% Store abstract content in sequence
	\NewDocumentCommand{\storeabstract}{+m}{%
		\seq_gput_right:Nn\g_saved_abstract_seq{#1}%
	}
	
	% Retrieve abstract content from sequence
	\NewDocumentCommand{\popabstract}{}{%
		\seq_use:Nn\g_saved_abstract_seq{ \par }%
	}
\ExplSyntaxOff

% Redefine abstract environment to store content instead of typesetting
\RenewDocumentEnvironment{abstract}{+b}{%
	\storeabstract{#1}%  % Store abstract content
}{}

% Command to actually typeset the stored abstract
\NewDocumentCommand{\putabstract}{}{%
	\begin{abstractbase}%
		\popabstract%  % Retrieve and typeset abstract
	\end{abstractbase}%
}
