{ lib, pkgs, ... }:
{
	imports = [ ./common.nix ];

	networking.hostName = "Hephaestus";

	hardware =
	{
		graphics =
		{
			enable = true;
			enable32Bit = true;
		};
		amdgpu.opencl.enable = true;
		enableRedistributableFirmware = true;
		cpu.amd.updateMicrocode = true;
	};

	boot.kernelPackages = pkgs.linuxPackages_latest;

	my.umbriel.output =
	{
		"DP-1" =
		{
			mode = "highest_refresh";
		};

		"DP-2" =
		{
			mode = "highest_refresh";
			position = [0 0];
		};
	};

	my.symlinks =
	[
		{
			source = "/data/appdata/Terraria";
			destination = ".local/share/Terraria";
		}
		{
			source = "/data/appdata/UnityEditor";
			destination = "/home/paczek/Unity/Hub/Editor";
		}
	];
	
	environment.systemPackages = with pkgs; [ deadlock-mod-manager ];

	my.vscodium.settings.workbench.colorTheme = "Sweet Dracula Monokai";

	my.unreal-engine =
	{
		enable = true;
		enginePath = "/home/paczek/data/appdata/UnrealEngine/Linux_Unreal_Engine_5.7.4";
	};

	my.rider =
	{
		enable = true;
		defaultWrapper = "${pkgs.steam-run}/bin/steam-run";
		ai =
		{
			enable = true;
			contextTokens = 32000;
			ollamaPackage = pkgs.ollama-rocm;
		};
	};
}