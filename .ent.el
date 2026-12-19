;;; .ent.el --- local ent config file -*- lexical-binding: t; -*-

;;; Commentary:

;;; Code:


;; project settings
(setq ent-project-home (file-name-directory (if load-file-name load-file-name buffer-file-name)))
(setq ent-project-name "dotfiles")
(setq ent-clean-regexp ".*~$\\|.*sync-conflict.*$")
(setq org-files '("Config.txt" "Emacs.txt"))
(ent-load-default-tasks)

;; Aux functions

(defun file-parens-balanced-p (file)
  "Return t if FILE has matched parentheses, nil otherwise.
Returns nil if the file does not exist or is not readable."
  (when (and (stringp file) (file-readable-p file))
    (with-temp-buffer
      (insert-file-contents file)
      (condition-case nil
          (progn
            (goto-char (point-min))
            (check-parens)
            t)
        (error nil)))))


;; Tasks

(task "generate"
      :doc "Tangle dotfiles"
      :action (lambda ()
                (dolist (org-file org-files)
                  (ent-log* "- tangle %s" org-file)
                  (org-babel-tangle-file (expand-file-name org-file ent-project-home)))))


(task "verify-init"
      :doc "Check init.el file"
      :action (lambda ()
                (insert  (if (file-parens-balanced-p
                              (expand-file-name "init.el"
                                                (file-name-as-directory (file-name-concat ent-project-home "modules" "home" "emacs"))))
                             "init file ok\n"
                           "init file with syntax error\n"))))



(task "check-emacs"
      :doc "Byte-compile the tangled Emacs config"
      :deps "generate verify-init"
      :action (lambda ()
                (let ((file (expand-file-name "modules/home/emacs/init.el"
                                              ent-project-home))
                      (byte-compile-warnings nil)
                      (forms 0)
                      (errors nil))
                  (with-temp-buffer
                    (insert-file-contents file)
                    (goto-char (point-min))
                    (condition-case err
                        (while (not (eobp))
                          (byte-compile-sexp (read (current-buffer)))
                          (setq forms (1+ forms)))
                      (end-of-file nil)
                      (error (push err errors))))
                  (if errors
                      (error "Emacs config check failed: %S" errors)
                    (insert (format "emacs config ok (%d forms)\n" forms))))))


(task "check-nix"
      :doc "Syntax-check all Nix files"
      :deps "generate"
      :action (concat "cd " ent-project-home
                      " && for f in $(git ls-files '*.nix'); do nix-instantiate --parse \"$f\" > /dev/null || exit 1; done"
                      " && echo 'nix files ok'"))


(task "update-inputs"
      :doc "Update flakes inputs"
      :deps "generate"
      :action "nix flake update")

(task "news"
      :doc "Read home-manager news"
      :action "home-manager news --flake . | cat")


(task "update-opencode-models"
      :doc "Refresh opencode model list from ollama"
      :action (concat "cd " ent-project-home "; ./bin/update-opencode-models --nix"))

(task "update-home"
      :doc "Run home-manager to generate a new version of home config"
      :deps "check-nix check-emacs"
      :action (concat "cd " ent-project-home "; ./bin/update-home"))


(task "update-system"
      :doc "Run nix build to generate a new version of system config"
      :deps "check-nix"
      :action (concat "cd " ent-project-home "; ./bin/update-system $(hostname)"))

(task "nix-clean"
      :doc "Garbage collect in the nix repository"
      :action "df -h / && echo ' ' && nix-collect-garbage && echo ' ' && df -h /")

(task "edit-secrets"
      :doc "Edit secrets file"
      :action "EDITOR=emacsclient sops secrets/secrets.yaml")

(provide '.ent)
;;; .ent.el ends here

;; Local Variables:
;; no-byte-compile: t
;; no-update-autoloads: t
;; End:
