{
  inputs,
  self,
  lib,
  ...
}: {
  perSystem = {
    pkgs,
    self',
    ...
  }: {
    packages.alacritty =
      inputs.wrapper-modules.wrappers.alacritty.wrap {
        inherit pkgs;

        settings = {
          env.TERM = "alacritty";

          terminal.shell = {
            program = lib.getExe pkgs.tmux;
            args = [];
          };

          window = {
            opacity = 1.0;
            decorations = "none";
            dynamic_padding = true;
            padding = {
              x = 10;
              y = 10;
            };
          };

          font = {
            normal = {
              family = "GeistMono Nerd Font";
              style = "Regular";
            };
            bold = {
              family = "GeistMono Nerd Font";
              style = "Bold";
            };
            italic = {
              family = "GeistMono Nerd Font";
              style = "Italic";
            };
            size = 13.0;
          };

          colors = {
            primary = {
              background = self.theme.base00;
              foreground = self.theme.base07;
              dim_foreground = self.theme.base03;
              bright_foreground = self.theme.base07;
            };

            cursor = {
              # kitty: cursor_text_color = "background"
              text = "CellBackground";
              cursor = self.theme.base07;
            };

            vi_mode_cursor = {
              text = self.theme.base00;
              cursor = self.theme.base0D;
            };

            selection = {
              text = self.theme.base02;
              background = self.theme.base01;
            };

            normal = {
              black = self.theme.base00;
              red = self.theme.base08;
              green = self.theme.base0B;
              yellow = self.theme.base0A;
              blue = self.theme.base0D;
              magenta = self.theme.base0E;
              cyan = self.theme.base0C;
              # kitty: color7 = base03
              white = self.theme.base03;
            };

            bright = {
              # kitty: color8 = base02
              black = self.theme.base02;
              red = self.theme.base08;
              green = self.theme.base0B;
              yellow = self.theme.base0A;
              blue = self.theme.base0D;
              magenta = self.theme.base0E;
              cyan = self.theme.base0C;
              # kitty: color15 = base03
              white = self.theme.base03;
            };
          };

          cursor = {
            style = {
              shape = "Beam";
              blinking = "On";
            };
            vi_mode_style = {
              shape = "Block";
              blinking = "Off";
            };
          };

          # kitty: enable_audio_bell = "no"
          bell = {
            duration = 0;
            command = "None";
          };

          mouse.hide_when_typing = true;
          scrolling.history = 10000;

          selection.save_to_clipboard = true;

          keyboard.bindings = [
            {
              key = "V";
              mods = "Control|Shift";
              action = "Paste";
            }
            {
              key = "C";
              mods = "Control|Shift";
              action = "Copy";
            }
          ];
        };
      };
  };
}
