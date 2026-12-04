;;; -*- lexical-binding: t; -*-

;; mac:
;; $ brew install rustup
;; $ rustup-init
;; $ rustup component add rust-analyzer

(use-package rustic
  :ensure t
  :hook (rustic-mode . corfu-mode)
  :custom
  (rustic-lsp-client 'eglot)
  (rustic-format-on-save nil)
  (rustic-cargo-use-last-stored-arguments t)
  :config
  (defun dk/rustic-cargo-test-ignored ()
    "Run the test at point with --ignored --nocapture flags."
    (interactive)
    (compile (format "cargo test %s -- --exact --ignored --nocapture"
                     (dk/rust--test-path))))

  (defun dk/rust--goto-test-fn ()
    "Move point to the fn line of the test enclosing point; return its name."
    (beginning-of-line)
    (while (looking-at "[ \t]*#\\[") (forward-line 1))
    (end-of-line)
    (re-search-backward
     "^[ \t]*\\(?:pub[ \t]+\\)?\\(?:async[ \t]+\\)?fn[ \t]+\\([A-Za-z0-9_]+\\)")
    (match-string-no-properties 1))

  (defun dk/rust--test-path ()
    "Full module path of the test fn enclosing point, suitable for --exact."
    (save-excursion
      (let ((name (dk/rust--goto-test-fn))
            (mods '()))
        (save-excursion
          (dolist (open (nth 9 (syntax-ppss)))
            (goto-char open)
            (when (looking-back "mod[ \t]+\\([A-Za-z0-9_]+\\)[ \t]*"
                                (line-beginning-position))
              (push (match-string-no-properties 1) mods))))
        (mapconcat #'identity (append (nreverse mods) (list name)) "::"))))

  (defun dk/rust--clean-output (s)
    "Drop cargo test harness noise from S, trimming surrounding blank lines."
    (let* ((noise (concat "^\\(running [0-9]+ tests?$\\|test result:"
                          "\\|test .* \\.\\.\\. \\(ok\\|ignored\\)$"
                          "\\|\\.$\\)"))
           (blank (lambda (l) (string-match-p "\\`[ \t]*\\'" l)))
           (lines (seq-remove (lambda (l) (string-match-p noise l))
                              (split-string s "\n"))))
      (seq-drop-while blank
                      (nreverse (seq-drop-while blank (nreverse lines))))))

  (defun dk/rust-eval-test-to-comment ()
    "Run the ignored test at point and insert its output below it as comments."
    (interactive)
    (when (buffer-modified-p) (save-buffer))
    (let* ((name (dk/rust--test-path))
           (src (current-buffer))
           (pos (save-excursion (dk/rust--goto-test-fn) (end-of-defun)
                                (copy-marker (point))))
           (out (with-current-buffer (get-buffer-create "*rust-eval*")
                  (erase-buffer) (current-buffer)))
           (err (with-current-buffer (get-buffer-create " *rust-eval-err*")
                  (erase-buffer) (current-buffer))))
      (make-process
       :name "rust-eval" :buffer out :stderr err
       :command (list "cargo" "test" "-q" name "--"
                      "--exact" "--ignored" "--nocapture")
       :sentinel
       (lambda (p _)
         (when (memq (process-status p) '(exit signal))
           (if (/= (process-exit-status p) 0)
               (progn
                 (with-current-buffer out
                   (goto-char (point-max))
                   (insert (with-current-buffer err (buffer-string))))
                 (display-buffer out))
             (when (buffer-live-p src)
               (let ((lines (dk/rust--clean-output
                             (with-current-buffer out (buffer-string)))))
                 (with-current-buffer src
                   (save-excursion
                     (goto-char pos)
                     (while (looking-at "// => .*\n?") (replace-match ""))
                     (dolist (l lines) (insert "// => " l "\n"))))))
             (kill-buffer out))
           (kill-buffer err))))
      (when-let* ((ep (get-buffer-process err)))
        (set-process-query-on-exit-flag ep nil))))
  :bind (:map rustic-mode-map
              ("C-c C-c C-i" . dk/rustic-cargo-test-ignored)
              ("C-c C-c C-x" . dk/rust-eval-test-to-comment)))
