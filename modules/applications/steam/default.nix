{ config, lib, inputs, pkgs, ... }:
{

options.my.steam.enable = lib.mkEnableOption "Enable Steam";

config = lib.mkIf config.my.steam.enable
{
	my.symlinks =
	[
		{
			source = "/data/appdata/Millennium/plugins";
			destination = ".local/share/millennium/plugins";
		}
		{
			source = "/data/appdata/Millennium/themes";
			destination = ".local/share/Steam/millennium/themes";
		}
		{
			source = "/data/appdata/Millennium/config";
			destination = ".config/millennium";
		}
	];

	programs.steam =
	{
		enable = true;
		package = pkgs.steamWithMillennium;
		extraCompatPackages = [ pkgs.proton-ge-bin ];
	};
};

}