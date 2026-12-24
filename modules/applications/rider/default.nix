{lib, config, pkgs, pkgsRider, ...}:
{

options.my.rider =
{
	enable = lib.mkEnableOption "Enable the Rider IDE";
	wrappers = lib.mkOption
	{
		type = lib.types.listOf (lib.types.submodule
		{
			options =
			{
				name = lib.mkOption
				{
					type = lib.types.str;
					description = "Name used for this wrapper in the desktop item";
				};

				wrapper = lib.mkOption
				{
					type = lib.types.str;
					description = "The wrapper command";
				};
			};
		});

		default = [ ];
		description = "Wrappers for Rider which will be exposed as actions in the desktop file";
	};
};

config =
let
	rider = pkgsRider.rider;

	wrappers = config.my.rider.wrappers;
	wrapperNames = map (wrappers: wrappers.name) wrappers;

	desktopFile = pkgs.runCommand "rider" { } (builtins.replaceStrings ["\t"] [""]
	''
		applications="$out/share/applications"
		
		mkdir -p "$applications"
		
		cat "${rider}/share/applications/rider.desktop" > "$applications/rider.desktop"
		cat >> "$applications/rider.desktop" <<EOF
		Actions=${lib.concatStringsSep ";" wrapperNames}
		${lib.concatMapStringsSep "\n" (action:
		''
			[Desktop Action ${action.name}]
			Name=${action.name}
			Exec=${action.wrapper} rider
		'') wrappers}
		EOF
	'');
in
lib.mkIf config.my.rider.enable
{
	environment.systemPackages =
	[
		(pkgs.symlinkJoin
		{
			name = "rider";
			paths = [ desktopFile rider ];
		})
	];

	my.symlinks =
	[
		{
			source = "/data/appdata/JetBrains";
			destination = "/home/paczek/.config/JetBrains";
		}
	];

	my.rider.wrappers =
	[{
		name = "Rider (Steam FHS)";
		wrapper = "${pkgs.steam-run}/bin/steam-run";
	}];
};

}