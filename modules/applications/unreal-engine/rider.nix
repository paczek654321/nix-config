{ lib, config, pkgs, unrealFHS, ... }:
{

config = lib.mkIf (config.my.unreal-engine.enable && config.my.rider.enable)
{
	my.rider.wrappers =
	[{
		name = "Rider (Unreal Engine)";
		wrapper = "${unrealFHS}/bin/unreal-env -c";
	}];
};

}