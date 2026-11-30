{ pkgs, ... }:

{
    home.packages = with pkgs; [
        # Browsers
        firefox-bin
        tor-browser
        google-chrome

        # Communication
        telegram-desktop
        discord

        # Media
        vlc
        nicotine-plus
        cava
        qt6.qtwebsockets
        (python3.withPackages (ps: with ps; [
            websockets
        ]))

        # KDE utilities and desktop applications
        kdePackages.gwenview
        kdePackages.dolphin
        kdePackages.ark
        gparted
        fastfetch

        # Games and game tools
        ppsspp-sdl-wayland
        steam-run
        cue2pops

        (prismlauncher.override {
            additionalPrograms = [ ffmpeg ];

            jdks = [
                graalvmPackages.graalvm-ce
                zulu8
                zulu17
                zulu
            ];
        })

        # Development
        vscode

        git
        wget
        gnumake
        cmake
        binutils
        lua
        ruby
        dotnet-sdk
        nasm
        gcc
        fasm

        # LSP servers
        clang-tools
        nil

        # OS development tools
        grub2
        xorriso
        mtools
        qemu

        # Documents and spellchecking
        libreoffice
        hunspell
        hunspellDicts.uk_UA

        # Filesystems, audio and archives
        exfatprogs
        alsa-utils
        unzip
        p7zip
        zip

        # Fonts
        noto-fonts-color-emoji
        nerd-fonts._0xproto
        nerd-fonts.departure-mono
        nerd-fonts.jetbrains-mono
    ];
}
