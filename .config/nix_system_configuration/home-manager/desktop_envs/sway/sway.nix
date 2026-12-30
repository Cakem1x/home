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

  # The image (see style/default.nix) is dark and has a padlock in the center, so
  # that a locked screen doesn't look like an empty desktop.
  programs.swaylock = {
    enable = true;
    settings = with config.lib.stylix.colors; {
      # the ring goes around the padlock
      indicator-radius = 80;
      indicator-thickness = 8;
      inside-color = lib.mkForce "00000000"; # keep the padlock visible while typing
    } // lib.genAttrs [
      # these states show a text, so hide the padlock behind it
      "color" "inside-ver-color" "inside-wrong-color" "inside-clear-color" "inside-caps-lock-color"
    ] (_: lib.mkForce base06-hex)
    // lib.genAttrs [
      "text-color" "text-ver-color" "text-wrong-color" "text-clear-color" "text-caps-lock-color"
    ] (_: lib.mkForce base01-hex);
  };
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
}
