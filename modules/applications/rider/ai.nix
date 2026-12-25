{ lib, config, pkgs, ... }:
let
	cfg = config.my.rider.ai;
in
{

imports =
[
	(lib.mkAliasOptionModule [ "my" "rider" "ai" "ollamaPackage" ] [ "services" "ollama" "package" ] )
];

options.my.rider.ai =
{
	enable = lib.mkEnableOption "Enable AI tools for Rider";
	contextTokens = lib.mkOption { type =  lib.types.number; };
};

config = lib.mkIf (config.my.rider.enable && cfg.enable)
{
	services.ollama =
	{
		enable = true;
		home = "/data/appdata/ollama";

		environmentVariables =
		{
			OLLAMA_CONTEXT_LENGTH = toString cfg.contextTokens;
		};
	};

	systemd.services.ollama =
	{
		wantedBy = lib.mkForce [ "graphical.target" ];
		requires = [ "graphical.target" ];
		after = [ "graphical.target" ];
	};

	home-manager.users.${config.my.user.username}.programs.opencode =
	{
		enable = true;
		
		settings =
		{
			websearch.provider = "parallel";

			permissions =
			[
				{
					action = "*";
					resource = "*";
					effect = "ask";
				}
			];

			providers.ollama.models."qwen3.5:latest".limit =
			{
				context =  cfg.contextTokens;
				input = cfg.contextTokens;
          	};

			compaction =
			{
				auto = true;
				keep.tokens = cfg.contextTokens / 3;
				buffer = "20%";
			};
			
  			policies =
			[
				{
					action = "integration.use";
					resource = "opencode";
					effect = "deny";
				}
			];
		};
	};
};

}