{ pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.fira-code
      noto-fonts-color-emoji
      cantarell-fonts
      (callPackage ./iosevka-nerd { })
    ];
    # Berkeley Mono is installed manually to ~/.local/share/fonts/berkeley-mono-nerd
    fontconfig.defaultFonts.monospace = [
      "BerkeleyMono Nerd Font"
      "Iosevka Custom Nerd Font"
    ];
  };
}
