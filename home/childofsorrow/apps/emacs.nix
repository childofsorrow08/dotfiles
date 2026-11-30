{ pkgs, ... }:

{
    programs.emacs = {
        enable = true;
        package = pkgs.emacs-nox;

        extraPackages = epkgs: [
            epkgs.nix-mode
        ];

        extraConfig = ''
            ;; Basic behaviour
            (setq inhibit-startup-screen t)
            (setq make-backup-files nil)
            (setq auto-save-default nil)

            ;; Editing
            (global-font-lock-mode 1)
            (global-display-line-numbers-mode 1)
            (show-paren-mode 1)
            (electric-pair-mode 1)

            (setq-default indent-tabs-mode nil)
            (setq-default tab-width 4)
            (setq require-final-newline t)

            ;; LSP (Eglot is built into Emacs)
            (require 'eglot)

            (add-hook 'c-mode-hook #'eglot-ensure)
            (add-hook 'c++-mode-hook #'eglot-ensure)
            (add-hook 'c-ts-mode-hook #'eglot-ensure)
            (add-hook 'c++-ts-mode-hook #'eglot-ensure)
            (add-hook 'nix-mode-hook #'eglot-ensure)
        '';
    };

}
