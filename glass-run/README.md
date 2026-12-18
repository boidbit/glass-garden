# Glass Run

A glass-breaking run through five made-up worlds of glass and light, made with Godot (4.7.2 for the Play Store build) (separate from the web game, which stays as it is).

The game is played upright, in portrait, with one thumb (720×1280 base; on a tall screen the camera takes a wider angle, about 80 degrees top to bottom, so the way and what stands beside it are not squeezed). You fly forward through halls of glass. Tap to throw heavy iron balls and break the glass before you reach it. No glass takes more than two balls. Running into glass costs balls; when they run out, the run ends. The only sounds are the balls, the glass and calm music, and nothing is written on the screen while you play but the number of balls, which turns red and beats when you are running low. Crystals give balls (five each; a checkpoint door gives ten, and running into glass costs eight): hit them where they stand at the sides, float on islands below the sky, or hang in the way.

## Modes

- **Endless is the game** — no levels: the big button starts the endless run, always from the beginning: when a run is lost it is lost, there is no last spot to go back to (the best distance is all that is kept). It never ends, and it gets harder all the way, in order, simple glass first and never easier than before: faster room after room, thicker and busier glass, one more piece of glass in the long gaps of a room more and more often from the fourth room on, and running into glass costs more (8 balls at first, up to 14). Off the way, where you can see out, strange things turn slowly in the air, more often and stranger the further you go: a great ring, a twisted tower, cubes coming apart, stairs to nowhere, a tower hanging upside down from the sky, a ringed orb, a burst of glass blades, a broken bridge floating in pieces. (The made-by-hand Level 1, First Light, is still in the code but not on the menu.)
- **Endless** — 50 rooms made by hand, 200 m each; a checkpoint door comes every three rooms (600 m, a minute or more), and through each door is a new world: a neon city at night, glass towers over the ocean, a night of aurora lights, a solar city in the dunes and caves of ice, each with its own music. None of them is a real place. Breaking the door is a moment of its own: time slows, the light flares, you are pushed through, and you get ten balls. Every tenth room ends with a great wheel of glass. No room comes twice in a run; after all 50 (10 km) they come again as a remix, faster and the other way round. The rooms are written in `tools/rooms.py`, which checks them and writes `scripts/rooms.gd`.
- **Calm** — slower, with no penalties and unlimited marbles.

## Distance, animals and the monster

