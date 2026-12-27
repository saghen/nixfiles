# Requires cloning nvim config manually
# git clone https://github.com/saghen/nvim ~/.config/nvim
{ inputs, pkgs, lib, ... }:
{
  home.sessionVariables.VISUAL = "nvim";
  home.sessionVariables.PAGER = "nvim +Man!";
  home.sessionVariables.SYSTEMD_PAGER = ""; # disable pager

  # dont generate init.lua
  xdg.configFile."nvim/init.lua".enable = lib.mkForce false;

  programs.neovim = {
    enable = true;
    package = inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
    defaultEditor = true;
    extraPackages = with pkgs; [
      tree-sitter
      websocat # record mic

      # Luarocks
      lua51Packages.luarocks
      lua51Packages.lua

      ## LSPs, formatters, linters
      # NOTE: rust-analyzer is managed by fenix
      efm-langserver
      gopls
      emmylua-ls
      stylua
      nil
      nixfmt
      ruff
      ty
      typescript
      prettierd
    ];
  };
}
