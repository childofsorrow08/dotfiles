{ config, pkgs, lib, ... }:

{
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
}