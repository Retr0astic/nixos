{...}: {
  flake.modules.nixos.audio = {
    # PipeWire clients ask rtkit for realtime threads. Without rtkit, Spotifast
    # and WirePlumber ran with a hard RLIMIT_RTTIME of 0, so Spotifast could not
    # raise it for Soloist and the start failed with EPERM. Only the Hyprland
    # module turned rtkit on before this.
    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      pulse.enable = true;

      # The X11 bell module crashes PipeWire whenever its X display goes away.
      # Umbriel starts Xwayland lazily and restarts it, so PipeWire, and every
      # audio stream with it, died about once a minute.
      extraConfig.pipewire."10-no-x11-bell"."context.properties"."module.x11.bell" = false;
    };
  };
}
