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
	defaultWrapper = lib.mkOption
	{
		type = lib.types.str;
		default = "";
	};
};

config =
let
	cfg = config.my.rider;
	
	rider = pkgsRider.rider;

	wrappers = cfg.wrappers;
	wrapperNames = map (wrappers: wrappers.name) wrappers;

	desktopFile = pkgs.runCommand "rider" { } (builtins.replaceStrings ["\t"] [""]
	''
		applications="$out/share/applications"
		targetFile="$applications/rider.desktop"
		
		mkdir -p "$applications"
		
		cat "${rider}/share/applications/rider.desktop" > "$targetFile"

		sed -i '/^Exec=/d' "$targetFile"

		cat >> "$targetFile" <<EOF
		Exec=${cfg.defaultWrapper} rider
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
lib.mkIf cfg.enable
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
			destination = "/home/${config.my.user.username}/.config/JetBrains";
		}
	];
};

}