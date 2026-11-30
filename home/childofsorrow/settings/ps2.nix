{ pkgs, ... }:

{
    systemd.user.services.ps2-sound-setup = {
        Unit = {
            Description = "PS2 ALSA sound setup";
            After = [
                "pipewire.service"
                "wireplumber.service"
            ];
            PartOf = [ "graphical-session.target" ];
        };

        Service = {
            Type = "oneshot";
            RemainAfterExit = true;

            ExecStart = "${pkgs.writeShellScript "ps2-sound-setup" ''
                set -e

                ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Front Mic Boost' 0
                ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Line Boost' 0
                ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Rear Mic Boost' 0

                ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Input Source',0 Line
                ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Input Source',1 Line

                ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Capture',0 0 cap
                ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Capture',1 0 nocap
            ''}";
        };

        Install.WantedBy = [ "graphical-session.target" ];
    };

    systemd.user.services.ps2-loopback = {
        Unit = {
            Description = "PS2 sound loopback";
            Requires = [ "ps2-sound-setup.service" ];
            After = [
                "ps2-sound-setup.service"
                "pipewire.service"
                "wireplumber.service"
            ];
            PartOf = [ "graphical-session.target" ];
        };

        Service = {
            Type = "simple";

            ExecStart = "${pkgs.pipewire}/bin/pw-loopback -n \"PS2 Line-In Monitor\" -C alsa_input.pci-0000_05_00.6.analog-stereo -P alsa_output.pci-0000_05_00.6.analog-stereo";

            Restart = "on-failure";
            RestartSec = 3;
        };

        Install.WantedBy = [ "graphical-session.target" ];
    };

}
