;;; -*- lexical-binding: t; -*-

(use-package claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el" :rev :newest)
  :bind ("C-c '" . claude-code-ide-menu)
  :custom (claude-code-ide-use-side-window nil)
  :config (claude-code-ide-emacs-tools-setup))
