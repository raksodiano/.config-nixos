{
  lib,
  themeNoHash,
}: let
  t = themeNoHash;

  # "rrggbb" -> "r;g;b" (decimal, for 24-bit SGR sequences)
  rgb = hex: let
    r = lib.fromHexString (lib.substring 0 2 hex);
    g = lib.fromHexString (lib.substring 2 2 hex);
    b = lib.fromHexString (lib.substring 4 2 hex);
  in "${toString r};${toString g};${toString b}";

  fg = hex: "38;2;${rgb hex}";
  bold = hex: "01;38;2;${rgb hex}";

  byExt = style: map (e: "*.${e}=${style}");
  promptFmt = "\\033[1;${fg t.base0B}m%u@%h\\033[0m:\\033[1;${fg t.base0D}m%d\\033[0m\\033[1;${fg t.base07}m%f\\033[0m";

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
      "zip"
      "gz"
      "bz2"
      "xz"
      "zst"
      "rar"
      "7z"
      "tar"
      "tgz"
      "deb"
      "rpm"
      "jar"
      "iso"
    ]
    ++ byExt (fg t.base0E) [
      "jpg"
      "jpeg"
      "png"
      "gif"
      "bmp"
      "svg"
      "webp"
      "tiff"
      "mp4"
      "mkv"
      "webm"
      "mov"
      "avi"
    ]
    ++ byExt (fg t.base0C) [
      "mp3"
      "flac"
      "ogg"
      "opus"
      "wav"
      "m4a"
    ]
    ++ byExt (fg t.base0A) [
      "md"
      "org"
      "txt"
      "pdf"
    ]
  );
in {
  inherit lfColors promptFmt;
}
