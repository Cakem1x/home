{ config, lib, pkgs, username, ... }:

let default_login_session = "${config.programs.sway.package}/bin/sway";
in {
  # Session plumbing: PAM, polkit, XWayland and the portals. The sway config itself comes from
  # home-manager/desktop_envs/sway.
  # Note: the module routes the Inhibit portal to "none". Without this, the gtk portal claims to
  # block idling but doesn't, so firefox never uses sway's working idle-inhibit protocol
  # and the screen locks during videos.
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = [ ]; # user packages are managed by home-manager
  };
  xdg.portal.config.sway."org.freedesktop.impl.portal.Secret" = "gnome-keyring";
  services.gnome.gnome-keyring.enable = true; # stores secrets (e.g. for signal, nextcloud), provides ssh agent

  environment.sessionVariables.NIXOS_OZONE_WL = "1"; # enable wayland for chromium and electron based apps

  # What `systemctl sleep` does; it's called by swayidle and on lid close.
  # Machines that can hibernate override this, see modules/hibernate.nix.
  services.logind.settings.Login = {
    SleepOperation = lib.mkDefault "suspend";
    HandleLidSwitch = "sleep";
    HandleLidSwitchDocked = "ignore"; # allows a closed lid while external monitors are connected
  };

  # login manager
  services.greetd = {
    enable = true;
    settings = {
      initial_session = { # autologin after decrypting hdd
        command = default_login_session;
        user = username;
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --greeting 'Welcome to NixOS!' --asterisks --time --cmd ${default_login_session}";
        user = username;
      };
    };
  };
}
