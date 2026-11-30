{ config, pkgs, lib, ... }:

{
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

