{pkgs, ...}: {
  programs.appimage.enable = true; # appimage-run
  programs.appimage.binfmt = true; # registers appimage-run as interpreter for appimages
  # NOTE: optionally override package available to appimages
  # programs.appimage.package = pkgs.appimage-run.override {
  #   extraPkgs = pkgs: [
  #     pkgs.python312
  #   ];
  # };
}