- **Distance:** how far you have come (`740 m`, then `1.33 km`) is always shown under the ball count.
- **More balls a throw:** once crystals have earned it, "×2" or "×3" stands beside the ball count (it pops in as it goes up), and the ring round the ball fills on the way to the next. (The three circles that used to stand at the bottom left are gone.)
- **New balls and today's challenge:** every glass animal you bring down in an endless run counts. At 10, 30, 75, 150 and 300 animals a new ball opens (Gold, Ruby, Emerald, Monster, Prism); it is yours at once, and on the title screen you tap the ball to change it. Each day has its own challenge (break so many animals in one run, run so far, or bring down a monster), the same for everyone that day; doing it on days in a row builds a streak. The card at the end of a run says how many animals you brought down, how far the next ball is, and today's challenge.
- **The opening:** every endless run starts by bursting through a wall of glass, two seconds in (14 m): break it with a ball or it bursts on its own as you reach it. Time slows, the light flares and the whole wall flies at you in pieces. It gives no balls.
- **Animals** (wolf, bull, stag, hawk, leaping fish) are what the game is about, so they come from the very start. The first of every run is a glass bull, 52 m in (about seven seconds): the room's own glass is left out for 22 m before it, so you see it charge at you just after the first pane. It is all thin glass (one ball to the head) and falls on the second hit to its legs, so the legs pay off at once. More animals follow every 50 to 100 m. For a new player (best under 2 km) that first bull has glowing rings on its front legs, the same sign as a weak spot: shoot here.
- **Two balls at most:** no animal takes more than two balls. The head breaks the whole animal at once (the monster's head takes two). Any two hits on it, a leg, the body or a cracked head, bring it down: a wolf, bull, stag or monster stumbles and limps on the first hit to a leg and falls over on the second (harmless from then on) and breaks; a hawk or a fish goes at once. It brings the same balls as a head shot.
- **Herds:** the first herd starts at 170 m (about twenty seconds in), then one every 700 m: 120 m of the way given over to animals of every kind, hawks and fish too, one every 10 to 15 m, the room's own glass left out (its crystals and great wheels stay). In a herd, and only there, you can move left and right: swipe across the screen (a tap still throws, on letting go or held a moment; the arrow keys work too), and arrows at the bottom show it, with a dot for where you are. The ones that charge turn towards wherever you are until they are 11 m off, then hold their line: step aside at the last moment and they go past, or break them. About four in ten keep to one side and run past: they only hurt you if you move into them. Now and then a second one runs past beside another, so they come in twos. Before the glass starts again you are brought back to the middle.
- **Glass:** one cheap shader for all the glass (it runs on the simplest phones): clear where you look straight through, silvery at a slant, each world's sky and its own coloured lights mirrored in it as bands of shine that sweep across a pane as it comes, and a faint rainbow film at the edges (left out on Smooth). Every break leaves glitter that twinkles in the air.
- **The monster:** a great violet glass beast. The first comes as soon as 300 m in every run and is always really there; after that it comes now and then in place of an animal (not in the open sky). Its head takes two balls and brings six back. Half of the later ones are only half there: they flicker and vanish on their own before they reach you, so some of your balls are wasted on them.
- **Feel:** a leg shot off gives a beat of stillness, a jolt and a buzz; an animal brought down slows time for a moment and kicks the screen (the monster more, with a violet flash).

## The way

The way is wide. No glass floats: every pane sits in a metal frame and stands in a slot in the floor, on posts, hangs on a rod from a rail overhead, or turns on an axle held from above. Rooms differ in their shape, not just their light: platforms with steps along the walls, square pillars, great blocks hanging from the roof, channels in the floor, and rooms open to the sky with a colonnade either side and beams overhead. Crystals stand on stands.

Far off, each world has its own skyline (towers with masts, slim towers by the sea, needle towers and mountains, solar towers and mesas, shards of ice) behind layers of haze, and specks of dust drift past everywhere. Out in the open sky, towers of glass rise from the ground far below on either side, close enough to rush past, some ending below you and some standing taller.


Each world changes shape as you go: narrow round **tunnels**, wide **great halls** with crystals on stands at the sides, and the open **sky**, where the glass floats and falls from above and crystals sit on little islands below.

## Glass

All the glass is one colour of glass: thin (tinkles), mid, thick and slab (2 hits each), which you can see are thick, glass bricks that break into heavy chunks with a deep crunch, mirror (bounces the marble back), tempered (breaks into crumbs), laminated (sags, then falls), frosted (hides what is behind), blast glass (breaks everything near it). The glass moves too: it drops from the sky, slides, rises, swings open on a hinge, spins, swings as a pendulum, flies in, shuts in time with the music, dodges the marble, splits in two and falls when its supports break. Some panes only break at a marked weak spot.

More glass: giant cubes of glass two metres deep, blocks that slide or come crashing down from above, long pendulum blades, scissor blades, round saw blades, diagonal blades and lines of turning blades; doors of glass that open by themselves (or stick, or slide shut), shutters, revolving and button doors; chessboards of thick and thin squares, falling tiles, a turning grid, tiles that slide out of the walls, a pane with a hole in it, rings of glass to fly through, half-thin half-thick panes, dominoes, and brick walls that come down in one. Each room of the endless run is built round one of these, and in some rooms the whole room turns about you.

Big panes break where the ball strikes: a hole opens and the rest stays, cracked, so you aim at the place you will pass through. Glass is one misty blue-grey with fine scratches, and comes out of the haze close in front of you. Each stretch starts slow past its checkpoint door and gets faster towards the next. A ring round the ball count shows how near the next extra ball per throw is; balls in circles down the left show how many each throw sends.

The ball is a big, heavy ball of steel (0.3 m across the middle): it spins as it flies, drops in a firm curve (the throw is lifted for the drop, so it lands where you tap). One ball, one glass: the first pane it reaches takes it. If the pane breaks, the ball goes on a little way through the hole (less through thick glass) and falls; if the pane holds, it knocks back off it with a dull thud and drops. On the floor it bounces once or twice, each lower, then rolls. Cracks are cut to the shape of their glass, so none shows past an edge or in a hole. It can never go on to break a second pane behind the first, and the two or three balls of one throw strike only the one wall of glass between them. Against the side walls it glances off heavily, with a knock and a small shake; a steel grille, posts and the pillars stop it. Every pane hit is counted once; `--screen=balltest` runs the checks (one pane, panes close behind each other, thick glass, the wall, the grille, a miss, many shots, three balls).

## Around you

None of this can hurt you. Pillars come up out of the floor at the sides as you come, so the room builds itself in front of you; in the great halls the roof swings open to the sky, and a great glass chandelier comes down and smashes on the floor beside you; out in the open sky, mountains of glass crystal float on rocks, turning slowly.

Glass that turns about the middle of the way runs in a steel ring held from the walls, so nothing stands where you pass; other turning glass turns on axles at the sides. Where you have to get through, only one piece of glass is in your way: falling blocks come down beside you, only the last in front of you.

Now and then a crystal of power stands in place of a crystal of balls: gold slows time, green sends three balls with every throw, orange makes the ball hot iron that breaks any glass at one hit. A ring at the bottom right shows which, and how long it lasts.

## Build

Every push that changes this folder builds an APK on GitHub (**Actions → Glass Run APK**) and puts it on the [run-latest release](../../../releases/tag/run-latest) as `GlassRun.apk`. It installs next to Smash Room.

Run it on a computer: open this folder in Godot 4.3, or `godot --path glass-run`.

## Shorts

The game can play itself for YouTube Shorts: **Actions → Glass Run shorts** records the bot in a tall window and cuts each run to music made in code. See [shorts/README.md](../shorts/README.md).
