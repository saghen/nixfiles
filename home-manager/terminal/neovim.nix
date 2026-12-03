# Requires cloning nvim config manually
# git clone https://github.com/saghen/nvim ~/.config/nvim
{ inputs, pkgs, config, ... }:
{
  home.sessionVariables.VISUAL = "nvim";
  home.sessionVariables.PAGER = "nvim +Man!";
  home.sessionVariables.SYSTEMD_PAGER = ""; # disable pager

  programs.neovim = {
    enable = true;
    package = inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;

    defaultEditor = true;
    withNodeJs = false;
    withPython3 = false;
    withRuby = false;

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

    initLua = ''
      vim.g.colors = {
        crust = "${config.colors.crust}",
        mantle = "${config.colors.mantle}",
        base = "${config.colors.base}",
        core = "${config.colors.core}",

        surface_0 = "${config.colors.surface-0}",
        surface_1 = "${config.colors.surface-1}",
        surface_2 = "${config.colors.surface-2}",

        overlay_0 = "${config.colors.overlay-0}",
        overlay_1 = "${config.colors.overlay-1}",
        overlay_2 = "${config.colors.overlay-2}",

        subtext_0 = "${config.colors.subtext-0}",
        subtext_1 = "${config.colors.subtext-1}",
        subtext_2 = "${config.colors.subtext-2}",
        text = "${config.colors.text}",

        lavender = "${config.colors.lavender}",
        lavender_dark = "${config.colors.lavender-dark}",

        blue = "${config.colors.blue}",
        blue_dark = "${config.colors.blue-dark}",

        sapphire = "${config.colors.sapphire}",
        sapphire_dark = "${config.colors.sapphire-dark}",

        sky = "${config.colors.sky}",
        sky_dark = "${config.colors.sky-dark}",

        teal = "${config.colors.teal}",
        teal_dark = "${config.colors.teal-dark}",

        green = "${config.colors.green}",
        green_dark = "${config.colors.green-dark}",

        yellow = "${config.colors.yellow}",
        yellow_dark = "${config.colors.yellow-dark}",

        peach = "${config.colors.peach}",
        peach_dark = "${config.colors.peach-dark}",

        maroon = "${config.colors.maroon}",
        maroon_dark = "${config.colors.maroon-dark}",

        red = "${config.colors.red}",
        red_dark = "${config.colors.red-dark}",

        mauve = "${config.colors.mauve}",
        mauve_dark = "${config.colors.mauve-dark}",

        pink = "${config.colors.pink}",

        flamingo = "${config.colors.flamingo}",

        rosewater = "${config.colors.rosewater}",

        cyan = "${config.colors.cyan}",
      }

      require('tuque')
    '';
  };
}
