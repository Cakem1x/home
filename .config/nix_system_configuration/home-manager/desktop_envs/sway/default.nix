{ config, lib, options, pkgs, ... }:

let
  mod = "Mod4";
  alt = "Mod1";
  lockCommand = "${pkgs.swaylock}/bin/swaylock -f"; # does nothing if already locked
  swaymsg = "${pkgs.sway}/bin/swaymsg";
  wpctlCmd = "${pkgs.wireplumber}/bin/wpctl";
  playerctlCmd = "${pkgs.playerctl}/bin/playerctl";
  brightnessctlCmd = "${pkgs.brightnessctl}/bin/brightnessctl --class=backlight";

  # workspaces with a fixed purpose, all others are just numbers
  workspaces = {
    "1" = "1: term";
    "2" = "2: www";
    "3" = "3: doom";
    "8" = "8: music";
  };
in {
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

  # colors, fonts and wallpaper are set by stylix
  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true; # so that gtk works properly
    systemd = {
      enable = true; # enable sway-session.target
      # PATH: so that apps started by user services (e.g. links opened via portal) are found
      variables = options.wayland.windowManager.sway.systemd.variables.default ++ [ "PATH" ];
    };
    config = {
      modifier = mod;
      terminal = "xdg-terminal-exec";
      menu = "${pkgs.fuzzel}/bin/fuzzel";
      workspaceAutoBackAndForth = true;
      # sway starts on the workspace of the first binding, which would be 10 (Mod4+0) by default
      defaultWorkspace = "workspace number \"${workspaces."1"}\"";
      gaps = {
        inner = 6;
        outer = -6; # cancels out the inner gap at the screen edges, so there are only gaps between windows
      };

      startup = [
        { command = "xdg-terminal-exec"; }
        { command = "firefox"; }
        { command = "emacs"; }
        # a config reload resets the outputs, so let shikane apply its profile again
        { command = "${config.services.shikane.package}/bin/shikanectl reload"; always = true; }
      ];

      input = {
        "type:keyboard" = {
          xkb_layout = "eu,de";
          xkb_variant = ",nodeadkeys";
          xkb_numlock = "enabled";
        };
        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
        };
      };
      output."eDP-1".scale = "1.5";

      bars = [{
        command = "${pkgs.waybar}/bin/waybar";
      }];

      # app_id: wayland apps, class: X11 apps
      assigns = {
        ${workspaces."2"} = [{ app_id = "(?i)^firefox$"; }];
        ${workspaces."3"} = [{ app_id = "(?i)^emacs$"; }];
        ${workspaces."8"} = [{ app_id = "(?i)^spotify$"; } { class = "(?i)^spotify$"; }];
      };
      window = {
        border = 2;
        commands = [
          { criteria.app_id = "(?i)^firefox$"; command = "border none"; }
          { criteria = { app_id = "(?i)^firefox$"; title = "^Picture-in-Picture$"; }; command = "floating enable, sticky enable"; }
          { criteria.app_id = "(?i)qemu"; command = "floating enable"; }
          { criteria.class = "(?i)qemu"; command = "floating enable"; }
          # firefox only inhibits idling itself if it had the keyboard focus
          { criteria.app_id = "(?i)^firefox$"; command = "inhibit_idle fullscreen"; }
          # vlc asks via org.freedesktop.ScreenSaver not to idle, which sway doesn't provide
          { criteria.app_id = "(?i)^(org\\.videolan\\.)?vlc$"; command = "inhibit_idle visible"; }
          { criteria.class = "(?i)^vlc$"; command = "inhibit_idle visible"; }
          { criteria.app_id = "^gsimplecal$"; command = "floating enable, move position 44 ppt 0 ppt"; } # below the clock
          # steam games
          { criteria.class = "^steam_app_"; command = "inhibit_idle focus"; }
          { criteria.app_id = "^gamescope$"; command = "inhibit_idle focus"; }
        ];
      };

      keybindings = lib.mkOptionDefault ({
        "${alt}+Ctrl+l" = "exec ${lockCommand}";

        # Move workspace to another monitor
        "${mod}+Ctrl+h" = "move workspace to output left";
        "${mod}+Ctrl+j" = "move workspace to output down";
        "${mod}+Ctrl+k" = "move workspace to output up";
        "${mod}+Ctrl+l" = "move workspace to output right";

        "${mod}+space" = "input type:keyboard xkb_switch_layout next";
        "Print" = "exec ${config.services.flameshot.package}/bin/flameshot gui";

        # Split orientation
        "${mod}+i" = "splith";
        "${mod}+o" = "splitv";

        # Floating toggles
        "${alt}+Shift+space" = "floating toggle";
        "${alt}+space" = "focus mode_toggle";

        # Audio
        "--locked XF86AudioRaiseVolume" = "exec ${wpctlCmd} set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
        "--locked XF86AudioLowerVolume" = "exec ${wpctlCmd} set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        "--locked XF86AudioMute" = "exec ${wpctlCmd} set-mute @DEFAULT_AUDIO_SINK@ toggle";
        "--locked XF86AudioMicMute" = "exec ${wpctlCmd} set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        "--locked XF86AudioMedia" = "exec ${wpctlCmd} set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        "--locked Pause" = "exec ${wpctlCmd} set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        "--locked XF86AudioPrev" = "exec ${playerctlCmd} previous";
        "--locked XF86AudioPlay" = "exec ${playerctlCmd} play-pause";
        "--locked XF86AudioNext" = "exec ${playerctlCmd} next";

        # Brightness
        "--locked XF86MonBrightnessUp" = "exec ${brightnessctlCmd} set +10%";
        "--locked XF86MonBrightnessDown" = "exec ${brightnessctlCmd} set 10%-";
      } // lib.concatMapAttrs (key: name: {
        "${mod}+${key}" = "workspace number \"${name}\"";
        "${mod}+Shift+${key}" = "move container to workspace number \"${name}\"";
      }) workspaces);
    };
  };

  programs.swaylock.enable = true;
  stylix.targets.swaylock.enable = true;

  services.swayidle = {
    enable = true;
    events = {
      before-sleep = lockCommand;
      after-resume = "${swaymsg} 'output * power on'";
      lock = lockCommand;
    };
    timeouts = [
      {
        timeout = 300;
        command = "${swaymsg} 'output * power off'";
        resumeCommand = "${swaymsg} 'output * power on'";
      }
      {
        timeout = 305;
        command = lockCommand;
      }
      {
        timeout = 900;
        command = "${pkgs.systemd}/bin/systemctl sleep"; # locks via before-sleep
      }
    ];
  };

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
