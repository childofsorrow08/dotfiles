{ config, pkgs, lib, ... }:

let
    home-manager = builtins.fetchTarball {
        url = "https://github.com/nix-community/home-manager/archive/release-26.05.tar.gz";
    };

    plasma-manager = builtins.fetchTarball {
        url = "https://github.com/nix-community/plasma-manager/archive/trunk.tar.gz";
    };
in

{
    imports = [ 
        ./hardware-configuration.nix
        "${home-manager}/nixos"
    ];

    # ------------------------------------------------- #
    #                       BOOT                        #
    # ------------------------------------------------- #

    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;

    boot.loader = {
        timeout = 5;

        grub = {
            enable = true;
            device = "nodev"; # "nodev" is used for UEFI
            efiSupport = true;
            # useOSProber = true;

            theme = pkgs.stdenv.mkDerivation {
                pname = "LainGrubTheme";
                version = "main";

                src = pkgs.fetchFromGitHub {
                    owner = "uiriansan";
                    repo = "LainGrubTheme";
                    rev = "main";
                    hash = "sha256-gDwNolJ28UQUjE2G2U0bvzh29E9EEiet9SlItbY46IQ=";
                };

                installPhase = ''
                    mkdir -p $out
                    cp -r lain/* $out
                '';
            };
        };

        efi.canTouchEfiVariables = true;
    };
    
    boot.consoleLogLevel = 3;
    boot.initrd.verbose = false;
    
    boot.kernelParams = [
        "quiet"
        "splash"
        "rd.udev.log_level=3"
        "rd.systemd.show_status=auto"
    ];

    # ------------------------------------------------- #
    #                    HOME MANAGER                   #
    # ------------------------------------------------- #

    home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;

        sharedModules = [
            (import "${plasma-manager}/modules")
        ];

        users.childofsorrow = { config, pkgs, ... }: {
            home.username = "childofsorrow";
            home.homeDirectory = "/home/childofsorrow";
            home.stateVersion = "26.05";

            programs.home-manager.enable = true;

            # ----------------------------------------- #
            #                  PACKAGES                 #
            # ----------------------------------------- #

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
                # vscodium # sorry ma boy

                git
                wget
                gnumake
                cmake
                binutils
                lua
                ruby
                dotnet-sdk
                # clang # conflicting with binutils and ima GNU boy
                nasm
                gcc
                fasm

                # LSP servers
                clang-tools # clangd
                nil          # Nix language server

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

            fonts.fontconfig.enable = true;

            # ----------------------------------------- #
            #                    BASH                  #
            # ----------------------------------------- #

            programs.bash = {
                enable = true;

                shellAliases = {
                    ll = "ls -la";
                    rapeimage = "appimage-run";
                    update = "sudo nixos-rebuild switch";

                    econf = "sudo emacs -nw /etc/nixos/configuration.nix";
                    mascdir = "cd /home/childofsorrow/Projects/masquerade";
                };
            };

            # ----------------------------------------- #
            #                    GIT                   #
            # ----------------------------------------- #

            programs.git.enable = true;

            # ----------------------------------------- #
            #                   DIRENV                 #
            # ----------------------------------------- #

            programs.direnv.enable = true;

            # ----------------------------------------- #
            #                   KITTY                  #
            # ----------------------------------------- #

            programs.kitty = {
                enable = true;

                font = {
                    name = "JetBrainsMono Nerd Font";
                    size = 11;
                };

                settings = {
                    confirm_os_window_close = 0;
                    enable_audio_bell = false;
                    update_check_interval = 0;

                    background_opacity = "0.95";
                    window_padding_width = 8;

                    cursor_shape = "block";
                    cursor_blink_interval = 0;

                    scrollback_lines = 10000;
                    mouse_hide_wait = 3;

                    term = "xterm-kitty";
                };

                shellIntegration.enableBashIntegration = true;
            };

            # ----------------------------------------- #
            #                   EMACS                  #
            # ----------------------------------------- #

            programs.emacs = {
                enable = true;
                package = pkgs.emacs-nox;

                extraPackages = epkgs: [
                    epkgs.nix-mode
                ];

                extraConfig = ''
                    ;; Basic behaviour
                    (setq inhibit-startup-screen t)
                    (setq make-backup-files nil)
                    (setq auto-save-default nil)

                    ;; Editing
                    (global-font-lock-mode 1)
                    (global-display-line-numbers-mode 1)
                    (show-paren-mode 1)
                    (electric-pair-mode 1)

                    (setq-default indent-tabs-mode nil)
                    (setq-default tab-width 4)
                    (setq require-final-newline t)

                    ;; LSP (Eglot is built into Emacs)
                    (require 'eglot)

                    (add-hook 'c-mode-hook #'eglot-ensure)
                    (add-hook 'c++-mode-hook #'eglot-ensure)
                    (add-hook 'c-ts-mode-hook #'eglot-ensure)
                    (add-hook 'c++-ts-mode-hook #'eglot-ensure)
                    (add-hook 'nix-mode-hook #'eglot-ensure)
                '';
            };

            # ----------------------------------------- #
            #                  PS2 AUDIO                #
            # ----------------------------------------- #

            systemd.user.services.ps2-sound-setup = {
                Unit = {
                    Description = "PS2 ALSA sound setup";
                    After = [
                        "pipewire.service"
                        "wireplumber.service"
                    ];
                    PartOf = [ "graphical-session.target" ];
                };

                Service = {
                    Type = "oneshot";
                    RemainAfterExit = true;

                    ExecStart = "${pkgs.writeShellScript "ps2-sound-setup" ''
                        set -e

                        ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Front Mic Boost' 0
                        ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Line Boost' 0
                        ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Rear Mic Boost' 0

                        ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Input Source',0 Line
                        ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Input Source',1 Line

                        ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Capture',0 0 cap
                        ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Capture',1 0 nocap
                    ''}";
                };

                Install.WantedBy = [ "graphical-session.target" ];
            };

            systemd.user.services.ps2-loopback = {
                Unit = {
                    Description = "PS2 sound loopback";
                    Requires = [ "ps2-sound-setup.service" ];
                    After = [
                        "ps2-sound-setup.service"
                        "pipewire.service"
                        "wireplumber.service"
                    ];
                    PartOf = [ "graphical-session.target" ];
                };

                Service = {
                    Type = "simple";

                    ExecStart = "${pkgs.pipewire}/bin/pw-loopback -n \"PS2 Line-In Monitor\" -C alsa_input.pci-0000_05_00.6.analog-stereo -P alsa_output.pci-0000_05_00.6.analog-stereo";

                    Restart = "on-failure";
                    RestartSec = 3;
                };

                Install.WantedBy = [ "graphical-session.target" ];
            };

            # ----------------------------------------- #
            #                 KDE PLASMA                #
            # ----------------------------------------- #

            programs.plasma = {
                enable = true;

                shortcuts = {
                    ActivityManager.switch-to-activity-b4c927d2-9205-4b6d-8faa-1100e5d63c24 = [ ];
                    "KDE Keyboard Layout Switcher"."Switch keyboard layout to English (US)" = [ ];
                    "KDE Keyboard Layout Switcher"."Switch keyboard layout to Ukrainian (Windows)" = [ ];
                    "KDE Keyboard Layout Switcher"."Switch to Last-Used Keyboard Layout" = "Meta+Alt+L";
                    "KDE Keyboard Layout Switcher"."Switch to Next Keyboard Layout" = "Alt+Shift";
                    kaccess."Toggle Screen Reader On and Off" = "Meta+Alt+S";
                    kmix.decrease_microphone_volume = "Microphone Volume Down";
                    kmix.decrease_volume = "Volume Down";
                    kmix.decrease_volume_small = "Shift+Volume Down";
                    kmix.increase_microphone_volume = "Microphone Volume Up";
                    kmix.increase_volume = "Volume Up";
                    kmix.increase_volume_small = "Shift+Volume Up";
                    kmix.mic_mute = ["Microphone Mute" "Meta+Volume Mute"];
                    kmix.mute = "Volume Mute";
                    ksmserver."Halt Without Confirmation" = [ ];
                    ksmserver."Lock Session" = ["Meta+L" "Screensaver"];
                    ksmserver."Log Out" = "Ctrl+Alt+Del";
                    ksmserver."Log Out Without Confirmation" = [ ];
                    ksmserver.LogOut = [ ];
                    ksmserver.Reboot = [ ];
                    ksmserver."Reboot Without Confirmation" = [ ];
                    ksmserver."Shut Down" = [ ];
                    kwin."Activate Window Demanding Attention" = "Meta+Ctrl+A";
                    kwin."Cycle Overview" = [ ];
                    kwin."Cycle Overview Opposite" = [ ];
                    kwin."Decrease Opacity" = [ ];
                    kwin."Edit Tiles" = "Meta+T";
                    kwin.Expose = ["Meta+F9" "Ctrl+F9"];
                    kwin.ExposeAll = ["Meta+F10" "Launch (C)" "Ctrl+F10"];
                    kwin.ExposeClass = ["Meta+F7" "Ctrl+F7"];
                    kwin.ExposeClassCurrentDesktop = [ ];
                    kwin."Grid View" = "Meta+G";
                    kwin."Increase Opacity" = [ ];
                    kwin."Kill Window" = "Meta+Ctrl+Esc";
                    kwin."Move Tablet to Next LogicalOutput" = [ ];
                    kwin.MoveMouseToCenter = "Meta+F6";
                    kwin.MoveMouseToFocus = "Meta+F5";
                    kwin.MoveZoomDown = [ ];
                    kwin.MoveZoomLeft = [ ];
                    kwin.MoveZoomRight = [ ];
                    kwin.MoveZoomUp = [ ];
                    kwin.Overview = "Meta+W";
                    kwin."Setup Window Shortcut" = [ ];
                    kwin."Show Desktop" = "Meta+D";
                    kwin."Switch One Desktop Down" = "Meta+Ctrl+Down";
                    kwin."Switch One Desktop Up" = "Meta+Ctrl+Up";
                    kwin."Switch One Desktop to the Left" = "Meta+Ctrl+Left";
                    kwin."Switch One Desktop to the Right" = "Meta+Ctrl+Right";
                    kwin."Switch Window Down" = "Meta+Alt+Down";
                    kwin."Switch Window Left" = "Meta+Alt+Left";
                    kwin."Switch Window Right" = "Meta+Alt+Right";
                    kwin."Switch Window Up" = "Meta+Alt+Up";
                    kwin."Switch to Desktop 1" = ["Meta+F1" "Ctrl+F1"];
                    kwin."Switch to Desktop 10" = [ ];
                    kwin."Switch to Desktop 11" = [ ];
                    kwin."Switch to Desktop 12" = [ ];
                    kwin."Switch to Desktop 13" = [ ];
                    kwin."Switch to Desktop 14" = [ ];
                    kwin."Switch to Desktop 15" = [ ];
                    kwin."Switch to Desktop 16" = [ ];
                    kwin."Switch to Desktop 17" = [ ];
                    kwin."Switch to Desktop 18" = [ ];
                    kwin."Switch to Desktop 19" = [ ];
                    kwin."Switch to Desktop 2" = ["Meta+F2" "Ctrl+F2"];
                    kwin."Switch to Desktop 20" = [ ];
                    kwin."Switch to Desktop 21" = [ ];
                    kwin."Switch to Desktop 22" = [ ];
                    kwin."Switch to Desktop 23" = [ ];
                    kwin."Switch to Desktop 24" = [ ];
                    kwin."Switch to Desktop 25" = [ ];
                    kwin."Switch to Desktop 3" = ["Meta+F3" "Ctrl+F3"];
                    kwin."Switch to Desktop 4" = ["Meta+F4" "Ctrl+F4"];
                    kwin."Switch to Desktop 5" = [ ];
                    kwin."Switch to Desktop 6" = [ ];
                    kwin."Switch to Desktop 7" = [ ];
                    kwin."Switch to Desktop 8" = [ ];
                    kwin."Switch to Desktop 9" = [ ];
                    kwin."Switch to Next Desktop" = [ ];
                    kwin."Switch to Next Screen" = [ ];
                    kwin."Switch to Previous Desktop" = [ ];
                    kwin."Switch to Previous Screen" = [ ];
                    kwin."Switch to Screen 0" = [ ];
                    kwin."Switch to Screen 1" = [ ];
                    kwin."Switch to Screen 2" = [ ];
                    kwin."Switch to Screen 3" = [ ];
                    kwin."Switch to Screen 4" = [ ];
                    kwin."Switch to Screen 5" = [ ];
                    kwin."Switch to Screen 6" = [ ];
                    kwin."Switch to Screen 7" = [ ];
                    kwin."Switch to Screen Above" = [ ];
                    kwin."Switch to Screen Below" = [ ];
                    kwin."Switch to Screen to the Left" = [ ];
                    kwin."Switch to Screen to the Right" = [ ];
                    kwin."Toggle Night Color" = [ ];
                    kwin."Toggle Window Raise/Lower" = [ ];
                    kwin."Walk Through Windows" = ["Meta+Tab" "Alt+Tab"];
                    kwin."Walk Through Windows (Reverse)" = ["Meta+Shift+Tab" "Alt+Shift+Tab"];
                    kwin."Walk Through Windows Alternative" = [ ];
                    kwin."Walk Through Windows Alternative (Reverse)" = [ ];
                    kwin."Walk Through Windows of Current Application" = ["Meta+`" "Alt+`"];
                    kwin."Walk Through Windows of Current Application (Reverse)" = ["Meta+~" "Alt+~"];
                    kwin."Walk Through Windows of Current Application Alternative" = [ ];
                    kwin."Walk Through Windows of Current Application Alternative (Reverse)" = [ ];
                    kwin."Window Above Other Windows" = [ ];
                    kwin."Window Below Other Windows" = [ ];
                    kwin."Window Close" = "Alt+F4";
                    kwin."Window Custom Quick Tile Bottom" = [ ];
                    kwin."Window Custom Quick Tile Left" = [ ];
                    kwin."Window Custom Quick Tile Right" = [ ];
                    kwin."Window Custom Quick Tile Top" = [ ];
                    kwin."Window Fullscreen" = [ ];
                    kwin."Window Grow Horizontal" = [ ];
                    kwin."Window Grow Vertical" = [ ];
                    kwin."Window Lower" = [ ];
                    kwin."Window Maximize" = "Meta+PgUp";
                    kwin."Window Maximize Horizontal" = [ ];
                    kwin."Window Maximize Vertical" = [ ];
                    kwin."Window Minimize" = "Meta+PgDown";
                    kwin."Window Move" = [ ];
                    kwin."Window Move Center" = [ ];
                    kwin."Window No Border" = [ ];
                    kwin."Window On All Desktops" = [ ];
                    kwin."Window One Desktop Down" = "Meta+Ctrl+Shift+Down";
                    kwin."Window One Desktop Up" = "Meta+Ctrl+Shift+Up";
                    kwin."Window One Desktop to the Left" = "Meta+Ctrl+Shift+Left";
                    kwin."Window One Desktop to the Right" = "Meta+Ctrl+Shift+Right";
                    kwin."Window One Screen Down" = [ ];
                    kwin."Window One Screen Up" = [ ];
                    kwin."Window One Screen to the Left" = [ ];
                    kwin."Window One Screen to the Right" = [ ];
                    kwin."Window Operations Menu" = "Alt+F3";
                    kwin."Window Pack Down" = [ ];
                    kwin."Window Pack Left" = [ ];
                    kwin."Window Pack Right" = [ ];
                    kwin."Window Pack Up" = [ ];
                    kwin."Window Quick Tile Bottom" = "Meta+Down";
                    kwin."Window Quick Tile Bottom Left" = [ ];
                    kwin."Window Quick Tile Bottom Right" = [ ];
                    kwin."Window Quick Tile Left" = "Meta+Left";
                    kwin."Window Quick Tile Right" = "Meta+Right";
                    kwin."Window Quick Tile Top" = "Meta+Up";
                    kwin."Window Quick Tile Top Left" = [ ];
                    kwin."Window Quick Tile Top Right" = [ ];
                    kwin."Window Raise" = [ ];
                    kwin."Window Resize" = [ ];
                    kwin."Window Shrink Horizontal" = [ ];
                    kwin."Window Shrink Vertical" = [ ];
                    kwin."Window to Desktop 1" = [ ];
                    kwin."Window to Desktop 10" = [ ];
                    kwin."Window to Desktop 11" = [ ];
                    kwin."Window to Desktop 12" = [ ];
                    kwin."Window to Desktop 13" = [ ];
                    kwin."Window to Desktop 14" = [ ];
                    kwin."Window to Desktop 15" = [ ];
                    kwin."Window to Desktop 16" = [ ];
                    kwin."Window to Desktop 17" = [ ];
                    kwin."Window to Desktop 18" = [ ];
                    kwin."Window to Desktop 19" = [ ];
                    kwin."Window to Desktop 2" = [ ];
                    kwin."Window to Desktop 20" = [ ];
                    kwin."Window to Desktop 21" = [ ];
                    kwin."Window to Desktop 22" = [ ];
                    kwin."Window to Desktop 23" = [ ];
                    kwin."Window to Desktop 24" = [ ];
                    kwin."Window to Desktop 25" = [ ];
                    kwin."Window to Desktop 3" = [ ];
                    kwin."Window to Desktop 4" = [ ];
                    kwin."Window to Desktop 5" = [ ];
                    kwin."Window to Desktop 6" = [ ];
                    kwin."Window to Desktop 7" = [ ];
                    kwin."Window to Desktop 8" = [ ];
                    kwin."Window to Desktop 9" = [ ];
                    kwin."Window to Next Desktop" = [ ];
                    kwin."Window to Next Screen" = "Meta+Shift+Right";
                    kwin."Window to Previous Desktop" = [ ];
                    kwin."Window to Previous Screen" = "Meta+Shift+Left";
                    kwin."Window to Screen 0" = [ ];
                    kwin."Window to Screen 1" = [ ];
                    kwin."Window to Screen 2" = [ ];
                    kwin."Window to Screen 3" = [ ];
                    kwin."Window to Screen 4" = [ ];
                    kwin."Window to Screen 5" = [ ];
                    kwin."Window to Screen 6" = [ ];
                    kwin."Window to Screen 7" = [ ];
                    kwin.disableInputCapture = "Meta+Shift+Esc";
                    kwin.view_actual_size = "Meta+0";
                    kwin.view_zoom_in = ["Meta++" "Meta+="];
                    kwin.view_zoom_out = "Meta+-";
                    mediacontrol.mediavolumedown = [ ];
                    mediacontrol.mediavolumeup = [ ];
                    mediacontrol.nextmedia = "Media Next";
                    mediacontrol.pausemedia = "Media Pause";
                    mediacontrol.playmedia = [ ];
                    mediacontrol.playpausemedia = "Media Play";
                    mediacontrol.previousmedia = "Media Previous";
                    mediacontrol.seekbackwardmedia = "Media Rewind";
                    mediacontrol.seekbackwardmedialong = [ ];
                    mediacontrol.seekforwardmedia = "Media Fast Forward";
                    mediacontrol.seekforwardmedialong = [ ];
                    mediacontrol.stopmedia = "Media Stop";
                    org_kde_powerdevil."Decrease Keyboard Brightness" = "Keyboard Brightness Down";
                    org_kde_powerdevil."Decrease Screen Brightness" = "Monitor Brightness Down";
                    org_kde_powerdevil."Decrease Screen Brightness Small" = "Shift+Monitor Brightness Down";
                    org_kde_powerdevil.Hibernate = "Hibernate";
                    org_kde_powerdevil."Increase Keyboard Brightness" = "Keyboard Brightness Up";
                    org_kde_powerdevil."Increase Screen Brightness" = "Monitor Brightness Up";
                    org_kde_powerdevil."Increase Screen Brightness Small" = "Shift+Monitor Brightness Up";
                    org_kde_powerdevil.PowerDown = "Power Down";
                    org_kde_powerdevil.PowerOff = "Power Off";
                    org_kde_powerdevil.Sleep = "Sleep";
                    org_kde_powerdevil."Toggle Keyboard Backlight" = "Keyboard Light On/Off";
                    org_kde_powerdevil."Turn Off Screen" = [ ];
                    org_kde_powerdevil.powerProfile = ["Battery" "Meta+B"];
                    plasmashell."Slideshow Wallpaper Next Image" = [ ];
                    plasmashell."activate application launcher" = ["Meta" "Alt+F1"];
                    plasmashell."activate task manager entry 1" = "Meta+1";
                    plasmashell."activate task manager entry 10" = [ ];
                    plasmashell."activate task manager entry 2" = "Meta+2";
                    plasmashell."activate task manager entry 3" = "Meta+3";
                    plasmashell."activate task manager entry 4" = "Meta+4";
                    plasmashell."activate task manager entry 5" = "Meta+5";
                    plasmashell."activate task manager entry 6" = "Meta+6";
                    plasmashell."activate task manager entry 7" = "Meta+7";
                    plasmashell."activate task manager entry 8" = "Meta+8";
                    plasmashell."activate task manager entry 9" = "Meta+9";
                    plasmashell.clear-history = [ ];
                    plasmashell.clipboard_action = "Meta+Ctrl+X";
                    plasmashell.cycle-panels = "Meta+Alt+P";
                    plasmashell.cycleNextAction = [ ];
                    plasmashell.cyclePrevAction = [ ];
                    plasmashell.edit_clipboard = [ ];
                    plasmashell."manage activities" = "Meta+Q";
                    plasmashell."next activity" = "Meta+A";
                    plasmashell."previous activity" = "Meta+Shift+A";
                    plasmashell.repeat_action = [ ];
                    plasmashell."show dashboard" = "Ctrl+F12";
                    plasmashell.show-barcode = [ ];
                    plasmashell.show-on-mouse-pos = "Meta+V";
                    plasmashell."switch to next activity" = [ ];
                    plasmashell."switch to previous activity" = [ ];
                    plasmashell."toggle do not disturb" = [ ];
                    "services/org.kde.spectacle.desktop".CurrentMonitorScreenShot = [ ];
                    "services/org.kde.spectacle.desktop".OpenWithoutScreenshot = [ ];
                };

                configFile = {
                    baloofilerc.General.dbVersion = 2;
                    dolphinrc.ExtractDialog."1920x1080 screen: Height" = 540;
                    dolphinrc.ExtractDialog."1920x1080 screen: Width" = 1280;
                    dolphinrc.ExtractDialog."DirHistory[$e]" = "$HOME/Videos/,$HOME/Music/,$HOME/Games/,$HOME/Projects/,$HOME/Pictures/";
                    dolphinrc.General.ViewPropsTimestamp = "2026,11,26,19,43,14.616";
                    dolphinrc.IconsMode.PreviewSize = 80;
                    dolphinrc."KFileDialog Settings"."Places Icons Auto-resize" = false;
                    dolphinrc."KFileDialog Settings"."Places Icons Static Size" = 22;
                    kactivitymanagerdrc.activities.b4c927d2-9205-4b6d-8faa-1100e5d63c24 = "Default";
                    kcminputrc."Libinput/14234/14624/HTLTEK Pulsar 3".PointerAccelerationProfile = 1;
                    kcminputrc.Mouse.cursorSize = 32;
                    kcminputrc.Mouse.cursorTheme = "Windows10Light";
                    kded5rc.Module-browserintegrationreminder.autoload = false;
                    kded5rc.Module-device_automounter.autoload = false;
                    kdeglobals.General.UseSystemBell = true;
                    kdeglobals.General.XftAntialias = true;
                    kdeglobals.General.XftHintStyle = "hintslight";
                    kdeglobals.General.XftSubPixel = "rgb";
                    kdeglobals.General.fixed = "0xProto Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0";
                    kdeglobals.General.font = "0xProto Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0";
                    kdeglobals.General.menuFont = "0xProto Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0";
                    kdeglobals.General.smallestReadableFont = "0xProto Nerd Font,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0";
                    kdeglobals.General.toolBarFont = "0xProto Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0";
                    kdeglobals.Icons.Theme = "Papirus-Dark";
                    kdeglobals.KDE.contrast = 4;
                    kdeglobals.KDE.frameContrast = 0.2;
                    kdeglobals."KFileDialog Settings"."Allow Expansion" = false;
                    kdeglobals."KFileDialog Settings"."Automatically select filename extension" = true;
                    kdeglobals."KFileDialog Settings"."Breadcrumb Navigation" = true;
                    kdeglobals."KFileDialog Settings"."Decoration position" = 2;
                    kdeglobals."KFileDialog Settings"."Show Full Path" = false;
                    kdeglobals."KFileDialog Settings"."Show Inline Previews" = true;
                    kdeglobals."KFileDialog Settings"."Show Preview" = false;
                    kdeglobals."KFileDialog Settings"."Show Speedbar" = true;
                    kdeglobals."KFileDialog Settings"."Show hidden files" = false;
                    kdeglobals."KFileDialog Settings"."Sort by" = "Name";
                    kdeglobals."KFileDialog Settings"."Sort directories first" = true;
                    kdeglobals."KFileDialog Settings"."Sort hidden files last" = false;
                    kdeglobals."KFileDialog Settings"."Sort reversed" = false;
                    kdeglobals."KFileDialog Settings"."Speedbar Width" = 140;
                    kdeglobals."KFileDialog Settings"."View Style" = "Simple";
                    kdeglobals."KShortcutsDialog Settings"."Dialog Size" = "885,480";
                    kdeglobals.WM.activeBackground = "27,80,106";
                    kdeglobals.WM.activeBlend = "255,255,255";
                    kdeglobals.WM.activeFont = "0xProto Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0";
                    kdeglobals.WM.activeForeground = "239,240,241";
                    kdeglobals.WM.inactiveBackground = "8,26,34";
                    kdeglobals.WM.inactiveBlend = "75,71,67";
                    kdeglobals.WM.inactiveForeground = "127,140,141";
                    kiorc.Confirmations.ConfirmDelete = true;
                    kscreenlockerrc.Daemon.Autolock = false;
                    kscreenlockerrc.Daemon.LockOnResume = false;
                    kscreenlockerrc.Daemon.Timeout = 0;
                    kscreenlockerrc."Greeter/Wallpaper/org.kde.image/General".Image = "/home/childofsorrow/Downloads/__satonaka_chie_persona_and_1_more_drawn_by_karma3009__sample-f0a767cb1fbd185f6f3974dc4188ede4.jpg";
                    kscreenlockerrc."Greeter/Wallpaper/org.kde.image/General".PreviewImage = "/home/childofsorrow/Downloads/__satonaka_chie_persona_and_1_more_drawn_by_karma3009__sample-f0a767cb1fbd185f6f3974dc4188ede4.jpg";
                    ksmserverrc.General.loginMode = "emptySession";
                    kwalletrc.Wallet."First Use" = false;
                    kwinrc.Desktops.Id_1 = "35d6a933-45d7-4463-a811-b4e2bd64250a";
                    kwinrc.Desktops.Number = 1;
                    kwinrc.Desktops.Rows = 1;
                    kwinrc.Effect-overview.BorderActivate = 9;
                    kwinrc.Plugins.shakecursorEnabled = false;
                    kwinrc."Tiling/35d6a933-45d7-4463-a811-b4e2bd64250a/8739ea31-afee-4972-9a2b-d7b5dcb972bc".padding = 4;
                    kwinrc."Tiling/35d6a933-45d7-4463-a811-b4e2bd64250a/8739ea31-afee-4972-9a2b-d7b5dcb972bc".tiles = "{\"layoutDirection\":\"horizontal\",\"tiles\":[{\"width\":0.25},{\"width\":0.5},{\"width\":0.25}]}";
                    kwinrc.Xwayland.Scale = 1;
                    kxkbrc.Layout.DisplayNames = ",";
                    kxkbrc.Layout.LayoutList = "us,ua";
                    kxkbrc.Layout.Use = true;
                    kxkbrc.Layout.VariantList = ",winkeys";
                    plasma-localerc.Formats.LANG = "en_US.UTF-8";
                    plasmanotifyrc."Applications/discord".Seen = true;
                    plasmanotifyrc."Applications/org.nicotine_plus.Nicotine".Seen = true;
                    plasmanotifyrc."Applications/org.telegram.desktop".Seen = true;
                    plasmarc.Wallpapers.usersWallpapers = "/home/childofsorrow/Pictures/Anime or game content/Other/Lain The Linux God/Arts/Lain Iwak2ura.jpg";
                    spectaclerc.General.autoSaveImage = true;
                    spectaclerc.General.rememberSelectionRect = "Never";
                    spectaclerc.GuiConfig.quitAfterSaveCopyExport = true;
                    spectaclerc.ImageSave.lastImageSaveLocation = "file:///home/childofsorrow/Pictures/Screenshots/Screenshot_20261126_223326.png";
                    spectaclerc.ImageSave.translatedScreenshotsFolder = "Screenshots";
                    spectaclerc.VideoSave.translatedScreencastsFolder = "Screencasts";
                };

                dataFile = {
                    # ...
                };
            };
        };
    };

    # ------------------------------------------------- #
    #                      USERS                        #
    # ------------------------------------------------- #

    users.users.childofsorrow = {
        isNormalUser = true;
        description = "Vasyl Bilokur";
        extraGroups = [
            "networkmanager"
            "wheel"
        ];
    };

    # ------------------------------------------------- #
    #                      STEAM                        #
    # ------------------------------------------------- #

    # Steam needs NixOS system integration
    programs.steam = {
        enable = true;

        extest.enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;

        extraCompatPackages = with pkgs; [
            proton-ge-bin
        ];

        extraPackages = with pkgs; [
            libXcursor
            libXi
            libXinerama
            libXScrnSaver
            libpng
            libpulseaudio
            libvorbis
            stdenv.cc.cc.lib # Provides libstdc++.so.6
            libkrb5
            keyutils
            # Add other libraries as needed
        ];
    };

    programs.gamemode.enable = true;

    programs.obs-studio = {
        enable = true;

        plugins = with pkgs.obs-studio-plugins; [
            wlrobs
            obs-backgroundremoval
            obs-pipewire-audio-capture
            obs-vaapi #optional AMD hardware acceleration
            obs-gstreamer
            obs-vkcapture
        ];
    };

    programs.appimage = {
        enable = true;
        binfmt = true;
    };

    # SAMBA
    services.samba-wsdd.enable = true;
    services.samba = {
        enable = true;

        settings = {
            global = {
                "server string" = "Games";
                "netbios name" = "nixos-ps2";
                "security" = "user";

                "map to guest" = "Bad User";

                "server min protocol" = "NT1";
                "client min protocol" = "NT1";
                "large readwrite" = "no";
            };

            Games = {
                "path" = "/home/childofsorrow/Games";
                "browseable" = "yes";
                "read only" = "no";
                "guest ok" = "yes";
                "force user" = "childofsorrow";
            };
        };
    };

    # ------------------------------------------------- #
    #                    TIME / LOCALE                  #
    # ------------------------------------------------- #

    time.timeZone = "Europe/Kyiv";
    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
        LC_ADDRESS = "uk_UA.UTF-8";
        LC_IDENTIFICATION = "uk_UA.UTF-8";
        LC_MEASUREMENT = "uk_UA.UTF-8";
        LC_MONETARY = "uk_UA.UTF-8";
        LC_NAME = "uk_UA.UTF-8";
        LC_NUMERIC = "uk_UA.UTF-8";
        LC_PAPER = "uk_UA.UTF-8";
        LC_TELEPHONE = "uk_UA.UTF-8";
        LC_TIME = "uk_UA.UTF-8";
    };

    services.xserver.xkb = {
        layout = "us";
        variant = "";
    };

    # ------------------------------------------------- #
    #                    NETWORKING                    #
    # ------------------------------------------------- #

    networking.networkmanager.enable = true;
    networking.firewall.allowPing = true;

    networking.firewall.allowedTCPPorts = [
        445
        139
    ];

    networking.firewall.allowedUDPPorts = [
        137
        138
    ];

    networking.hostName = "nixosbtw";

    # ------------------------------------------------- #
    #                  SYSTEM UTILITIES                 #
    # ------------------------------------------------- #

    services.fstrim.enable = true;
    services.fwupd.enable = true;

    zramSwap.enable = true;

    programs.nix-ld.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        jack.enable = true;
    };

    # ------------------------------------------------- #
    #                      GRAPHICS                     #
    # ------------------------------------------------- #

    hardware.graphics.enable = true;
    hardware.graphics.enable32Bit = true;

    # ------------------------------------------------- #
    #                      SERVICES                     #
    # ------------------------------------------------- #

    services.dbus.enable = true;
    services.xserver.enable = true;
    services.udisks2.enable = true;
    services.gvfs.enable = true;

    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;
    environment.plasma6.excludePackages = [ 
        pkgs.kdePackages.kate 
    ]; 

    services.flatpak.enable = true;

    # ------------------------------------------------- #
    #                    NIX SETTINGS                   #
    # ------------------------------------------------- #

    nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
    };

    nix.settings.auto-optimise-store = true;
    nixpkgs.config.allowUnfree = true;
    system.stateVersion = "26.05";
}
