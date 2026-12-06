{config, pkgs, ...}: {
  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      package = pkgs.gnome-themes-extra;
      name = "Adwaita-dark";
    };
    iconTheme = {
      name = "Arc";
      package = pkgs.arc-icon-theme;
    };
    gtk4.theme = null;
  };
}
