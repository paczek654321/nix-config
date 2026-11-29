{ pkgs, themes, name }:

pkgs.stdenv.mkDerivation
{
	name = name;

	dontUnpack = true;
	dontFixup = true;

	nativeBuildInputs = [ pkgs.rsync ];

	installPhase =
	''
		mkdir -p $out/share/icons/${name}

		${pkgs.lib.concatMapStrings (theme:
		''
			rsync -rl --ignore-existing --chmod=Du+rwx,Fu+rw \
				${theme.package}/share/icons/${theme.name}/ \
				$out/share/icons/${name}/
		'') themes}
	'';
}