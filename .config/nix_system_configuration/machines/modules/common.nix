# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, username, machine_name, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.trusted-users = [ "root" "${username}" ];
  # binary cache for numtide/llm-agents.nix (claude-code, codex, orca, ...)
  nix.settings.extra-substituters = [ "https://cache.numtide.com" ];
  nix.settings.extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.nvidia.acceptLicense = true;

  networking.hostName = machine_name;

  networking = {
    # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
    # (the default) this is the recommended approach. When using systemd-networkd it's
    # still possible to use this option, but it's recommended to use it in conjunction
    # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
    networkmanager.enable = true; # Easiest to use and most distros use this by default.
    # true would yield names like wlp3s0 instead of wlan0.
    # wlan0 is easier, bc e.g. i3bar cfgs can use the same string over multiple machines.
    # when having multiple interfaces of the same type on a machine, setting this to true might be important to get reproducable names.
    usePredictableInterfaceNames = false;
  };

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_NUMERIC = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_ADDRESS = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
  };

  programs.dconf = { enable = true; };

  security = {
    rtkit.enable = true;
    polkit.enable = true;
    pam.services.swaylock = { }; # fix swaylock - otherwise, unlocking won't work even with correct password
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  services.udisks2.enable = true; # allows mounting (USB) storage devices more easily
  services.printing.enable = true;
  services.avahi = { # discover network printers
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  services.gvfs.enable = true; # dbus daemon that enables mounting samba shares via file managers like Nautilus

  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
  ];

  services = {
    udev = {
      enable = true;
      packages = [ pkgs.gnome-settings-daemon ]; # for tray icons, via gnomeExtensions.appindicator
      extraRules = '' # don't let logitech receiver (i.e. external mouse) wake you from your slumber (suspend)
        ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c548", ATTR{power/wakeup}="disabled"
      '';
    };
  };

  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "disk" "storage" ];
    packages = with pkgs; [ vim ];
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  #programs.ssh.startAgent = true;
  programs.gnupg.agent = { enable = true; };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.05"; # Did you read the comment?
}
