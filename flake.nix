{
  description = "Tauri dev shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in {
      devShells.${system}.default = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          rustc
          cargo
          gcc
          pkg-config
          wrapGAppsHook4
        ];

        buildInputs = with pkgs; [
          glib
          libsoup_3
          webkitgtk_4_1
          cairo
          pango
          gdk-pixbuf
	  openssl
	  libappimage
	  fuse
	  libayatana-appindicator
        ];
	shellHook = ''
  		  export XDG_DATA_DIRS="$GSETTINGS_SCHEMAS_PATH''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
		  export TAURI_LINUX_AYATANA_APPINDICATOR=1
	'';
      };
    };
}
