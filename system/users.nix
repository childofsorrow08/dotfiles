{ config, pkgs, lib, ... }:

{
    users.users.childofsorrow = {
        isNormalUser = true;
        description = "Vasyl Bilokur";
        extraGroups = [
            "networkmanager"
            "wheel"
        ];
    };
}