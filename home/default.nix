{ config, pkgs, lib, ... }:

{
    home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;

        users.childofsorrow = import ./childofsorrow/childofsorrow.nix;
        users.guest = import ./guest/guest.nix;
    };
}
