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
        ./system/boot.nix
        ./system/graphics.nix
        ./system/networking.nix
        ./system/nix.nix
        ./system/services.nix
        ./system/smb.nix
        ./system/timelocale.nix
        ./system/users.nix
        ./system/utilities.nix
        ./globalapps/appimagerun.nix
        ./globalapps/obs.nix
        ./globalapps/steam.nix
        "${home-manager}/nixos"
    ];

    home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;

        sharedModules = [
            (import "${plasma-manager}/modules")
        ];

        users.childofsorrow = import ./home;
    };
}
