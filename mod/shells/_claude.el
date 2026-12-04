;;; -*- lexical-binding: t; -*-

(use-package ghostel
  :ensure t
  :config
  (defun dk/ghostel-cjk-font ()
    "Remap the default face to a 2:1 Korean terminal font in ghostel buffers.
Hangul must advance exactly two ASCII cells or ghostel pads the
remainder of the double-width slot, inserting a gap after every
character.  Block elements must ink the full line box or TUI art
drawn with them shows horizontal stripes; Sarasa Term K satisfies
both at 13px (ascii 7px, hangul 14px, block ink = row 17px) while
D2Coding's blocks only cover 12px of its 15px rows.
Install on a new machine with `brew install --cask
font-sarasa-gothic' (full family), or copy just the four
SarasaTermK Regular/Bold/Italic/BoldItalic TTFs from
https://github.com/be5invis/Sarasa-Gothic/releases into
~/Library/Fonts/."
    (cond
     ((find-font (font-spec :family "Sarasa Term K"))
      (face-remap-add-relative 'default :family "Sarasa Term K" :height 130))
     ((find-font (font-spec :family "D2Coding"))
      (face-remap-add-relative 'default :family "D2Coding" :height 130))))
  (add-hook 'ghostel-mode-hook #'dk/ghostel-cjk-font))

(use-package claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el" :rev :newest)
  :bind ("C-c '" . claude-code-ide-menu)
  :custom
  (claude-code-ide-use-side-window nil)
  (claude-code-ide-terminal-backend 'ghostel)
  :config (claude-code-ide-emacs-tools-setup))
