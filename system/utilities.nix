{ config, pkgs, lib, ... }:

{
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
}