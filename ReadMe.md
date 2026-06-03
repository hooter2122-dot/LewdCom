Intro
This is a mod that extends the features of both LewdComCore, LewdComExpand and Xsoldier. Huge thanks to the original mod authors for motivating me to create this mod.

Mod Features
- Basically the same as the original mod where aliens can have sex with your soldier pawns, but now extended to almost every alien except Archons and Chryssalids (no animations available).
- Added basic consequences after sex. Currently, victims only become unconscious (10%).
- Added an appearance feature. You can now adjust every character’s appearance and abilities without recompiling every time you change something.(Check appearances.ini)
- Panicked soldiers will always have sex with nearby friendly units.
- Added weight support from XSoldier to alien units. As long as you keep them looking like soldiers, the weight system will work.
- Added rescue missions to Council missions, and soldiers now have a chance to get kidnapped at the end of every month. All chances are adjustable.

Soft Requirements
- XSoldier (https://www.loverslab.com/files/file/44646-xsoldier/)
- Barebaremod (you may need to comment out male parts if using XSoldier) 
- A Better ADVENT: War of the Chosen (https://steamcommunity.com/sharedfiles/filedetails/?id=1126623381)
- Bio Division 2 (https://steamcommunity.com/sharedfiles/filedetails/?id=1731235406)
- WOTC_Male_Hair_Pack (If you don't use this mod. Some Alien is gonna bald in my setting) (https://steamcommunity.com/sharedfiles/filedetails/?id=1733669574)

You may not need all of these mods, but I highly recommend using them together since I balanced the mod around them. Some AI may just shoot, sex or skip turns if no ABA or/and BD are installed.

Known Issues
- Transformable units may crash the game. (Possibly caused by my AI changes, but it rarely happens during my playthroughs.)
- Captured soldiers may create duplicated character slots if triggered by my kidnapping system. (Dismiss soldier or let it get kidnap again with the game method will fix this)
- To refresh XSoldier weights, you need to save and reload after starting a mission. The same applies to characters that spawn mid-tactical gameplay.
  (I still haven’t found a way to automatically refresh characters without saving and reloading. Soldier pawns work because their weights are stored directly in the character.)
- Hair may sometimes have visual bugs if you use the randompart function in appearance.ini. Reloading a save usually fixes it.

Future Plans
- I’m still trying to find a safe way to implement more effects without breaking the victim. If I find a safe way to implement afterSexEffect, I may expand it further.
- Add fear effects related to sex.
- Add new animations.
- Add new scenarios and missions.
- might do something about random penis size.

Additional Notes
- For the appearance system, you can directly replace parts in appearance.ini with parts from other mods if you don’t like my settings, or make them random through Resources.ini.
- Weight values are automatically randomized if you do not assign them manually.
- I haven’t tested aliens as female characters yet, but I assume they will always take the attacker position if the animation plays, since I haven’t written support for female attackers yet.
  (Might implement this in the future.)
- You can wear any clothes you want before a mission but when any character involve in a sex scene those character will immediate change to naked parts. A character who has already had sex will remain naked for the rest of the mission.
  This could fit well with adding an arousal function, but since there is currently no safe way to implement afterSexEffect, I haven’t bothered with it yet.
- I’m not a fan of Faceless units, so I set their sex ability priority lower than their standard attack. As a result, they will almost never use the sex ability. Their main purpose is simply to summon BioLost.
- I hope the gameplay is not too hard. I nerfed a lot of things before release.
