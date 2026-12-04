;;; -*- lexical-binding: t; -*-

(use-package ghostel
  :ensure t
  ;; Match the global `line-spacing' of 8 from _space.el; ghostel
  ;; otherwise forces 0 and its rows look cramped next to every other
  ;; buffer.  Block-character art (the Claude Code logo) gets gaps
  ;; between rows, same as it does in vterm.
  :custom (ghostel-line-spacing 8))
;; Ghostel keeps the default font (Menlo).  Hangul then falls back to a
;; proportional font and gets letter-spaced to fit the 2-cell grid; a
;; 2:1 terminal font fixes that at the cost of a different look — see
;; commit 9f126cd for the working Sarasa Term K setup if wanted again.

(use-package claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el" :rev :newest)
  :bind ("C-c '" . claude-code-ide-menu)
  :custom
  (claude-code-ide-use-side-window nil)
  (claude-code-ide-terminal-backend 'ghostel)
  :config (claude-code-ide-emacs-tools-setup))
