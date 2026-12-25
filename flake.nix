{
  description = "Sree's dendritic NixOS configuration";

  nixConfig = {
    extra-substituters = [
      "https://chapel.cachix.org"
      "https://nvf.cachix.org"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "chapel.cachix.org-1:nYgeMeR39PCh64Y6e2AQH2y9Zph3jShDvTOc4qGqY8U="
      "nvf.cachix.org-1:dSDpAzmzDzAlG7yL9T7nL+iX070q4LzY21CycL7/aOk="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";

    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.caelestia-cli.follows = "caelestia-cli";
      # The GitHub mirror, not git.outfoxxed.me. On 2026-12-25 that server
      # refused an anonymous fetch and broke the daily update. An override
      # replaces the shell's own input entry, so the follow is repeated here.
      inputs.quickshell = {
        url = "github:quickshell-mirror/quickshell";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };

    # Tracked here, not through caelestia-shell's own lock, so the daily
    # update moves it. The shell's lock lags the CLI, and on 2026-10-23 it
    # still pinned a CLI that does not build on current nixpkgs (the
    # setuptools-scm version moved to `env`, caelestia-dots/cli#185).
    caelestia-cli = {
      url = "github:caelestia-dots/cli";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.caelestia-shell.follows = "";
    };

    # end-4's illogical-impulse (Quickshell) packaged for home-manager. Only
    # its packages/qt/fonts sub-modules are used; its dotfiles module is
    # skipped because it overwrites ~/.config wholesale (see
    # modules/shells/end4.nix). `dotfiles` is bumped past the flake's own pin
    # so the session matches a current end-4 install.
    illogical-flake = {
      url = "github:soymou/illogical-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      # Its own quickshell pin does not compile against Qt 6.12.
      inputs.quickshell.follows = "caelestia-shell/quickshell";
      inputs.dotfiles.url = "git+https://github.com/end-4/dots-hyprland?submodules=1";
    };

    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # No nixpkgs follows: the noctalia cachix only has builds for the
    # upstream-pinned nixpkgs.
    luciole.url = "github:noctalia-dev/luciole";

    lucidglyph = {
      url = "github:maximilionus/lucidglyph";
      flake = false;
    };

    zenBrowser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Upstream flake, ahead of nixpkgs. Upstream asks for the nixpkgs follow:
    # the window loads the system GL driver, which needs the same or a newer
    # glibc. No public binary cache exists, so CI builds it from source.
    spotifast = {
      url = "github:crmne/spotifast";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    opends5 = {
      url = "github:LordVicky/OpenDS5/dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [
        flake-parts.flakeModules.modules
        (inputs.import-tree ./modules)
      ];
      systems = ["x86_64-linux"];
    };
}
