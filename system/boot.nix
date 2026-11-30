{ config, pkgs, lib, ... }:

{
    # ------------------------------------------------- #
    #                       BOOT                        #
    # ------------------------------------------------- #

    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;

    boot.loader = {
        timeout = 5;

        grub = {
            enable = true;
            device = "nodev"; # "nodev" is used for UEFI
            efiSupport = true;
            # useOSProber = true;

            theme = pkgs.stdenv.mkDerivation {
                pname = "LainGrubTheme";
                version = "main";

                src = pkgs.fetchFromGitHub {
                    owner = "uiriansan";
                    repo = "LainGrubTheme";
                    rev = "main";
                    hash = "sha256-gDwNolJ28UQUjE2G2U0bvzh29E9EEiet9SlItbY46IQ=";
                };

                installPhase = ''
                    mkdir -p $out
                    cp -r lain/* $out
                '';
            };
        };

        efi.canTouchEfiVariables = true;
    };

    boot.consoleLogLevel = 3;
    boot.initrd.verbose = false;

    boot.kernelParams = [
        "quiet"
        "splash"
        "rd.udev.log_level=3"
        "rd.systemd.show_status=auto"
    ];

}
