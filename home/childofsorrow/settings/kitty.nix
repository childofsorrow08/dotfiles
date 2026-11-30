{ ... }:

{
    programs.kitty = {
        enable = true;

        font = {
            name = "JetBrainsMono Nerd Font";
            size = 11;
        };

        settings = {
            confirm_os_window_close = 0;
            enable_audio_bell = false;
            update_check_interval = 0;

            background_opacity = "0.95";
            window_padding_width = 8;

            cursor_shape = "block";
            cursor_blink_interval = 0;

            scrollback_lines = 10000;
            mouse_hide_wait = 3;

            term = "xterm-kitty";
        };

        shellIntegration.enableBashIntegration = true;
    };

}
