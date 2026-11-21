{
  inputs,
  lib,
  self,
  ...
}: {
  perSystem = {pkgs, ...}: let
    t = self.themeNoHash;

    # Preview script used by lf. Text files are rendered by bat with the
    # Gruvbox Dark theme; common archive formats are listed with their tools.
    previewer = pkgs.writeShellApplication {
      name = "lf-preview";
      runtimeInputs = with pkgs; [
        bat
        gnutar
        unzip
      ];
      text = ''
        file="$1"
        width="''${2:-80}"

        case "$file" in
          *.tar|*.tar.gz|*.tgz|*.tar.xz)
            tar -tf "$file"
            ;;
          *.zip)
            unzip -l "$file"
            ;;
          *)
            bat --color=always \
                --paging=never \
                --style=numbers,changes \
                --theme=gruvbox-dark \
                --terminal-width "$width" \
                "$file" || true
            ;;
        esac
      '';
    };

    # "rrggbb" -> "r;g;b" (decimal, for 24-bit SGR sequences)
    rgb = hex: let
      r = lib.fromHexString (lib.substring 0 2 hex);
      g = lib.fromHexString (lib.substring 2 2 hex);
      b = lib.fromHexString (lib.substring 4 2 hex);
    in "${toString r};${toString g};${toString b}";

    fg = hex: "38;2;${rgb hex}";
    bold = hex: "01;38;2;${rgb hex}";

    byExt = style: map (e: "*.${e}=${style}");

    # Gruvbox colors (same palette as alacritty), exported as LF_COLORS.
    # Format follows https://github.com/gokcehan/lf/blob/master/etc/colors.example
    lfColors = builtins.concatStringsSep ":" (
      [
        "ln=${bold t.base0C}"
        "or=${bold t.base08}"
        "tw=${fg t.base0D}"
        "ow=${fg t.base0D}"
        "st=${bold t.base0D}"
        "di=${bold t.base0D}"
        "pi=${fg t.base0A}"
        "so=${fg t.base0E}"
        "bd=${bold t.base0A}"
        "cd=${bold t.base0A}"
        "su=${bold t.base0B}"
        "sg=${bold t.base0B}"
        "ex=${bold t.base0B}"
        "fi=${fg t.base05}"

        ".git/=${bold t.base0A}"
        ".git*=${fg t.base0A}"
        "*.gitignore=${fg t.base0A}"
      ]
      ++ byExt (bold t.base09) [
        "zip" "gz" "bz2" "xz" "zst" "rar" "7z" "tar" "tgz" "deb" "rpm" "jar" "iso"
      ]
      ++ byExt (fg t.base0E) [
        "jpg" "jpeg" "png" "gif" "bmp" "svg" "webp" "tiff"
        "mp4" "mkv" "webm" "mov" "avi"
      ]
      ++ byExt (fg t.base0C) [
        "mp3" "flac" "ogg" "opus" "wav" "m4a"
      ]
      ++ byExt (fg t.base0A) [
        "md" "org" "txt" "pdf"
      ]
    );

    conf =
      pkgs.writeText "lfrc"
      # bash
      ''
        set reverse true
        set preview true
        set previewer ${lib.getExe previewer}
        set hidden true
        set drawbox true
        set icons true
        set ignorecase true

        set promptfmt "\033[1;${fg t.base0B}m%u@%h\033[0m:\033[1;${fg t.base0D}m%d\033[0m\033[1;${fg t.base07}m%f\033[0m"

        cmd stripspace %stripspace "$f"

        map "\""
        map o
        map d
        map e
        map f
        map . set hidden!
        map D delete
        map p paste
        map dd cut
        map y copy
        map ` mark-load
        map \' mark-load
        cmd open &${pkgs.emacs-pgtk}/bin/emacsclient -r -n "$f" 2>/dev/null || ${pkgs.emacs-pgtk}/bin/emacsclient -c -n -a "" "$f"

        map <enter> open
        map a rename
        map r reload
        map C clear
        map U unselect

        map g~ cd
        map gh cd
        map g/ /
        map gd cd ~/Downloads
        map gt cd /tmp
        map gv cd ~/Videos
        map go cd ~/Documents
        map gc cd ~/.config
        map gn cd ~/.config-nixos
        map gp cd ~/Projects
        map gs cd ~/.local/share
        map gm cd /run/media

        map ee $ ${lib.getExe pkgs.direnv} exec . $EDITOR "$f"
        map e. $ ${lib.getExe pkgs.direnv} exec . $EDITOR .
        map V $ ${lib.getExe pkgs.bat} --paging=always --theme=gruvbox-dark --color=always --style=numbers,changes "$f"

        map <C-d> 5j
        map <C-u> 5k

        setlocal ~/Projects sortby time
        setlocal ~/Projects/* sortby time
        setlocal ~/Downloads/ sortby time
      '';
  in {
    packages.lf = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.lf;
      env = {
        LF_COLORS = lfColors;
        COLORTERM = "truecolor";
      };
      flags = {
        "-config" = "${conf}";
      };
    };
  };
}
