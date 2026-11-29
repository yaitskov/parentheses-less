{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/1f0e61e3688e53926a1a5aa749a9a0c487dbb559";
    flake-utils.url = "github:numtide/flake-utils";
    uphack = {
      url = "github:yaitskov/upload-doc-to-hackage";
      flake = false;
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = inputs@{ self, nixpkgs, flake-utils, uphack,  ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        ghcName = "ghc9141";

        sourceFilter = root: with nixpkgs.lib.fileset; toSource {
          inherit root;
          fileset = fileFilter
            (file: file.name == "LICENSE" ||
                   # skip cabal.project.local
                   builtins.any file.hasExt [ "cabal" "hs" "md" "css" ])
            root;
        };
        packageName = "parentheses-less";
        pkgs = nixpkgs.legacyPackages.${system};
        inherit (pkgs.haskell.lib) dontCheck;
        haskellPackages = pkgs.haskell.packages.${ghcName}.extend(final: prev: {
        });
      in {
        packages.default =
            haskellPackages.callCabal2nix packageName (sourceFilter ./.) {};

        devShells = {
          default = pkgs.mkShell {
            buildInputs = [ haskellPackages.haskell-language-server ] ++ (with pkgs; [
              ghcid
              cabal-install
              pandoc
              glibcLocales
              (import uphack { inherit pkgs; })
            ]);

            LOCALE_ARCHIVE = "${pkgs.glibcLocales}/lib/locale/locale-archive";

            inputsFrom = map (__getAttr "env") (__attrValues self.packages.${system});
            shellHook = ''
              export PS1='N$ '
              echo $(dirname $(dirname $(which ghc)))/share/doc > .haddock-ref
            '';
          };
        };
      });
}
