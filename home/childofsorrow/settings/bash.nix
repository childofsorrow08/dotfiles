{ ... }:

{
    programs.bash = {
        enable = true;

        shellAliases = {
            ll = "ls -la";
            rapeimage = "appimage-run";
            update = "sudo nixos-rebuild switch";

            econf = "sudo emacs -nw /etc/nixos/configuration.nix";
            mascdir = "cd /home/childofsorrow/Projects/masquerade";
        };
    };

}
