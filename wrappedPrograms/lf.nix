{
  inputs,
  lib,
  self,
  ...
}: {
  perSystem = {pkgs, ...}: let
    colors = import ./lf/_colors.nix {
      inherit lib;
      themeNoHash = self.themeNoHash;
    };

    previewer = pkgs.writeShellApplication {
      name = "lf-preview";
      runtimeInputs = with pkgs; [bat gnutar unzip];
      text = builtins.readFile ./lf/preview.sh;
    };

    conf =
      pkgs.writeText "lfrc"
      ''
        set reverse true
        set preview true
        set previewer ${lib.getExe previewer}
        set hidden true
        set drawbox true
        set icons true
        set ignorecase true

        set promptfmt "${colors.promptFmt}"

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
        map \` mark-load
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
        LF_COLORS = colors.lfColors;
        COLORTERM = "truecolor";
      };
      flags = {
        "-config" = "${conf}";
      };
    };
  };
}
