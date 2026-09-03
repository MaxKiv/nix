{pkgs, ...}: {
  # programs.nautilus-open-any-terminal = {
  #   enable = true;
  #   terminal = "alacritty";
  # };

  environment.systemPackages = with pkgs; [
    nautilus
    nautilus-python
    (callPackage ./nautilus-copy-path.nix {})
  ];
  environment.pathsToLink = ["/share/nautilus-python"];

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "alacritty";
  };

  services = {
    # Nautilus previewer
    gnome.sushi.enable = true;
    # Mount, trash, and other functionalities
    gvfs.enable = true;
  };
}
