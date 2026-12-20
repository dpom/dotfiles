{
  inputs,
  config,
  pkgs,
  emacsPackage,
  ...
}:
let
  elispAutofmtCli = pkgs.writeShellScriptBin "elisp-autofmt" ''
    exec ${pkgs.python3}/bin/python3 \
      ${pkgs.emacsPackages.elisp-autofmt}/share/emacs/site-lisp/elpa/elisp-autofmt-${pkgs.emacsPackages.elisp-autofmt.version}/elisp-autofmt.py "$@"
  '';
in
{

  home.packages = with pkgs; [
    alejandra
    aporetic
    babashka
    clj-kondo
    clojure
    clojure-lsp
    cmake
    d2
    elispAutofmtCli
    fd
    ffmpegthumbnailer
    gcc
    gh
    ghostscript
    gnumake
    graphviz
    imagemagick
    just
    libtool
    libxml2
    mediainfo
    mermaid-cli
    msmtp
    neil
    nixd
    nixfmt
    graphql-language-service-cli
    nodejs_24
    pandoc
    plantuml
    poppler
    python3
    ripgrep-all
    rmapi
    sops
    source-code-pro
    sqls
    temurin-bin
    texliveFull
    tree-sitter
    treefmt
    unzip
    uv
    yaml-language-server
    yq
  ];

  programs.emacs = {
    enable = true;
    package = (emacsPackage.override {
      withNativeCompilation = true;
      withTreeSitter = true;
    });
  extraPackages = epkgs: [
      epkgs.clojure-ts-mode
      epkgs.elisp-autofmt
      epkgs.mu4e
      epkgs.pdf-tools
      epkgs.treesit-grammars.with-all-grammars
      epkgs.vterm
    ];
  };

  home.file.".config/emacs/early-init.el" = {
    source = ./early-init.el;
  };

  home.file.".config/emacs/init.el" = {
    source = ./init.el;
  };

  home.file.".config/emacs/templates/templates.eld" = {
    source = ./templates/templates.eld;
  };


  home.file.".config/emacs/elisp" = {
    source = ./elisp;
    recursive = true;
  };

  home.file.".local/bin/emacs-dev" = {
    text = ''
#!/usr/bin/env bash

cd ~/.dotfiles/pkgs/emacs

nix run .#emacs-config -- --init-directory=.
'';
    executable = true;
  };

  home.file.".local/bin/emacs-local" = {
    text = ''
#!/usr/bin/env bash

cd ~/.dotfiles/pkgs/emacs

nix run .#emacs-config -- --init-directory=~/.config/emacs
'';
    executable = true;
  };
}
