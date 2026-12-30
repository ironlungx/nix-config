{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.myhm.nvim;
in
{
  options.myhm.nvim.enable = lib.mkEnableOption "nvim";

  config.home = lib.mkIf cfg.enable {
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };

    packages = with pkgs; [
      neovim # not doing programs.nvim.enable cus home manager complains about init.lua

      zip
      unzip
      lazygit
      gnumake
      ripgrep

      # LSP servers
      inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default
      nixd
      nixfmt
      statix
      stylua
      alejandra
      lua-language-server
      clang-tools
      fixjson
      tree-sitter
      imagemagick
      tinymist

      ty
      ruff
    ];
  };
}
