{ config, pkgs, lib, ... }:

{
    home.packages = with pkgs; [
        # shell basics
        adwaita-fonts
        nerd-fonts.symbols-only  # Symbols Nerd Font — required by Doom Emacs (nerd-icons)

        # CLI util
        imagemagick # do things with images
        ffmpeg # convert/compress videos... and so much more
        pdftk # append / cut pdfs etc.
        docker-compose
        hdparm # check details of disks

        # file viewers
        evince
        feh
        vlc

        # editing
        libreoffice

        # latex
        texliveSmall

        # 3D modeling/printing
        openscad # 3D modeling with code
        #cura # 3D printing (currently broken)

        # Keys / Secrets / Auth
        gnupg
        pinentry-gnome3 # handle secrets

        # other apps
        firefox
        orca-ide # ADE for running parallel coding agents (numtide/llm-agents.nix)
        xournalpp # view pdfs & add text/imgs
        gimp # edit imgs
        pinta # simple img editor (paint like)
        nautilus # file manager
        spotify # music (unfree :( )
    ];

    fonts.fontconfig.enable = true; # make fonts available

    # terminal: stylix themes ghostty (colors, font)
    programs.ghostty.enable = true;

    # central default terminal: launch via `xdg-terminal-exec [cmd]` everywhere,
    # switch terminals by changing the desktop ID here
    xdg.terminal-exec = {
        enable = true;
        settings.default = [ "com.mitchellh.ghostty.desktop" ];
    };
}
