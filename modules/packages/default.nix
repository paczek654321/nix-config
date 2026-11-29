{ pkgsGit, inputs, ... }:
{

nixpkgs.overlays = 
[
	(final: prev: 
	{
		qt6Packages = prev.qt6Packages //
		{
			qt6ct = inputs.ilya-fedin.packages.${prev.stdenv.hostPlatform.system}.qt6ct;
		};

		piper-git = prev.piper.overrideAttrs (old:
		{
			src = prev.fetchFromGitHub
			{
				owner = "libratbag";
				repo = "piper";
				rev = "452f46ce861948cacdf0f7948964e67a29d027b9";
				hash = "sha256-0PLf8YZmEV1SQcEMEa0fm9GZkrD8jvtNG+iIeqRkJJw=";
			};
		});
		
		libratbag-git = prev.libratbag.overrideAttrs (old:
		{
			src = prev.fetchFromGitHub
			{
				owner = "libratbag";
				repo = "libratbag";
				rev = "03afbe49f30a4fd18d830530685804eb3bd57c39";
				hash = "sha256-vlo3RfpLJQTw7P5Bmopl8vi4nDrY9OwNM6tVja+scq8=";
			};
		});

		godotPackages_4_5 = prev.godotPackages_4_5 //
		{
			godot = prev.godotPackages_4_5.godot.overrideAttrs (old:
			{
				src = prev.fetchFromGitHub
				{
					owner = "paczek654321";
					repo = "godot";
					rev = "9eac3aebce158d1d745064fa858e652d4d5ebad6";
					hash = "sha256-nvvGi7Ukny+l85h0v6fElpx0JgehCw/EIfsKansRFY0=";
				};
			});

			godot-mono = final.godotPackages_4_5.godot.override
			{
				withMono = true;
			};

			export-template = final.godotPackages_4_5.godot.export-template;
			export-template-mono = final.godotPackages_4_5.godot-mono.export-template;
		};

		# Fixes il2cpp related issues
		unityhub = (prev.unityhub.override
		{
			extraPkgs = p: [ p.ncurses ];
		}).overrideAttrs (old:
		{
			postInstall = (old.postInstall or "") +
			''
				sed -i '1i export LD_LIBRARY_PATH=/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}' \
  					"$out/opt/unityhub/unityhub"
			'';
		});
		
		jetbrains = prev.jetbrains //
		{
			rider = pkgsGit.jetbrains.rider;
			rider-icons = prev.runCommand "rider-icons" {} ''
				mkdir -p $out/share
				ln -s ${pkgsGit.jetbrains.rider}/share/icons $out/share/icons
			'';
		};

		beauty-soline = final.callPackage ./_merge-icons.nix
		{
			name = "BeautySoline";

			themes =
			[
				{
					package = final.beauty-solar;
					name = "BeautySolar";
				}
				{
					package = final.beauty-line-icon-theme;
					name = "BeautyLine";
				}
			];
		};

		cool-dark-icons = final.callPackage ./_cool-dark-icons.nix {};
		sours-full-color = final.callPackage ./_sours-full-color.nix {};
		beauty-solar = final.callPackage ./_beauty-solar.nix {};
		soundux = final.callPackage ./_soundux.nix {};
		recolor-icons = final.callPackage ./_recolor-icons.nix {};
	})
];

}