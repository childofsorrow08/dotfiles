{ config, pkgs, lib, ... }:

{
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
}