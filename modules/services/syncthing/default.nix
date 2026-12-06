{ config, lib, ... }:
let
	username = config.my.user.username;
in
{

imports =
[
	(lib.mkAliasOptionModule [ "my" "syncthing" "devices" ] [ "services" "syncthing" "settings" "devices" ] )
];

options.my.syncthing =
{
	enable = lib.mkEnableOption "Enable syncthing";
	folders = lib.mkOption
	{
		type = lib.types.attrsOf (lib.types.attrsOf lib.types.str);
		description = "Folders to sync";
	};
};

config = lib.mkIf config.my.syncthing.enable
{
	services.syncthing =
	{
		enable = true;
		openDefaultPorts = true;
		user = username;
		dataDir = "/home/${username}";

		key = "/data/appdata/Syncthing/key.pem";
  		cert = "/data/appdata/Syncthing/cert.pem";

		settings =
		let
			deviceList = builtins.attrNames config.services.syncthing.settings.devices;
			folders = config.my.syncthing.folders;
		in
		{
			options.urAccepted = -1;
			folders = lib.attrsets.mapAttrs (name: value: value // { devices = deviceList; id = lib.strings.toLower name; } ) folders;
		};
	};
};

}