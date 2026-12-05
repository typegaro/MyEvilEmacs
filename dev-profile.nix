# Package set for the Linux launchers in flake.nix.
{ pkgs ? import <nixpkgs> { } }:

let
  withGrammars = package: package.pkgs.withPackages (epkgs: [
    (epkgs.treesit-grammars.with-grammars (grammars: with grammars; [
      tree-sitter-go
      tree-sitter-javascript
      tree-sitter-lua
      tree-sitter-python
      tree-sitter-rust
      tree-sitter-tsx
      tree-sitter-typescript
    ]))
  ]);
  emacs = withGrammars pkgs.emacs-pgtk;
  emacsWebKit = withGrammars pkgs.emacs31-pgtk;
  tools = with pkgs; [
    cargo
    claude-code
    cmark-gfm
    codex
    gopls
    intelephense
    lua-language-server
    opencode
    pyright
    ripgrep
    rust-analyzer
    rustc
    typescript-language-server
    zls
  ];
  launcher = name: package: pkgs.writeShellScriptBin name ''
    export PATH="${pkgs.lib.makeBinPath (tools ++ [ package ])}:$PATH"
    exec ${package}/bin/emacs "$@"
  '';
in
pkgs.buildEnv {
  name = "emacs-dev";
  paths = [
    emacs
    (launcher "emacs-dev" emacs)
    (launcher "emacs-webkit" emacsWebKit)
    pkgs.cmark-gfm
  ];
  pathsToLink = [ "/bin" ];
}
