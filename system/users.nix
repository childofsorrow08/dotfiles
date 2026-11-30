{ config, pkgs, lib, ... }:

{
    users.users.childofsorrow = {
        isNormalUser = true;
        description = "Vasyl Bilokur";
        hashedPassword = "$6$tSXRkBnRkMx8/WDb$Q6Kyac/B1/j1jkDoSUbZqTdyx0m7lkesWCwbijN.i33X2S7oJ3P/GaibFQzkKrUjFSaUrMR5kyeeuGdyFWoLR1";
        extraGroups = [
            "networkmanager"
            "wheel"
        ];
    };
    
    users.users.guest = {
        isNormalUser = true;
        description = "Guest";
        initialHashedPassword = "";
        extraGroups = [ "networkmanager" ];
    };

    security.pam.services.sddm.allowNullPassword = true;
}
