{ config, pkgs, lib, ... }:

{
    home.packages = with pkgs; [
        steam # games
        quickemu # virtualization
        signal-desktop
        nextcloud-client # sync nextcloud files
    ];

    # start nextcloud with the session (sway doesn't run ~/.config/autostart entries)
    services.nextcloud-client = {
        enable = true;
        startInBackground = true;
    };
}
