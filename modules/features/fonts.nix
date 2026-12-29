{inputs, ...}: {
  flake.modules.nixos.fonts = let
    lucidglyph = inputs.lucidglyph;
  in
    {pkgs, ...}: let
      lucidglyphConf = pkgs.runCommand "lucidglyph-fontconfig" {} ''
        mkdir -p $out/etc/fonts/conf.d
        for f in ${lucidglyph}/src/modules/fontconfig/*.conf; do
          ln -s "$f" $out/etc/fonts/conf.d/$(basename "$f")
        done
      '';
    in {
      fonts = {
        packages = with pkgs; [
          rubik
          figtree
          jetbrains-mono
          # The upstream release files. Plain `iosevka` does not build with
          # Node.js 27 (nixpkgs, 2026-12-24), and a build with Node.js 26 is
          # not in any cache and takes 80 minutes in CI.
          iosevka-bin
          noto-fonts
          noto-fonts-color-emoji
          nerd-fonts.jetbrains-mono
          comfortaa
        ];

        fontconfig = {
          enable = true;
          confPackages = [lucidglyphConf];
        };
      };

      environment.variables = {
        FREETYPE_PROPERTIES = "autofitter:no-stem-darkening=0 autofitter:darkening-parameters=500,500,1000,500,2500,500,4000,0 cff:no-stem-darkening=0 type1:no-stem-darkening=0 t1cid:no-stem-darkening=0";
        QT_NO_SYNTHESIZED_BOLD = "1";
      };
    };
}
