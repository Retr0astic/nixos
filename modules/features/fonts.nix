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
          # nixpkgs builds this with nodejs_latest and passes npm a flag that
          # Node.js 27 rejects (2026-12-24). Use plain `iosevka` again when
          # the package builds with Node.js 27.
          (iosevka.override {nodejs_latest = nodejs_26;})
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
