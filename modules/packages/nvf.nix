{
  config,
  inputs,
  ...
}: let
  # The mdformat preset in _nvf/package.nix pulls in mdformat-footnote. Its
  # last release, 0.1.3, does not build with flit-core 4 (nixpkgs, 2026-12-24).
  # The upstream master branch does, and it needs flit-core 4. Remove this
  # overlay when nixpkgs has a later release.
  mdformatFootnote = final: prev: {
    pythonPackagesExtensions =
      prev.pythonPackagesExtensions
      ++ [
        (_: pyprev: {
          mdformat-footnote =
            if prev.lib.versionOlder pyprev.flit-core.version "4"
            then pyprev.mdformat-footnote
            else
              pyprev.mdformat-footnote.overridePythonAttrs {
                version = "0.1.3-unstable-2026-08-31";
                # Later nixpkgs revisions build 0.1.3 with flit-core_3.
                build-system = [pyprev.flit-core];
                src = final.fetchFromGitHub {
                  owner = "executablebooks";
                  repo = "mdformat-footnote";
                  rev = "9a174e4cba089f4b117134a220164bdc20f070fe";
                  hash = "sha256-yLWK/iWLzuvowecCJOdHpzZrgl57PLzCafEm5sL4rvg=";
                };
              };
        })
      ];
  };

  mkNvf = pkgs:
    (inputs.nvf.lib.neovimConfiguration {
      pkgs = pkgs.extend mdformatFootnote;
      modules = [./_nvf/package.nix];
    })
    .neovim;
in {
  # Pull the home-manager side in whenever this module is selected.
  flake.modules.nixos.nvf = {
    home-manager.sharedModules = [config.flake.modules.homeManager.nvf];
  };

  flake.modules.homeManager.nvf = {pkgs, ...}: {
    # This is the user's editor. `vim` in `core` covers root and recovery,
    # so nvf does not belong in systemPackages. It sets viAlias and vimAlias,
    # and the home profile comes first on PATH, so `vim` opens nvf for sree
    # and plain vim for root.
    home.packages = [(mkNvf pkgs)];
  };

  perSystem = {pkgs, ...}: {
    packages.nvf = mkNvf pkgs;
  };
}
