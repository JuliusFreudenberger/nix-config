{
  pkgs,
  lib,
  ...
}: {
  environment.systemPackages = with pkgs; [
    typst
    typstyle

    pandoc

    #zotero # Is not cached for 26.05
  ];

}
