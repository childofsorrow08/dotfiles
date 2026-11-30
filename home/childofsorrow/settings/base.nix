{ ... }:

{
    home.username = "childofsorrow";
    home.homeDirectory = "/home/childofsorrow";
    home.stateVersion = "26.05";

    programs.home-manager.enable = true;
    programs.git.enable = true;
    programs.direnv.enable = true;
    fonts.fontconfig.enable = true;
}
