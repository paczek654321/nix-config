{ pkgs }:
let
	name = "recolor-icons";

	python = pkgs.python314.withPackages (ps:
	[
		ps.coloraide
	]);

	launcher = pkgs.writeShellScriptBin name
	''
		exec ${python}/bin/python ${src}/main.py "$@"
	'';

	src = pkgs.fetchFromGitHub
	{
		owner = "paczek654321";
		repo = "PythonRecolorIcons";
		rev = "798e22465362ac335170a603a3c0fc5b5d4b68f3";
		hash = "sha256-onxQhHF7OoHKt7v/k8jZuaR2lNpFB147xX5AKMk6ZEQ=";
	};
in
pkgs.stdenv.mkDerivation
{
	name = name;
	dontUnpack = true;

	installPhase =
	''
		mkdir -p $out/bin
		cp ${launcher}/bin/${name} $out/bin/
	'';
}