{ ... }:
{
  flake.modules.homeManager.desktop =
    { pkgs, config, lib, ... }: 
    let
      cfg = config.styling;
      c = config.lib.stylix.colors;
      # xdg-desktop-portal-gtk (active for the FileChooser) makes Firefox read its
      # light/dark preference from dconf instead of the GTK config files. Stylix
      # only sets this key via its gnome target, which is off on Hyprland, so the
      # portal reports "no preference" and Firefox renders unstyled. Derive the
      # polarity from the scheme background luminance and set the key ourselves.
      # See https://github.com/nix-community/stylix/issues/2071
      isDark =
        (lib.toInt c."base00-rgb-r" + lib.toInt c."base00-rgb-g" + lib.toInt c."base00-rgb-b") < 384;
    in
    {
      options.styling = with lib; {
        fonts =
          let
            fontOption = default: mkOption {
              type = types.submodule {
                options = {
                  package = mkOption { type = types.package; };
                  name = mkOption { type = types.str; };
                };
              };
              inherit default;
            };
          in
          {
            sansSerif = fontOption {
              package = pkgs.dejavu_fonts;
              name = "DejaVu Sans";
            };
            monospace = fontOption {
              package = pkgs.nerd-fonts.fira-code;
              name = "FiraCode Nerd Font Mono";
            };
          };
        
        theme = mkOption {
          type = types.str;
          default = "catppuccin-latte";
        };
    
        wallpaper = mkOption {
          readOnly = true;
          type = types.path;
          default = ../../images/theme-wallpapers/${cfg.theme}.png;
        };
    
        isDark = mkOption {
          readOnly = true;
          type = types.bool;
          default = isDark;
        };
      };
    
      config = {
        stylix = {
          enable = true;
          autoEnable = true;
          base16Scheme = "${pkgs.base16-schemes}/share/themes/${cfg.theme}.yaml";
          image = cfg.wallpaper;
          # Stylix leaves polarity at "either" unless told otherwise, and the
          # targets that care (noctalia's palette variant, foot's colour section
          # name) then guess light. Derived from the scheme so every host agrees.
          polarity = if isDark then "dark" else "light";
          targets = {
            firefox = {
              enable = true;
              profileNames = [ "seb" ];
            };
            wofi.enable = false; # custom style in wofi module
          };
    
          fonts = {
            serif = {
              package = pkgs.dejavu_fonts;
              name = "DejaVu Serif";
            };
    
            sansSerif = cfg.fonts.sansSerif;
            monospace = cfg.fonts.monospace;
    
            emoji = {
              package = pkgs.noto-fonts-color-emoji;
              name = "Noto Color Emoji";
            };
          };
        };
    
        gtk = {
          enable = true;
        };
    
        # mkForce because stylix's gnome target also sets this key (to "default"
        # whenever stylix.polarity isn't explicitly "dark"), which is the root cause.
        dconf.settings."org/gnome/desktop/interface".color-scheme =
          lib.mkForce (if isDark then "prefer-dark" else "prefer-light");
        
        fonts.fontconfig.enable = true;
        home.pointerCursor = {
          enable = true;
          gtk.enable = true;
          package = pkgs.bibata-cursors;
          name = "Bibata-Original-Ice";
          size = 24;
        };
      };
    };
}
