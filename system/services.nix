{ config, pkgs, lib, ... }:

{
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
}