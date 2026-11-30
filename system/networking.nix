{ config, pkgs, lib, ... }:

{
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
}