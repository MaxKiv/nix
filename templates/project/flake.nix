{
  description = "Crackme reverse engineer challenges";

  inputs = {
    personal-flake.url = "github:maxkiv/nix";
    nixpkgs.follows = "personal-flake/nixpkgs";
    flake-utils.url = "github:numtide/flake-utils";
  };

  # Outputs this flake produces
  outputs = {
    self,
    nixpkgs,
    flake-utils,
    ...
  } @ inputs:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = (import nixpkgs) {
        inherit system;
      };
    in {
      # Development shells provided by this flake, to use:
      # nix develop .#default
      devShell = pkgs.mkShell {
        buildInputs = with pkgs; [
          nil # nix LSP
          alejandra # nix Formatter
        ];
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;
    });
}
