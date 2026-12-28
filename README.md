# NOTICE: 
RealUniform is based off screenshots I made in early 2023 for Mud and Blood that showed more uniforms from real life for the game. I am pleased at how far Codex got, it went a lot farther than I expected it would. I think the current version as I write this has almost 200 different fully animated uniforms for all the troop types, for the Americans in classic and campaign you can set your look to the 101st, 82nd, Air Corps, 29th in several variants of garb, normal infantry, and all of this on top of having their own winter sets and variety of summer sets. The Germans are even more varied like they were in real life at the point of 1944, splittertarn for Heer that increases based on how late the war has progressed, M43 jackets for Volksgrenadiers, redone overhead helmet sprites, completely redone dead sprites (and it works with Mud and Gore flawlessly). It's way too much to list, even the Modoptions and wardrobe configuration that came with 0.1.0 here is a lot to get through, but it's always better to have more than less when it comes to customization. If you want your guys to look like the 82nd, go ahead and set it in your squad appearance. Want them to look the way they are technically in the game? Set it to actual units. Pop-up boxes like the old Mud and Blood is featured here, showing what soldier is on the screen when you hover over it, which is important because you can't rely on their actual appearance all the time, or when it's winter and everyone is wearing white camouflage. The Hakenkreuz is also an available toggle here as well, replacing the Balkenkreuz where applicable for maximum authenticity.

# RealUniform 0.1.0

German and US uniforms for Mud and Blood 1.0 and QuarterMaster 3.2.0 or newer. The mod builds its images in memory. It contains no game files. The Modular Soldiers engine is included under its license, so you can install RealUniform by itself.

## First look

1. Drop RealUniform.zip into QuarterMaster. Enable it in a test profile. If you use German Side, load it first. Load Mud and Gore after RealUniform.
2. Launch the game and press **Ctrl+F7** to open the fitting room. The battle keeps running. You can rebind the shortcut under Controls.
3. Press **Enter** to try the uniform on the displayed unit group. Close the viewer to see it in battle. Save permanent choices in QuarterMaster's Options tab or in Mod Settings.

| Control | Action |
| --- | --- |
| Left / Right | Previous or next uniform |
| Up / Down | Change pose |
| R | Rotate the overhead figure and headgear by 45 degrees |
| Tab | Jump to the next unit group |
| Enter | Try this look for the displayed group until restart |
| Backspace | Clear all temporary trials and use saved choices |
| Esc or Ctrl+F7 | Close |

The middle panel magnifies the helmet contour. The small sprites underneath show approximate game scale. The rifle in the viewer is a guide. In battle the game draws each equipped weapon. The separate browser viewer is for inspection only.

## Saved choices

Pick one look per group or choose Original, Field mix or All seasons. Original hands control back to the previous renderer. Field mix excludes winter garments. All seasons includes all native looks in a group. Both mixes use soldier ID for stable assignments. No weather or season detection is involved. Both US groups can also select any of the seven individual US outfits.

| Group | Default | Catalogue numbers |
| --- | --- | --- |
| Heer | Wehrmacht | 01–07, 27–29, 36 |
| Waffen-SS | Autumn side | 08–14, 22–24, 32–35 |
| Luftwaffe | Field jacket | 25, 30 |
| Volkssturm | M43 field cap | 26, 31 |
| US infantry | M41 jacket / M43 trousers | 15–17, 19–21 |
| US airborne | M42 jumpsuit | 18 |

A temporary trial takes priority over saved settings until you clear it or restart. New fallen soldiers retain the uniform they wore. Live unit names, stats, classes and faction tags are left alone. Dedicated Modular Soldiers variants, including German Side's special US attackers, keep their own art. Include specialists is off by default. It extends regular sets to additional units and can make them harder to identify. Some unit-specific actions, engineer frames, flames and unsupported poses retain their existing art.

## Art and compatibility

Nagare's [German sheet](https://steamcommunity.com/sharedfiles/filedetails/?id=2875069205), Heer + W-SS Uniforms Part 2 and [American sheet](https://steamcommunity.com/sharedfiles/filedetails/?id=2875746759) are the references. Original game art by Urb. The contours, colors and fabric patterns were redrawn for this mod. The photographic compression and small scale of the references leave some details open to interpretation.

[Modular Soldiers](https://github.com/HappiCroco/modular-soldiers) by HappiCroco provides the rig and poses. The included engine is 0.9.0. See LICENSE-Modular-Soldiers.txt for the MIT license with Commons Clause. Use and share this package free of charge.

Tests used LÖVE 11.5 with 36 outfits and 46 poses per outfit, QuarterMaster's input runtime, German Side 0.23.5 costume scripts and simulated Mud and Gore 0.4.0 calls. The Windows game and launcher were unavailable. For live verification, check the launcher Patches tab for unmatched body or frame hooks. In a fresh battle, compare a rifleman at rest, aiming, prone and fallen. If the fitting room opens but the soldiers remain unchanged, check the selected group, specialist options and whether another mod supplies a dedicated variant.
