{ config, lib, pkgs, ... }:

let
    wallpaperSource = pkgs.fetchFromGitHub {
        owner = "lunik1";
        repo = "nix-wallpaper";
        rev = "f658947fdc9ab85be9003deb26632a464bd41e5d";
        hash = "sha256-WcfoLCZbo32Psw2mP9bF8uHCF50SMAhQFkWq+/+Z9B0=";
    };
    wallpaper = pkgs.callPackage "${wallpaperSource}/pkg" {
        preset = "solarized-light-rainbow";
    };
    # shown by swaylock: dark variant of the wallpaper, with a padlock inside the logo
    lockscreen = with config.lib.stylix.colors.withHashtag; pkgs.runCommandLocal "lockscreen.png" {
        nativeBuildInputs = [ pkgs.imagemagick ];
    } ''
        magick ${wallpaper.override { preset = "solarized-dark-rainbow"; }}/share/wallpapers/nixos-wallpaper.png \
            -fill none -stroke '${base01}' -strokewidth 18 \
            -draw 'path "M 1883,1080 V 1046 A 37,37 0 0 1 1957,1046 V 1080"' \
            -fill '${base01}' -stroke none \
            -draw 'roundrectangle 1855,1070 1985,1160 14,14' \
            -fill '${base06}' \
            -draw 'circle 1920,1106 1920,1117' \
            -draw 'roundrectangle 1915,1106 1925,1136 4,4' \
            $out
    '';
in
{
    programs.swaylock.settings.image = lib.mkForce "${lockscreen}"; # stylix would use the desktop wallpaper

    stylix = {
        enable = true;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/solarized-light.yaml";
        image = "${wallpaper}/share/wallpapers/nixos-wallpaper.png";
        fonts = {
            serif = {
                package = pkgs.adwaita-fonts;
                name = "Adwaita Serif";
            };

            sansSerif = {
                package = pkgs.adwaita-fonts;
                name = "Adwaita Sans";
            };

            monospace = {
                package = pkgs.adwaita-fonts;
                name = "Adwaita Mono";
            };

            sizes.applications = 10; # also used for terminals
        };
        icons = {
            enable = true;
            package = pkgs.papirus-icon-theme;
            light = "Papirus-Light";
            dark = "Papirus-Light"; # stylix uses this one, unless `polarity` is set to light
        };
    };
}
