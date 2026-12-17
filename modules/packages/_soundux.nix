{ pkgs, lib }:
pkgs.stdenv.mkDerivation
{
	name = "soundux";

	src = pkgs.fetchgit
	{
		url = "https://github.com/paczek654321/Soundux.git";
		rev = "8e72bf4ed7a78a25c02a7062b8dd5d1a002d201a";
		hash = "sha256-C6nY5N7W5rhlu+U5d6H97rtWGxW6VdP6rNyxi5DfIzQ=";
	};

	nativeBuildInputs = with pkgs;
	[
		cmake
		pkg-config
	];

	buildInputs = with pkgs;
	[
		pipewire
		libpulseaudio
		libx11
		libXtst
		gtk3
		webkitgtk_4_1
		libayatana-appindicator
		tl-expected
		openssl
		wayland-scanner
	];

	cmakeFlags =
	[
		"-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
		"-DFETCHCONTENT_SOURCE_DIR_EXPECTED=${pkgs.tl-expected.src}"
		"-DNFD_PORTAL=ON"
	];

	installPhase =
	''
		opt="$out/opt/soundux"
		mkdir -p $opt
		cp -r dist $opt/
		cp $(readlink soundux) $opt/soundux

		mkdir -p $out/bin
		ln -s $opt/soundux $out/bin/

		icons="$out/share/pixmaps"
		mkdir -p $icons
		cp $src/assets/soundux.png $icons/

		apps="$out/share/applications"
		mkdir -p $apps
		cp $src/deployment/soundux.desktop $apps/

		substituteInPlace $apps/soundux.desktop \
			--replace-fail "/opt/soundux/soundux" "soundux"
	'';

	postFixup =
	let
		rpaths = lib.makeLibraryPath (with pkgs; [ pipewire libpulseaudio ]);
	in
	''
		# PipeWire and PulseAudio are dlopen-ed by Soundux, so they do
		# not end up on the RPATH during the build process.
		patchelf --add-rpath "${rpaths}" "$out/opt/soundux/soundux"
	'';
}