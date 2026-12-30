{ config, lib, pkgs, ... }:

{
  imports = [ ./sway.nix ]; # sway itself, locking and idling

  home.packages = with pkgs; [
    brightnessctl
    wdisplays # GUI for display setup
    pavucontrol # GUI to control sound input and output
    playerctl # control playback (e.g. spotify, vlc)
    fuzzel # run applications
    waybar
    bluetui
    gsimplecal # calendar popup, opened by clicking on waybar's clock
    networkmanagerapplet
    nerd-fonts.symbols-only # used in waybar
  ];

  fonts.fontconfig.enable = true; # make installed fonts discoverable

  services.mako = {
    enable = true;
    settings.default-timeout = 3000; # ms
  };
  services.blueman-applet.enable = true;
  services.network-manager-applet.enable = true;
  xsession.preferStatusNotifierItems = true; # waybar only shows this kind of tray icons (e.g. for nm-applet)

  # Applies saved monitor layouts. The profiles are in ~/.config/shikane/config.toml instead of nix,
  # so that a new layout can be saved without a rebuild. That file explains how.
  services.shikane.enable = true;

  # screenshots; settings are in ~/.config/flameshot/flameshot.ini, flameshot edits them itself
  services.flameshot.enable = true;

  xdg.configFile."gsimplecal/config".text = ''
    show_timezones = 0
    show_week_numbers = 1
    close_on_unfocus = 1
    mainwindow_decorated = 0
  '';

  # colors come from stylix, prepended to waybar.css
  xdg.configFile."waybar/config".source = ./waybar.json;
  xdg.configFile."waybar/style.css".text =
    lib.concatStrings (lib.mapAttrsToList (name: color: "@define-color ${name} ${color};\n")
      (lib.getAttrs (map (n: "base0${n}") (lib.stringToCharacters "0123456789ABCDEF"))
        config.lib.stylix.colors.withHashtag))
    + builtins.readFile ./waybar.css;
}
