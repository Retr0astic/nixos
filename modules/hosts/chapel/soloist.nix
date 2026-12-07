{
  # Spotify Soloist: a headless Spotify Connect device named "chapel".
  #
  # The API key stays out of the store and git. Put it in
  # ~/.config/soloist/env as SOLOIST_API_KEY=..., mode 600.
  flake.modules.homeManager.chapel = {
    lib,
    pkgs,
    ...
  }: let
    soloist = pkgs.stdenv.mkDerivation {
      pname = "spotify-soloist";
      version = "2.0.0.7";

      # Spotify keeps this URL fixed and swaps the archive behind it. A build
      # expires after 90 days, so a hash mismatch here means a new release:
      #   nix store prefetch-file https://soloist-builds.spotifycdn.com/soloist_release_x86_64.tar.gz
      src = pkgs.fetchurl {
        url = "https://soloist-builds.spotifycdn.com/soloist_release_x86_64.tar.gz";
        hash = "sha256-t0WP8kNPxuUkIoZ3369TlKgXuVC+rLHW+Fw4ZkGAUfg=";
      };
      sourceRoot = ".";

      nativeBuildInputs = [pkgs.autoPatchelfHook];
      # The binary links libatomic. It loads libpulse with dlopen, so
      # runtimeDependencies puts it on the RPATH. PipeWire serves it
      # through pipewire-pulse.
      buildInputs = [pkgs.stdenv.cc.cc.lib];
      runtimeDependencies = [pkgs.libpulseaudio];

      installPhase = ''
        runHook preInstall
        install -Dm755 soloist $out/bin/soloist
        runHook postInstall
      '';

      meta = {
        description = "Headless Spotify Connect client";
        homepage = "https://developer.spotify.com/documentation/soloist";
        license = lib.licenses.unfree;
        platforms = ["x86_64-linux"];
        mainProgram = "soloist";
        sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      };
    };
  in {
    home.packages = [soloist];

    systemd.user.services.soloist = {
      Unit = {
        Description = "Spotify Soloist (Spotify Connect device)";
        After = ["pipewire.service" "pipewire-pulse.service"];
        Wants = ["pipewire.service" "pipewire-pulse.service"];
        ConditionPathExists = "%h/.config/soloist/env";
      };
      Service = {
        EnvironmentFile = "%h/.config/soloist/env";
        ExecStart = "${lib.getExe soloist} -n chapel -k \${SOLOIST_API_KEY}";
        Restart = "on-failure";
        RestartSec = 5;
      };
      Install.WantedBy = ["default.target"];
    };
  };
}
