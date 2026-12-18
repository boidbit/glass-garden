## Every kind of glass in the way. Each builder puts one obstacle at distance d (some spread over a few metres).
## Easy ones first; moving ones; ones with a trick to them; and the prism.
class_name Obstacles
extends RefCounted

const EYE := 2.2
const W := 2.4      # half the width of a full pane
const Y0 := 0.05
const Y1 := 3.9
const HALF := 6.2   # half the width of a door

# the new shapes of glass, for mixing into the runs (the hand-made rooms too)
const SHAPES := ["honeycomb", "arches", "diamonds", "crystals", "bubbles", "star", "crusher", "gears", "conveyor", "ferris", "pistons"]
# what unlocks when (by room in the endless run)
const POOL := [
	["pane", "split", "grid", "layers", "stack", "color_row", "tempered", "frosted", "honeycomb", "arches"],
	["slide", "doors", "rise", "hinge", "weak", "laminated", "shy", "blocks", "diamonds", "crystals", "conveyor", "pistons"],
	["spinner", "rotor", "pendulum", "prism", "mirror", "orbit", "blast", "star", "bubbles", "crusher", "gears"],
	["snake", "shield", "grille", "collapse", "halves", "ferris"],
	["flyin", "shutters", "revolving", "charge"],
]
# the ones that look right floating in the open sky (nothing standing on a floor or hanging from a roof)
const SKY_OK := ["giant", "slide_block", "fall_blocks", "scissors", "saw_disc", "diag_blade", "blade_line", "chessboard", "tile_rain", "rot_grid", "hole_glass", "tube", "twotone", "domino", "blocks", "pane", "split", "grid", "layers", "stack", "color_row", "tempered", "frosted", "slide", "rise", "hinge", "weak", "laminated", "shy", "spinner", "rotor", "prism", "mirror", "orbit", "blast", "snake", "shield", "halves", "flyin", "charge", "shutters", "honeycomb", "arches", "diamonds", "bubbles", "star", "crusher", "gears", "conveyor", "ferris"]
# gentler ones for the calm mode
const CALM := ["pane", "split", "grid", "layers", "stack", "color_row", "tempered", "slide", "rise", "spinner", "orbit", "prism", "blast", "collapse", "halves", "rotor", "honeycomb", "arches", "diamonds", "bubbles", "conveyor", "ferris"]


static func pool_for(room: int) -> Array:
	var out := []
	for i in mini(room + 1, POOL.size()):
		out.append_array(POOL[i])
	return out


static func full(x0 := -W, x1 := W) -> PackedVector2Array:
	return Glass.rect(x0, x1, Y0, Y1)


## every obstacle, and then what holds its glass up (frames, rails, posts, axles)
static func build(G, type: String, d: float, r: int) -> void:
	if type in ANIMALS or type == MONSTER:
		animal(G, type, d, r)
		return
	var n0: int = G.gates.size()
	_build(G, type, d, r)
	G.mount(n0, type)


static func _build(G, type: String, d: float, r: int) -> void:
	# the prism worked by colour; with all glass one colour it is layers of glass instead
	if type == "prism":
		type = "layers"
	var g: GGate = G.new_gate(type, d)
	var s := g.side
	match type:
		"pane":
			G.pane(g, full(), d, G.rng_kind(r), G.rng_color(0.35))
		"split":
			var cut := s * randf_range(0.5, 1.2)
			var thin_left := randf() < 0.5
			G.pane(g, full(-W, cut - 0.03), d, "thin" if thin_left else "thick", G.rng_color(0.3))
			G.pane(g, full(cut + 0.03, W), d, "thick" if thin_left else "thin", G.rng_color(0.3))
		"grid":
			for cx in 3:
				for cy in 3:
					var x0 := -W + cx * 1.6
					var y0 := Y0 + cy * 1.135
					G.pane(g, Glass.rect(x0 + 0.03, x0 + 1.57, y0 + 0.03, y0 + 1.1), d, G.rng_kind(r), G.rng_color(0.4))
		"stack":
			for i in 5:
				var x0 := -W + i * 0.96
				G.pane(g, Glass.rect(x0 + 0.04, x0 + 0.92, 0.4, 4.0), d, G.rng_kind(r), G.rng_color(0.4))
		"color_row":
			# four tall panes of colour: shoot the same colour in a row for a combo
			var c0 := randi() % Glass.COLORS.size()
			for i in 3:
				var x0 := -W + i * 1.6
				G.pane(g, Glass.rect(x0 + 0.03, x0 + 1.57, Y0, Y1), d, "mid", (c0 + (i % 2)) % Glass.COLORS.size())
		"layers":
			var n := 2
			for i in n:
				var gi: GGate = g if i == 0 else G.new_gate("layers", d + i * 3.2)
				var w := randf_range(1.0, 1.8)
				var h := randf_range(1.0, 1.6)
				var ox := randf_range(-0.4, 0.4)
				var oy := randf_range(-0.3, 0.3)
				var poly := Glass.rect(ox - w, ox + w, EYE + oy - h, EYE + oy + h) if randf() < 0.6 else Glass.ngon(6, randf_range(1.2, 1.5), Vector2(ox, EYE + oy), PI / 6.0)
				G.pane(gi, poly, d + i * 3.2, ["thin", "mid", "thick"].pick_random(), G.rng_color(0.3))
		"tempered":
			G.pane(g, full(), d, "tempered")
		"frosted":
			# a frosted pane, and another one hiding just behind it
			G.pane(g, full(), d, "frosted")
			var g2: GGate = G.new_gate("frosted", d + 1.6)
			G.pane(g2, Glass.rect(-1.4, 1.4, 1.0, 3.4), d + 1.6, "thin", G.rng_color(0.5))
		# ---- moving ----
		"slide":
			var p: GPane = G.pane(g, Glass.rect(-1.3, 1.3, 0.6, 3.8), d, "mid" if r < 3 else "thick", G.rng_color(0.3))
			var sp := 1.2 + randf() * 0.7
			var ph := g.ph
			p.move = func(pp: GPane, t: float, _a: float): pp.node.transform = pp.base.translated(Vector3(sin(t * sp + ph) * 1.5, 0, 0))
		"rise":
			var p: GPane = G.pane(g, full(), d, "mid", G.rng_color(0.3))
			var sp := 1.0 + randf() * 0.6
			var ph := g.ph
			p.move = func(pp: GPane, t: float, _a: float): pp.node.transform = pp.base.translated(Vector3(0, (0.5 - 0.5 * cos(t * sp + ph)) * 2.2, 0))
		"doors":
			for i in 2:
				var sd := -1.0 if i == 0 else 1.0
				var p: GPane = G.pane(g, full(-W, 0.0) if i == 0 else full(0.0, W), d, "mid" if r < 3 else "thick", G.rng_color(0.3))
				p.move = func(pp: GPane, _t: float, ahead: float):
					var k := clampf((ahead - 4.0) / 10.0, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(sd * 2.6 * k * k * (3.0 - 2.0 * k), 0, 0))
		"flyin":
			# panes rush in from both sides at the last moment
			for i in 2:
				var sd := -1.0 if i == 0 else 1.0
				var p: GPane = G.pane(g, full(-W, 0.0) if i == 0 else full(0.0, W), d, "thin", G.rng_color(0.5))
				p.move = func(pp: GPane, _t: float, ahead: float):
					var k := clampf((ahead - 5.0) / 6.0, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(sd * 7.0 * k * k, 0, 0))
		"rotor":
			var w := randf_range(0.7, 2.2) * s
			var bars := 1 if r < 4 else 2
			var bk: String = ["thin", "mid", "thick", "slab"][mini(3, randi() % (2 + r / 2))]
			var bh := randf_range(0.32, 0.55)
			# it turns on an axle at the side of the way, and its long arm sweeps across the middle
			var hub := Vector2(s * 2.7, EYE)
			for i in bars:
				var p: GPane = G.pane(g, Glass.rect(hub.x - 3.9, hub.x + 3.9, EYE - bh, EYE + bh), d - i * 0.05, bk, G.rng_color(0.3))
				var off := randf() * PI + i * PI * 0.5
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, off + t * w)
		"spinner":
			var hub := Vector2(s * 1.1, EYE + 0.55)
			var w := randf_range(0.9, 1.9 + minf(r, 6) * 0.1) * (1 if randf() < 0.5 else -1)
			var a0 := randf() * TAU
			var blade := PackedVector2Array([Vector2(0.35, -0.28), Vector2(2.7, -0.16), Vector2(2.9, 0.0), Vector2(2.7, 0.16), Vector2(0.35, 0.28)])
			var blades := []
			for i in 3:
				var p: GPane = G.pane(g, Glass.moved(blade, hub), d, ["thin", "mid", "thick"][mini(2, randi() % (1 + r / 2))], G.rng_color(0.3))
				var off := a0 + TAU * i / 3.0
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, off + t * w)
				blades.append(p)
			var tg = G.target("hub", Vector3(hub.x, hub.y, -d + 0.12), 0.42, g)
			tg.on_hit = func(): G.break_all(blades, "Fan down", 2)
		"pendulum":
			var L := 3.9
			var pivot := Vector2(0, EYE + L)
			var p: GPane = G.pane(g, Glass.ngon(8, 1.05, Vector2(0, EYE), PI / 8.0), d, "thick" if r < 5 else "slab")
			G.chain(p, Vector3(0, 1.0, 0), L - 1.0)
			var amp := 0.62
			var ws := 1.55 + minf(r, 6) * 0.05
			var ph := g.ph
			p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, pivot, sin(t * ws + ph) * amp)
		"orbit":
			# a coloured pane in the middle, small panes of colour circling it (shoot them for the combo)
			var c0 := randi() % Glass.COLORS.size()
			G.pane(g, Glass.ngon(6, 0.95, Vector2(0, EYE), PI / 6.0), d, "mid", c0)
			var n := 6
			var w := (0.9 + randf() * 0.4) * s
			for i in n:
				var p: GPane = G.pane(g, Glass.ngon(4, 0.38, Vector2(1.75, EYE), PI / 4.0), d + 0.1, "thin", (c0 + (i % 2)) % Glass.COLORS.size(), false)
				var off := TAU * i / n
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, Vector2(0, EYE), off + t * w)
		"snake":
			var list := []
			var c0 := randi() % Glass.COLORS.size()
			for i in 10:
				var head := i == 0
				var sc := 1.0 if head else 0.88 * (1.0 - i / 14.0)
				var bx := 0.0 if head else s * (0.95 + 0.34 * i)
				var by := EYE + (0.0 if head else 0.12 * i)
				var w := 0.95 if head else 0.6 * sc
				var h := 0.8 if head else 0.5 * sc
				var poly := PackedVector2Array([Vector2(bx - w, by), Vector2(bx - w * 0.5, by - h), Vector2(bx + w * 0.5, by - h), Vector2(bx + w, by), Vector2(bx + w * 0.5, by + h), Vector2(bx - w * 0.5, by + h)])
				var p: GPane = G.pane(g, poly, d + i * 1.15, "mid" if head else "thin", c0 if i % 2 == 0 else (c0 + 2) % Glass.COLORS.size(), head)
				var amp := 0.3 if head else 0.42
				var lag := i * 0.34
				p.move = func(pp: GPane, t: float, _a: float):
					var ph := t * 2.1 - lag
					pp.node.transform = Transform3D(Basis(Vector3(0, 0, 1), cos(ph) * 0.2), pp.base.origin + Vector3(sin(ph) * amp, cos(ph * 0.8) * 0.16, 0))
				list.append(p)
			list[0].on_break = func(): G.chain_break(list.slice(1), "Serpent down", 3)
		"shutters":
			# slats that open and shut on the beat of the music
			for i in 4:
				var y0 := Y0 + i * 0.86
				var p: GPane = G.pane(g, Glass.rect(-W, W, y0 + 0.02, y0 + 0.84), d, "thin", G.rng_color(0.3))
				var cy := y0 + 0.43
				p.move = func(pp: GPane, _t: float, _a: float):
					var b: float = G.beat()
					var open := clampf(sin(b * TAU) * 1.6, 0.0, 1.0)
					var a := open * PI * 0.5
					var bs := Basis(Vector3(1, 0, 0), a)
					var o := pp.base.origin - Vector3(0, cy, pp.base.origin.z)
					pp.node.transform = Transform3D(bs, Vector3(0, cy, pp.base.origin.z) + bs * o)
		"revolving":
			# a revolving door of glass, its post off to one side
			var ax := s * 1.2
			var w := 1.1 * -s
			for i in 4:
				var p: GPane = G.pane(g, Glass.rect(0.15, 2.3, Y0, Y1), d, "thin", G.rng_color(0.3))
				var off := TAU * i / 4.0 + randf() * 0.3
				p.move = func(pp: GPane, t: float, _a: float):
					var bs := Basis(Vector3(0, 1, 0), off + t * w)
					pp.node.transform = Transform3D(bs, Vector3(ax, 0, pp.base.origin.z)) * Transform3D(Basis(), Vector3(pp.base.origin.x, pp.base.origin.y, 0))
			G.post(g, Vector3(ax, 0, -d))
		"drop":
			# glass falling from the sky into the way as you come
			var n := 1 if r < 2 else 2
			for i in n:
				var poly := full() if n == 1 else (full(-W, 0.0) if i == 0 else full(0.0, W))
				var p: GPane = G.pane(g, poly, d, "mid" if r < 3 else ["mid", "thick"].pick_random(), -1)
				var late := 2.5 * i
				p.move = func(pp: GPane, _t: float, ahead: float):
					var k := clampf((ahead - 13.0 - late) / 14.0, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(0, 16.0 * k * k, 0))
		"blocks":
			# a wall of glass bricks with one gap: break your way through, or find the gap
			var gap := randi() % 3
			var wall := []
			for cx in 3:
				for cy in 3:
					if cx == gap and cy == 1:
						continue
					var x0 := -W + cx * 1.6
					var y0 := Y0 + cy * 1.135
					wall.append(G.pane(g, Glass.rect(x0 + 0.04, x0 + 1.56, y0 + 0.04, y0 + 1.09), d, "block" if (cx + cy) % 2 == 0 else "thick"))
			# one wall: a hit anywhere brings all of it down
			for q in wall:
				q.hp = 1
			G.link(wall)
		# ---- big glass ----
		"giant":
			# a cube of glass as wide as the way, two metres deep: two hits
			G.pane(g, Glass.rect(-HALF, HALF, 0.05, Worlds.CEIL - 0.3), d, "giant")
		"slide_block":
			# a block sliding from side to side: slip past it, or break it
			var p: GPane = G.pane(g, Glass.rect(-1.5, 1.5, 0.2, 4.4), d, "block")
			var sp := randf_range(0.9, 1.5)
			var ph := g.ph
			p.move = func(pp: GPane, t: float, _a: float): pp.node.transform = pp.base.translated(Vector3(sin(t * sp + ph) * 2.6, 0, 0))
		"fall_blocks":
			# tall blocks dropping one after another, landing three or four seconds before you get there
			for i in 3:
				var bx: float = [-2.6, 2.6, 0.0][i] * s
				var dz := d + i * 5.0
				var gi: GGate = g if i == 0 else G.new_gate("fall_blocks", dz)
				var p: GPane = G.pane(gi, Glass.rect(bx - 1.4, bx + 1.4, 0.05, 5.2), dz, "block")
				var landed := [false]
				var secs := 3.6 - i * 0.25
				p.move = func(pp: GPane, _t: float, ahead: float):
					var land: float = maxf(G.speed, 6.0) * secs
					var k := clampf((ahead - land) / 7.0, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(0, 15.0 * k * k, 0))
					if k <= 0.0 and not landed[0]:
						landed[0] = true
						G.thump(pp.node.global_transform.origin)
		# ---- blades ----
		"pendulum_blade":
			# a long blade hanging from above, swinging across
			var top := 7.2
			var blade := PackedVector2Array([Vector2(-0.25, top), Vector2(0.25, top), Vector2(0.55, EYE - 0.4), Vector2(0.0, EYE - 1.3), Vector2(-0.55, EYE - 0.4)])
			var p: GPane = G.pane(g, blade, d, "thick" if r >= 3 else "mid")
			var amp := randf_range(0.45, 0.6)
			var ws := randf_range(1.3, 2.0)
			var ph := g.ph
			p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, Vector2(0, top), sin(t * ws + ph) * amp)
		"scissors":
			# two long blades hinged at the walls, like jaws: they swing up open and come down shut across the middle
			var ws := randf_range(1.4, 2.2)
			var ph := g.ph
			for i in 2:
				var sd := -1.0 if i == 0 else 1.0
				var c := Vector2(sd * 5.6, EYE)
				var p: GPane = G.pane(g, Glass.rect(minf(c.x, -0.15 * sd), maxf(c.x, -0.15 * sd), EYE - 0.24, EYE + 0.24), d + i * 0.12, "thick" if r >= 4 else "mid")
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, c, -sd * 0.62 * (0.5 + 0.5 * sin(t * ws + ph)))
		"saw_disc":
			# a round blade of glass running along the way, turning
			var p: GPane = G.pane(g, Glass.ngon(16, 1.35, Vector2(0, EYE - 0.3)), d, "thick")
			var sp := randf_range(0.8, 1.4)
			var ph := g.ph
			var cy := EYE - 0.3
			p.move = func(pp: GPane, t: float, _a: float):
				var b := Basis(Vector3(0, 0, 1), t * 5.0)
				pp.node.transform = Transform3D(b, Vector3(sin(t * sp + ph) * 2.9, cy, pp.base.origin.z))
		"diag_blade":
			# blades cutting across from corner to corner
			for i in 2:
				var dir := Vector2(0.75, 0.66) if i == 0 else Vector2(-0.75, 0.66)
				var poly := Glass.turned(Glass.rect(-2.0, 2.0, -0.2, 0.2), (PI * 0.25) * (1.0 if i == 0 else -1.0))
				var p: GPane = G.pane(g, Glass.moved(poly, Vector2(0, EYE)), d + i * 2.5, "mid" if r < 4 else "thick")
				var sp := randf_range(1.0, 1.6)
				var ph := g.ph + i * 1.7
				p.move = func(pp: GPane, t: float, _a: float):
					var o := dir * sin(t * sp + ph) * 2.2
					pp.node.transform = pp.base.translated(Vector3(o.x, o.y, 0))
		"blade_line":
			# four turning blades in a row, each at its own speed: find the gaps
			for i in 4:
				var dz := d + i * 3.0
				var gi: GGate = g if i == 0 else G.new_gate("blade_line", dz)
				var w := randf_range(0.8, 2.4) * (1.0 if i % 2 == 0 else -1.0)
				var off := randf() * PI
				# on axles at the sides, left and right in turn
				var hub := Vector2((2.7 if i % 2 == 0 else -2.7) * s, EYE)
				var p: GPane = G.pane(gi, Glass.rect(hub.x - 3.8, hub.x + 3.8, EYE - 0.3, EYE + 0.3), dz, ["mid", "thick"][i % 2] if r >= 3 else "mid")
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, off + t * w)
		# ---- doors that move by themselves ----
		"sensor_door":
			# opens as you come; now and then it sticks shut
			_doors(G, g, d, "stick" if randf() < 0.45 else "open", r)
		"closing_doors":
			# open, but they slide shut as you come
			_doors(G, g, d, "close", r)
		"door_line":
			# three doors in a row, each with its own mind
			var modes := ["open", "close", "stick"]
			modes.shuffle()
			for i in 3:
				var dz := d + i * 6.0
				var gi: GGate = g if i == 0 else G.new_gate("door_line", dz)
				_doors(G, gi, dz, modes[i], r)
		"shutter_door":
			# a shutter of glass coming down from above
			var p: GPane = G.pane(g, Glass.rect(-HALF, HALF, 0.05, Worlds.CEIL - 0.2), d, "mid" if r < 4 else "thick")
			p.move = func(pp: GPane, _t: float, ahead: float):
				var k := clampf((ahead - 9.0) / 12.0, 0.0, 1.0)
				pp.node.transform = pp.base.translated(Vector3(0, 6.3 * k, 0))
			G._frame(g, d, Color("9fe8e0"))
		"button_door":
			# a heavy door: hit the button and it opens; or break it, which costs
			var parts := []
			for i in 2:
				parts.append(G.pane(g, Glass.rect(-HALF, 0.0, 0.05, Worlds.CEIL - 0.2) if i == 0 else Glass.rect(0.0, HALF, 0.05, Worlds.CEIL - 0.2), d, "slab"))
			var open := [-1.0]
			for i in 2:
				var sd := -1.0 if i == 0 else 1.0
				var p: GPane = parts[i]
				p.move = func(pp: GPane, t: float, _a: float):
					if open[0] < 0.0:
						return
					var k := clampf((t - open[0]) / 0.6, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(sd * 4.6 * k * k * (3.0 - 2.0 * k), 0, 0))
					if k >= 1.0:
						pp.opened = true
			var tg = G.target("button", Vector3(s * randf_range(1.2, 3.2), randf_range(1.0, 4.6), -d + 0.4), 0.45, g)
			tg.on_hit = func(): open[0] = G.t
			G._frame(g, d, Color("ffc861"))
		# ---- squares ----
		"chessboard":
			# thick and thin squares, one after the other: break the thin ones
			for cx in 4:
				for cy in 3:
					var x0 := -2.4 + cx * 1.2
					var y0 := 0.5 + cy * 1.2
					G.pane(g, Glass.rect(x0 + 0.03, x0 + 1.17, y0 + 0.03, y0 + 1.17), d, "slab" if (cx + cy) % 2 == 0 else "thin")
		"tile_rain":
			# small squares falling from above into the way
			var spots := []
			for cx in 4:
				for cy in 3:
					spots.append(Vector2(-1.8 + cx * 1.2, 1.1 + cy * 1.2))
			spots.shuffle()
			for i in 7:
				var c: Vector2 = spots[i]
				if i == 0:
					c = Vector2(0.0, EYE)
				var p: GPane = G.pane(g, Glass.rect(c.x - 0.55, c.x + 0.55, c.y - 0.55, c.y + 0.55), d + randf_range(-0.6, 0.6), "mid")
				var late := randf_range(0.0, 8.0)
				p.move = func(pp: GPane, _t: float, ahead: float):
					var k := clampf((ahead - 10.0 - late) / 8.0, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(0, 12.0 * k * k, 0))
		"rot_grid":
			# a whole grid of squares turning slowly
			var w := randf_range(0.35, 0.7) * s
			for cx in 3:
				for cy in 3:
					var x0 := -1.8 + cx * 1.2
					var y0 := EYE - 1.8 + cy * 1.2
					var p: GPane = G.pane(g, Glass.rect(x0 + 0.03, x0 + 1.17, y0 + 0.03, y0 + 1.17), d, "thick" if (cx + cy) % 2 == 0 else "mid")
					p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, Vector2(0, EYE), t * w)
		"popout":
			# squares sliding out of the walls into the way
			var spots := [Vector2(-1.2, 1.1), Vector2(1.2, 1.1), Vector2(0.0, EYE), Vector2(-1.2, 3.3), Vector2(1.2, 3.3), Vector2(0.0, 4.4)]
			for c in spots:
				var from := -6.0 if c.x < 0.0 or (c.x == 0.0 and randf() < 0.5) else 6.0
				var p: GPane = G.pane(g, Glass.rect(c.x - 0.58, c.x + 0.58, c.y - 0.55, c.y + 0.55), d, "thick" if r >= 3 else "mid")
				var late := randf_range(0.0, 4.0)
				p.move = func(pp: GPane, _t: float, ahead: float):
					var k := clampf((ahead - 8.0 - late) / 9.0, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(from * k, 0, 0))
		"hole_glass":
			# a big pane with a square hole in it: a marble through the hole is wasted
			var hx := randf_range(-1.2, 1.2)
			var hy := 3.6 if randf() < 0.5 else 1.2
			var parts := [
				G.pane(g, Glass.rect(-2.4, hx - 0.6, 0.4, 4.4), d, "mid"),
				G.pane(g, Glass.rect(hx + 0.6, 2.4, 0.4, 4.4), d, "mid"),
				G.pane(g, Glass.rect(hx - 0.6, hx + 0.6, 0.4, hy - 0.6), d, "mid"),
				G.pane(g, Glass.rect(hx - 0.6, hx + 0.6, hy + 0.6, 4.4), d, "mid"),
			]
			parts = parts.filter(func(q): return Glass.area(q.poly) > 0.05)
			G.link(parts)
		# ---- other glass ----
		"tube":
			# rings of glass to fly through, and a pane at the far end
			var c := Vector2(0, 3.0)
			for k in 4:
				var dz := d + k * 2.2
				var gi: GGate = g if k == 0 else G.new_gate("tube", dz)
				for i in 10:
					var poly := Glass.moved(Glass.turned(Glass.wedge(2.45, 2.85, PI / 10.0 - 0.025), TAU * i / 10.0), c)
					var p: GPane = G.pane(gi, poly, dz, "mid", -1, false)
					p.bonus = 5
			var gc: GGate = G.new_gate("tube", d + 9.0)
			G.pane(gc, Glass.ngon(10, 1.5, Vector2(0, EYE)), d + 9.0, "thin")
		"twotone":
			# half thin, half very thick, one pane: hit the thin side and it all goes
			var cut := randf_range(-0.6, 0.6)
			var thin_left := randf() < 0.5
			var a: GPane = G.pane(g, full(-W, cut), d, "thin" if thin_left else "slab")
			var b: GPane = G.pane(g, full(cut, W), d, "slab" if thin_left else "thin")
			G.link([a, b])
		"domino":
			# tall panes joined by a bar: break one and the rest follow
			var list := []
			for i in 5:
				var x0 := -W + i * 0.96
				list.append(G.pane(g, Glass.rect(x0 + 0.04, x0 + 0.92, 0.3, 4.2), d, "mid" if r < 3 else "thick"))
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			Worlds.box(st, Vector3(0, 4.35, 0), Vector3(W * 2.0, 0.1, 0.1), Color("4a525c"))
			st.set_material(Worlds.lit_mat)
			var m := MeshInstance3D.new()
			m.mesh = st.commit()
			m.position = Vector3(0, 0, -d)
			G.decor(g, m)
			var fired := [false]
			for p in list:
				var pp: GPane = p
				pp.on_break = func():
					if fired[0]:
						return
					fired[0] = true
					G.chain_break(list, "Domino!", 1)
		# ---- tricks ----
		"hinge":
			# thick glass on a hinge: hit it near the far edge and it swings open
			var p: GPane = G.pane(g, full(), d, "thick", G.rng_color(0.3))
			p.hinge = s
			G.hinge_marks(p)
		"weak":
			var p: GPane = G.pane(g, Glass.rect(-2.0, 2.0, 0.7, 3.7), d, "slab")
			p.weak = Vector2(randf_range(-1.2, 1.2), randf_range(-0.9, 0.9))
			G.weak_mark(p)
		"laminated":
			G.pane(g, full(), d, "laminated")
		"shy":
			var p: GPane = G.pane(g, Glass.rect(-1.5, 1.5, 0.7, 3.7), d, "mid", G.rng_color(0.4))
			p.shy = true
			p.hp = 2
		"halves":
			var p: GPane = G.pane(g, full(), d, "mid", G.rng_color(0.5))
			p.splits = true
		"mirror":
			G.pane(g, Glass.rect(-1.9, 1.9, 0.6, 3.8), d, "mirror")
		"blast":
			# a grid of glass with blast glass in the middle: hit that and the lot goes
			for cx in 3:
				for cy in 3:
					var x0 := -W + cx * 1.6
					var y0 := Y0 + cy * 1.135
					var mid := cx == 1 and cy == 1
					G.pane(g, Glass.rect(x0 + 0.03, x0 + 1.57, y0 + 0.03, y0 + 1.1), d, "blast" if mid else "mid", -1 if mid else G.rng_color(0.3))
		"shield":
			# a golden heart behind shields that turn in front of it
			G.pane(g, Glass.ngon(12, 0.6, Vector2(0, EYE)), d, "thick", 1)
			var w := (1.2 + minf(r, 6) * 0.08) * s
			for i in 3:
				var p: GPane = G.pane(g, Glass.moved(Glass.wedge(0.1, 1.15, PI / 6.0), Vector2(0, EYE)), d - 0.35, "mid", -1, false)
				var off := TAU * i / 3.0
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, Vector2(0, EYE), off + t * w)
		"grille":
			# a steel grille: only the glowing button opens it
			G.grille(g, d, Vector3(s * randf_range(1.0, 2.2), randf_range(1.2, 3.4), -d + 0.2))
		"collapse":
			# a glass gallery held up by two glass pillars: break a pillar and it all comes down
			var curtain: GPane = G.pane(g, full(), d, "thick", G.rng_color(0.3))
			var roof := []
			for i in 3:
				var rp: GPane = G.pane(g, Glass.rect(-W, W, 0, 1.4), d + 0.2 + i * 1.4, "thin", G.rng_color(0.3), false)
				rp.node.transform = Transform3D(Basis(Vector3(1, 0, 0), -PI * 0.5), Vector3(0, Y1 + 0.05, -(d + 0.2 + i * 1.4)))
				rp.base = rp.node.transform
				roof.append(rp)
			for sd in [-1.0, 1.0]:
				var pil: GPane = G.pane(g, Glass.rect(sd * 3.0 - 0.32, sd * 3.0 + 0.32, 0.0, Y1), d - 0.1, "thin", 3, false)
				pil.supports = [curtain] + roof
		"charge":
			var p: GPane = G.pane(g, full(), d, "mid")
			p.charge = 0.0
		"prism":
			# a prism, and three rows of coloured glass after it: shoot the prism and its colour goes
			var c0 := randi() % Glass.COLORS.size()
			var c1 := (c0 + 2) % Glass.COLORS.size()
			G.prism(g, Vector3(s * 1.4, EYE + 1.2, -d), c0)
			for row in 3:
				var dz := d + 7.0 + row * 6.0
				var gi: GGate = G.new_gate("prism_row", dz)
				var n := 4
				for i in n:
					var x0 := -W + i * 1.2
					var col := c0 if (i == 1 or i == 2 or randf() < 0.4) else c1
					G.pane(gi, Glass.rect(x0 + 0.03, x0 + 1.17, Y0, Y1), dz, "mid", col)

		# ---- shapes of glass ----
		"honeycomb":
			# a wall of glass cells, six-sided like a honeycomb; the one in the middle is thick
			for cx in 5:
				for cy in 4:
					var c := Vector2(-2.0 + cx * 1.0, 0.75 + cy * 1.14 + (0.57 if cx % 2 == 1 else 0.0))
					if c.y > 4.1:
						continue
					var mid := cx == 2 and cy == 1
					G.pane(g, Glass.ngon(6, 0.62, c), d, "thick" if mid and r >= 2 else ["thin", "mid"][(cx + cy) % 2])
		"arches":
			# three tall pointed church windows side by side, one of them frosted
			var fr := randi() % 3
			for i in 3:
				var x0 := -W + i * 1.6
				G.pane(g, Glass.arch(x0 + 0.05, x0 + 1.55, Y0, 2.6), d, "frosted" if i == fr else ("laminated" if r >= 3 and i == 1 else "mid"))
		"diamonds":
			# diamonds of glass, turned on their points, bobbing up and down
			for cx in 3:
				for cy in 2:
					var c := Vector2(-1.6 + cx * 1.6, 1.3 + cy * 1.9)
					var p: GPane = G.pane(g, Glass.moved(Glass.turned(Glass.rect(-0.62, 0.62, -0.62, 0.62), PI * 0.25), c), d, "tempered" if (cx + cy) % 2 == 0 else "mid")
					var sp := randf_range(1.2, 2.0)
					var ph := g.ph + cx * 0.9 + cy * 1.7
					p.move = func(pp: GPane, t: float, _a: float): pp.node.transform = pp.base.translated(Vector3(0, sin(t * sp + ph) * 0.35, 0))
		"crystals":
			# spikes of crystal growing up out of the floor as you come
			var xs := [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5]
			for i in xs.size():
				var x: float = xs[i]
				var h := randf_range(2.2, 4.4)
				var shard := PackedVector2Array([Vector2(x - 0.42, Y0), Vector2(x + 0.42, Y0), Vector2(x + 0.26, h - 0.6), Vector2(x, h), Vector2(x - 0.26, h - 0.6)])
				var p: GPane = G.pane(g, shard, d + randf_range(-0.4, 0.4), "thick" if r >= 4 and i % 3 == 0 else ["thin", "mid"].pick_random())
				var late := randf_range(0.0, 5.0)
				var depth := h + 0.3
				p.move = func(pp: GPane, _t: float, ahead: float):
					var k := clampf((ahead - 9.0 - late) / 8.0, 0.0, 1.0)
					pp.node.transform = pp.base.translated(Vector3(0, -depth * k * k, 0))
		"bubbles":
			# round glass bubbles of all sizes floating in the way
			var spots := [Vector2(-1.7, 1.2), Vector2(0.0, EYE), Vector2(1.7, 1.4), Vector2(-1.3, 3.5), Vector2(1.4, 3.6)]
			for c in spots:
				var rad := randf_range(0.5, 0.95)
				var p: GPane = G.pane(g, Glass.ngon(14, rad, c), d + randf_range(-0.8, 0.8), ["thin", "mid", "tempered"].pick_random())
				var sp := randf_range(0.8, 1.5)
				var ph := randf() * TAU
				p.move = func(pp: GPane, t: float, _a: float): pp.node.transform = pp.base.translated(Vector3(cos(t * sp * 0.7 + ph) * 0.3, sin(t * sp + ph) * 0.45, 0))
		"star":
			# a star of glass turning slowly: break the middle and its six points go with it
			var hub := Vector2(0, EYE)
			var w := randf_range(0.4, 0.8 + minf(r, 6) * 0.08) * s
			var core: GPane = G.pane(g, Glass.ngon(6, 0.72, hub, PI / 6.0), d, "mid")
			core.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, t * w)
			var tip := PackedVector2Array([Vector2(0.62, -0.36), Vector2(2.0, 0.0), Vector2(0.62, 0.36)])
			var pts := []
			for i in 6:
				var p: GPane = G.pane(g, Glass.moved(tip, hub), d + 0.04, "thick" if r >= 4 and i % 2 == 0 else "thin", -1, false)
				var off := TAU * i / 6.0
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, off + t * w)
				pts.append(p)
			core.on_break = func(): G.chain_break(pts, "Star down", 2)
		# ---- machines of glass ----
		"crusher":
			# two thick plates, top and bottom, that slam shut across your eyes and open again: time it, or break one
			var top: GPane = G.pane(g, Glass.rect(-W, W, EYE - 0.02, 4.6), d, "thick")
			var bot: GPane = G.pane(g, Glass.rect(-W, W, Y0, EYE + 0.02), d + 0.02, "thick")
			G.link([top, bot])
			var sp := randf_range(0.38, 0.5) + minf(r, 6) * 0.02
			var ph := randf()
			var shut := [false]
			for i in 2:
				var sd := 1.0 if i == 0 else -1.0
				var p: GPane = top if i == 0 else bot
				p.move = func(pp: GPane, t: float, ahead: float):
					var k := _crush_open(fposmod(t * sp + ph, 1.0))
					pp.node.transform = pp.base.translated(Vector3(0, sd * 2.5 * k, 0))
					if sd > 0.0:
						if k < 0.05 and not shut[0] and ahead < 40.0:
							shut[0] = true
							G.thump(pp.node.global_transform.origin)
						elif k > 0.5:
							shut[0] = false
			for sd in [-1.0, 1.0]:
				_machine_box(G, g, Vector3(sd * (W + 0.35), 2.4, -d), Vector3(0.5, 4.8, 0.6))
		"gears":
			# a big glass gear turning at one side, its teeth sweeping through the middle; a small one turning with it
			var hub := Vector2(s * 1.6, EYE)
			var w := randf_range(0.7, 1.0 + minf(r, 6) * 0.06) * (1.0 if randf() < 0.5 else -1.0)
			var disc: GPane = G.pane(g, Glass.ngon(12, 0.9, hub), d, "thick" if r >= 3 else "mid")
			disc.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, t * w)
			var teeth := []
			var tooth := Glass.rect(0.85, 1.95, -0.22, 0.22)
			for i in 6:
				var p: GPane = G.pane(g, Glass.moved(tooth, hub), d + 0.03, "mid")
				var off := TAU * i / 6.0
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, off + t * w)
				teeth.append(p)
			var hub2 := Vector2(-s * 1.5, EYE + 2.3)
			var w2 := -w * 1.6
			var small: GPane = G.pane(g, Glass.ngon(10, 0.55, hub2), d + 0.06, "mid", -1, false)
			small.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub2, t * w2)
			for i in 5:
				var p: GPane = G.pane(g, Glass.moved(Glass.rect(0.5, 1.05, -0.16, 0.16), hub2), d + 0.08, "thin", -1, false)
				var off := TAU * i / 5.0
				p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub2, off + t * w2)
				teeth.append(p)
			disc.on_break = func(): G.chain_break(teeth + [small], "Gears down", 2)
		"conveyor":
			# a belt across the top of the way carrying hanging panes from one side to the other
			var n := 4
			var gap := 3.2
			var span := gap * n
			var sp := randf_range(1.6, 2.4 + minf(r, 6) * 0.15) * s
			for i in n:
				var p: GPane = G.pane(g, Glass.rect(-0.65, 0.65, 0.6, 3.9), d, "thick" if r >= 3 and i % 2 == 1 else "mid")
				var o0 := i * gap
				p.move = func(pp: GPane, t: float, _a: float):
					var x := fposmod(o0 + t * sp, span) - span * 0.5
					pp.node.transform = pp.base.translated(Vector3(x, 0, 0))
			_machine_box(G, g, Vector3(0, 4.15, -d), Vector3(span, 0.22, 0.5))
			for sd in [-1.0, 1.0]:
				_machine_box(G, g, Vector3(sd * span * 0.5, 4.15, -d), Vector3(0.6, 0.6, 0.6))
		"ferris":
			# a glass wheel with cabins going round it; its hub sits right in your way: break it and the lot comes down
			var hub := Vector2(0, 2.95)
			var core: GPane = G.pane(g, Glass.ngon(8, 0.85, hub, PI / 8.0), d, "thick" if r >= 4 else "mid")
			var w := randf_range(0.45, 0.7) * s
			var rest := []
			for i in 6:
				var off := TAU * i / 6.0
				var spoke: GPane = G.pane(g, Glass.moved(Glass.rect(0.8, 2.1, -0.06, 0.06), hub), d + 0.05, "thin", -1, false)
				spoke.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, hub, off + t * w)
				rest.append(spoke)
				var cab: GPane = G.pane(g, Glass.ngon(6, 0.42, hub + Vector2(2.1, 0)), d + 0.1, "mid", -1, false)
				cab.move = func(pp: GPane, t: float, _a: float):
					var a := off + t * w
					pp.node.transform = pp.base.translated(Vector3(cos(a) * 2.1 - 2.1, sin(a) * 2.1, 0))
				rest.append(cab)
			core.on_break = func(): G.chain_break(rest, "Wheel down", 2)
		"pistons":
			# glass rams punching out of the walls one after another, like a machine keeping time
			var sp := randf_range(0.42, 0.55) + minf(r, 6) * 0.02
			for i in 3:
				var dz := d + i * 5.0
				var gi: GGate = g if i == 0 else G.new_gate("pistons", dz)
				var sd := (1.0 if i % 2 == 0 else -1.0) * s
				var p: GPane = G.pane(gi, Glass.rect(-1.7, 1.7, Y0, 3.9), dz, "block" if r >= 4 else "thick")
				var ph := i * 0.33
				p.move = func(pp: GPane, t: float, _a: float):
					var k := _ram_out(fposmod(t * sp + ph, 1.0))
					pp.node.transform = pp.base.translated(Vector3(sd * 5.2 * (1.0 - k), 0, 0))
				_machine_box(G, gi, Vector3(sd * (W + 3.4), 2.0, -dz), Vector3(1.0, 4.2, 1.0))

## two door leaves that move as you come: "open" slide apart, "close" slide together, "stick" start to open and stop
static func _doors(G, g: GGate, d: float, how: String, r: int) -> void:
	for i in 2:
		var sd := -1.0 if i == 0 else 1.0
		var p: GPane = G.pane(g, Glass.rect(-HALF, 0.0, 0.05, Worlds.CEIL - 0.2) if i == 0 else Glass.rect(0.0, HALF, 0.05, Worlds.CEIL - 0.2), d, "mid" if r < 4 else "thick")
		p.move = func(pp: GPane, t: float, ahead: float):
			var k := clampf((24.0 - ahead) / 12.0, 0.0, 1.0)
			var open := 0.0
			match how:
				"open":
					open = k
				"close":
					open = 1.0 - k
				"stick":
					open = minf(k, 0.05) + (absf(sin(t * 40.0)) * 0.01 if k > 0.05 else 0.0)
			open = open * open * (3.0 - 2.0 * open)
			pp.node.transform = pp.base.translated(Vector3(sd * 4.6 * open, 0, 0))
	G._frame(g, d, Color("9fe8e0"))


## the end of a level: a great turning wheel of glass with a golden heart
# each world's great wheel: [inner ring, outer ring] colours, and the glass of the middle blades
const BOSS := {
	"neon": [[0, 4], [1, 2, 3, 0], "mid"],
	"ocean": [[3, 2], [3, 2, 3, 2], "mid"],
	"aurora": [[1, 0], [0, 1, 1, 0], "mid"],
	"dunes": [[3, 2], [3, 2, 1, 3], "thick"],
	"ice": [[1, 4], [1, 1, 4, 1], "mirror"],
}


static func finale(G, d: float, style := "neon") -> void:
	var n0: int = G.gates.size()
	_finale(G, d, style)
	G.mount(n0, "finale")


static func _finale(G, d: float, style := "neon") -> void:
	var B: Array = BOSS.get(style, BOSS.neon)
	var g: GGate = G.new_gate("finale", d)
	g.finale = true
	var core: GPane = G.pane(g, Glass.ngon(12, 0.5, Vector2(0, EYE)), d, "thick", 1)
	var rest := []
	for i in 3:
		var p: GPane = G.pane(g, Glass.moved(Glass.wedge(0.12, 1.0, PI / 6.0), Vector2(0, EYE)), d - 0.4, B[2], 3 if B[2] != "mirror" else -1, false)
		var off := TAU * i / 3.0
		p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, Vector2(0, EYE), off + t * 1.2)
		rest.append(p)
	for i in 8:
		var p: GPane = G.pane(g, Glass.moved(Glass.wedge(1.1, 1.65, PI / 8.0 - 0.03), Vector2(0, EYE)), d, "thin", B[0][i % 2], false)
		var off := TAU * i / 8.0
		p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, Vector2(0, EYE), off - t * 0.6)
		rest.append(p)
	for i in 12:
		var p: GPane = G.pane(g, Glass.moved(Glass.wedge(1.75, 2.85, PI / 12.0 - 0.025), Vector2(0, EYE)), d + 0.05, "mid", B[1][i % 4], false)
		var off := TAU * i / 12.0
		p.move = func(pp: GPane, t: float, _a: float): G.spin_about(pp, Vector2(0, EYE), off + t * 0.35)
		rest.append(p)
	core.on_break = func(): G.finale_break(rest, d)


## the crusher's cycle (0..1 of a turn): open most of the time, a fast slam, held shut a moment, slowly open
static func _crush_open(u: float) -> float:
	if u < 0.5:
		return 1.0
	if u < 0.58:
		return 1.0 - (u - 0.5) / 0.08
	if u < 0.74:
		return 0.0
	var k := (u - 0.74) / 0.26
	return k * k * (3.0 - 2.0 * k)


## a ram's cycle: a fast punch out, held out, then back into the wall and a rest there
static func _ram_out(u: float) -> float:
	if u < 0.08:
		return u / 0.08
	if u < 0.4:
		return 1.0
	if u < 0.6:
		var k := 1.0 - (u - 0.4) / 0.2
		return k * k * (3.0 - 2.0 * k)
	return 0.0


## a steel box of a machine (housing, belt, roller), kept with the gate
static func _machine_box(G, g: GGate, at: Vector3, size: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Worlds.box(st, Vector3.ZERO, size, Color("5a636d"))
	st.set_material(Worlds.lit_mat)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.position = at
	G.decor(g, m)


# ---------- animals of glass, running at you ----------
const ANIMALS := ["wolf", "bull", "deer", "bird", "fish"]
const ANIMAL_NAMES := {"wolf": "WOLF", "bull": "BULL", "deer": "STAG", "bird": "HAWK", "fish": "LEAPING FISH", "monster": "MONSTER"}
const ANIMAL_SKY := ["bird", "fish"]
# the monster is not one of the animals that come by turns: the game sends it now and then, far into a run
const MONSTER := "monster"
# each world's boss: its own animal, grown
const BOSS_ANIMAL := {"neon": "bull", "ocean": "fish", "aurora": "bird", "dunes": "wolf", "ice": "deer"}
# the animals with legs: a leg shot off makes one stumble, and three hits to the legs bring it down
const LEGGED := ["wolf", "bull", "deer", "monster"]
const LEG_NAMES := ["fl", "fr", "hl", "hr"]
# no animal takes more than two balls: the head breaks it at once (the monster's head takes two), and any
# two hits on it (a leg, the body, the head) bring it down
const HITS_TO_FALL := 2


## a glass animal running at you, made of many small pieces of glass on a skeleton that moves the way an
## animal does (legs in the order of its gait, knees that bend, a body that rises, pitches and leans into
## its turns). Built at d, where it meets you: it starts far beyond, comes at you, and in the last thirty
## metres turns into your lane. Its head breaks the whole of it; a leg or an ear can be shot off on its own.
static func animal(G, kind: String, d: float, r: int) -> void:
	var g: GGate = G.new_gate(kind, d)
	# bones: name -> [parent, pivot (x, y, z behind d), axis, what moves it, phase (0..1), amount]
	var bones := {"root": ["", Vector3(0, 1.3, 0.8), Vector3.RIGHT, "root", 0.0, 0.0]}
	# parts: [polygon, kind of glass, plane ("f" facing you, "top", "side"), where (z behind d for "f";
	#         the corner of the plane for the others), bone, in the way?]
	var parts := []
	var head := 0
	var A := {"run": 0.55, "gait": 9.0, "weave": 0.7, "hop": 0.16, "pitch": 0.05, "style": "gallop"}
	match kind:
		"wolf":
			A = {"run": 0.6, "gait": 10.0, "weave": 0.7, "hop": 0.14, "pitch": 0.06, "style": "gallop"}
			_quadruped(bones, parts, {"w": 0.55, "chest": [1.0, 1.62], "len": 1.6, "fx": 0.3, "hx": 0.4, "hip": 1.15, "knee": 0.6, "lw": 0.09, "lean": "slim"})
			head = parts.size()
			bones["neck"] = ["root", Vector3(0, 1.7, 0.2), Vector3.RIGHT, "neck", 0.0, 0.07]
			bones["head"] = ["neck", Vector3(0, 2.0, 0.1), Vector3.RIGHT, "head", 0.0, 0.08]
			parts.append([PackedVector2Array([Vector2(-0.5, 2.0), Vector2(-0.2, 1.78), Vector2(0.2, 1.78), Vector2(0.5, 2.0), Vector2(0.42, 2.5), Vector2(-0.42, 2.5)]), "beast", "f", 0.05, "head", true])
			parts.append([PackedVector2Array([Vector2(-0.2, 1.72), Vector2(0.2, 1.72), Vector2(0.15, 2.06), Vector2(-0.15, 2.06)]), "beast", "f", -0.3, "head", false, true])
			parts.append([Glass.ngon(6, 0.075, Vector2(0, 1.98)), "beast_hard", "f", -0.34, "head", false, true])
			for sd in [-1.0, 1.0]:
				parts.append([Glass.ngon(6, 0.075, Vector2(sd * 0.2, 2.24)), "eye", "f", 0.0, "head", false, true])
				bones["ear%d" % sd] = ["head", Vector3(sd * 0.28, 2.45, 0.08), Vector3.FORWARD, "ear", 0.2 if sd > 0 else 0.0, 0.12]
				parts.append([_tri(Vector2(sd * 0.45, 2.42), Vector2(sd * 0.12, 2.5), Vector2(sd * 0.36, 3.05)), "beast", "f", 0.08, "ear%d" % sd, false])
			parts.append([PackedVector2Array([Vector2(-0.62, 1.45), Vector2(0.62, 1.45), Vector2(0.58, 1.85), Vector2(0.3, 2.02), Vector2(-0.3, 2.02), Vector2(-0.58, 1.85)]), "beast_hard", "f", 0.25, "neck", false])
			bones["tail"] = ["root", Vector3(0, 1.62, 1.75), Vector3.FORWARD, "tail", 0.0, 0.45]
			parts.append([PackedVector2Array([Vector2(-0.08, 1.6), Vector2(0.08, 1.6), Vector2(0.2, 2.3), Vector2(0.0, 2.5), Vector2(-0.2, 2.3)]), "beast", "f", 1.8, "tail", false])
		"bull":
			A = {"run": 0.4, "gait": 7.0, "weave": 0.35, "hop": 0.1, "pitch": 0.04, "style": "trot"}
			_quadruped(bones, parts, {"w": 1.0, "chest": [0.9, 1.95], "len": 2.0, "fx": 0.55, "hx": 0.75, "hip": 1.0, "knee": 0.52, "lw": 0.15, "lean": "heavy"})
			head = parts.size()
			bones["head"] = ["root", Vector3(0, 1.9, 0.1), Vector3.RIGHT, "head", 0.0, 0.06]
			parts.append([PackedVector2Array([Vector2(-0.72, 1.9), Vector2(-0.4, 1.55), Vector2(0.4, 1.55), Vector2(0.72, 1.9), Vector2(0.66, 2.6), Vector2(-0.66, 2.6)]), "beast_hard", "f", 0.0, "head", true])
			parts.append([PackedVector2Array([Vector2(-0.38, 1.5), Vector2(0.38, 1.5), Vector2(0.32, 1.85), Vector2(-0.32, 1.85)]), "beast", "f", -0.25, "head", false, true])
			parts.append([Glass.ngon(10, 0.16, Vector2(0, 1.75)), "eye", "f", -0.28, "head", false, true])
			for sd in [-1.0, 1.0]:
				parts.append([Glass.ngon(6, 0.08, Vector2(sd * 0.36, 2.3)), "eye", "f", -0.02, "head", false, true])
				parts.append([PackedVector2Array([Vector2(sd * 0.6, 2.38), Vector2(sd * 1.15, 2.55), Vector2(sd * 1.1, 2.75), Vector2(sd * 0.66, 2.62)]), "beast", "f", 0.02, "head", false])
				parts.append([_tri(Vector2(sd * 1.1, 2.55), Vector2(sd * 1.45, 3.15), Vector2(sd * 1.17, 2.78)), "beast", "f", 0.02, "head", false])
				parts.append([_tri(Vector2(sd * 0.7, 2.15), Vector2(sd * 1.05, 2.05), Vector2(sd * 0.7, 2.4)), "beast", "f", 0.06, "head", false])
			# the hump over the shoulders
			parts.append([PackedVector2Array([Vector2(-0.8, 1.9), Vector2(0.8, 1.9), Vector2(0.5, 2.25), Vector2(-0.5, 2.25)]), "beast_hard", "f", 0.4, "root", false])
			bones["tail"] = ["root", Vector3(0, 1.85, 2.35), Vector3.FORWARD, "tail", 0.0, 0.5]
			parts.append([PackedVector2Array([Vector2(-0.04, 1.0), Vector2(0.04, 1.0), Vector2(0.05, 1.85), Vector2(-0.05, 1.85)]), "beast", "f", 2.4, "tail", false])
		"deer":
			A = {"run": 0.65, "gait": 6.5, "weave": 1.1, "hop": 0.45, "pitch": 0.1, "style": "bound"}
			_quadruped(bones, parts, {"w": 0.45, "chest": [1.25, 1.82], "len": 1.5, "fx": 0.26, "hx": 0.34, "hip": 1.35, "knee": 0.72, "lw": 0.065, "lean": "slim"})
			head = parts.size()
			bones["neck"] = ["root", Vector3(0, 1.8, 0.25), Vector3.RIGHT, "neck", 0.0, 0.09]
			bones["head"] = ["neck", Vector3(0, 2.05, 0.15), Vector3.RIGHT, "head", 0.0, 0.07]
			parts.append([PackedVector2Array([Vector2(-0.14, 1.75), Vector2(0.14, 1.75), Vector2(0.12, 2.02), Vector2(-0.12, 2.02)]), "beast", "f", 0.15, "neck", false])
			parts.append([PackedVector2Array([Vector2(-0.36, 2.05), Vector2(-0.12, 1.84), Vector2(0.12, 1.84), Vector2(0.36, 2.05), Vector2(0.3, 2.48), Vector2(-0.3, 2.48)]), "beast", "f", 0.0, "head", true])
			parts.append([PackedVector2Array([Vector2(-0.12, 1.8), Vector2(0.12, 1.8), Vector2(0.1, 2.0), Vector2(-0.1, 2.0)]), "beast", "f", -0.22, "head", false, true])
			for sd in [-1.0, 1.0]:
				parts.append([Glass.ngon(6, 0.06, Vector2(sd * 0.17, 2.26)), "eye", "f", -0.02, "head", false, true])
				parts.append([_tri(Vector2(sd * 0.3, 2.35), Vector2(sd * 0.75, 2.5), Vector2(sd * 0.35, 2.48)), "beast", "f", 0.06, "head", false])
				# antlers: a main beam and its tines, all small glass
				var base := Vector2(sd * 0.16, 2.45)
				var tip := Vector2(sd * 0.85, 3.45)
				parts.append([_bar(base, tip, 0.055), "beast", "f", 0.04, "head", false])
				parts.append([_bar(base.lerp(tip, 0.35), base.lerp(tip, 0.35) + Vector2(sd * -0.05, 0.5), 0.04), "beast", "f", 0.04, "head", false])
				parts.append([_bar(base.lerp(tip, 0.65), base.lerp(tip, 0.65) + Vector2(sd * 0.05, 0.45), 0.04), "beast", "f", 0.04, "head", false])
				parts.append([_bar(base.lerp(tip, 0.5), base.lerp(tip, 0.5) + Vector2(sd * 0.42, 0.1), 0.035), "beast", "f", 0.04, "head", false])
			bones["tail"] = ["root", Vector3(0, 1.75, 1.6), Vector3.FORWARD, "tail", 0.0, 0.3]
			parts.append([Glass.ngon(7, 0.13, Vector2(0, 1.85)), "eye", "f", 1.65, "tail", false])
		"monster":
			# a great violet beast, head and shoulders above the others, with horns, fangs and a spiked back
			A = {"run": 0.45, "gait": 5.5, "weave": 0.5, "hop": 0.12, "pitch": 0.04, "style": "trot"}
			_quadruped(bones, parts, {"w": 1.45, "chest": [1.2, 3.3], "len": 3.0, "fx": 0.85, "hx": 1.0, "hip": 1.5, "knee": 0.8, "lw": 0.2, "lean": "heavy", "k1": "monster", "k2": "monster_hard"})
			head = parts.size()
			bones["head"] = ["root", Vector3(0, 3.0, 0.1), Vector3.RIGHT, "head", 0.0, 0.07]
			parts.append([PackedVector2Array([Vector2(-1.05, 3.0), Vector2(-0.6, 2.55), Vector2(0.6, 2.55), Vector2(1.05, 3.0), Vector2(0.95, 3.85), Vector2(-0.95, 3.85)]), "monster_hard", "f", 0.0, "head", true])
			# the jaw and its fangs
			parts.append([PackedVector2Array([Vector2(-0.7, 2.35), Vector2(0.7, 2.35), Vector2(0.55, 2.75), Vector2(-0.55, 2.75)]), "monster", "f", -0.3, "head", false, true])
			for sd in [-1.0, 1.0]:
				parts.append([_tri(Vector2(sd * 0.5, 2.4), Vector2(sd * 0.22, 2.4), Vector2(sd * 0.36, 1.8)), "monster", "f", -0.34, "head", false, true])
				parts.append([Glass.ngon(6, 0.14, Vector2(sd * 0.42, 3.35)), "eye", "f", -0.04, "head", false, true])
				# two horns on each side
				parts.append([_tri(Vector2(sd * 0.75, 3.7), Vector2(sd * 0.4, 3.8), Vector2(sd * 1.2, 4.75)), "monster", "f", 0.08, "head", false])
				parts.append([_tri(Vector2(sd * 1.0, 3.3), Vector2(sd * 1.05, 3.75), Vector2(sd * 1.8, 3.95)), "monster", "f", 0.1, "head", false])
			# the shoulders and the spikes along the back
			parts.append([PackedVector2Array([Vector2(-1.55, 3.0), Vector2(1.55, 3.0), Vector2(1.25, 3.55), Vector2(-1.25, 3.55)]), "monster_hard", "f", 0.45, "root", false])
			for sx in [-0.95, -0.32, 0.32, 0.95]:
				parts.append([_tri(Vector2(sx - 0.25, 3.5), Vector2(sx + 0.25, 3.5), Vector2(sx, 4.25)), "monster", "f", 0.6, "root", false])
			bones["tail"] = ["root", Vector3(0, 2.9, 3.2), Vector3.FORWARD, "tail", 0.0, 0.5]
			parts.append([PackedVector2Array([Vector2(-0.1, 2.0), Vector2(0.1, 2.0), Vector2(0.3, 3.2), Vector2(0.0, 3.6), Vector2(-0.3, 3.2)]), "monster", "f", 3.3, "tail", false])
		"bird":
			A = {"run": 0.75, "gait": 7.0, "weave": 0.9, "hop": 0.0, "pitch": 0.0, "style": "fly"}
			bones["root"] = ["", Vector3(0, EYE, 0.3), Vector3.RIGHT, "root", 0.0, 0.0]
			head = parts.size()
			parts.append([Glass.ngon(9, 0.36, Vector2(0, EYE)), "beast", "f", 0.0, "root", true])
			parts.append([_tri(Vector2(-0.1, EYE + 0.02), Vector2(0.1, EYE + 0.02), Vector2(0.0, EYE - 0.22)), "eye", "f", -0.25, "root", false, true])
			parts.append([Glass.ngon(8, 0.24, Vector2(0, EYE + 0.05)), "beast", "f", -0.18, "root", false, true])
			for sd in [-1.0, 1.0]:
				parts.append([Glass.ngon(6, 0.05, Vector2(sd * 0.11, EYE + 0.1)), "eye", "f", -0.22, "root", false, true])
				var inner := "wi%d" % sd
				var outer := "wo%d" % sd
				bones[inner] = ["root", Vector3(sd * 0.3, EYE, 0.1), Vector3.FORWARD, "wing_in", 0.0, 0.55 * sd]
				bones[outer] = [inner, Vector3(sd * 1.25, EYE + 0.1, 0.1), Vector3.FORWARD, "wing_out", 0.0, 0.45 * sd]
				parts.append([PackedVector2Array([Vector2(sd * 0.28, EYE - 0.14), Vector2(sd * 1.28, EYE - 0.02), Vector2(sd * 1.28, EYE + 0.24), Vector2(sd * 0.28, EYE + 0.2)]) if sd > 0 else PackedVector2Array([Vector2(sd * 0.28, EYE - 0.14), Vector2(sd * 0.28, EYE + 0.2), Vector2(sd * 1.28, EYE + 0.24), Vector2(sd * 1.28, EYE - 0.02)]), "beast", "f", 0.1, inner, false])
				parts.append([PackedVector2Array([Vector2(sd * 1.22, EYE - 0.02), Vector2(sd * 2.3, EYE + 0.2), Vector2(sd * 2.25, EYE + 0.34), Vector2(sd * 1.22, EYE + 0.24)]) if sd > 0 else PackedVector2Array([Vector2(sd * 1.22, EYE - 0.02), Vector2(sd * 1.22, EYE + 0.24), Vector2(sd * 2.25, EYE + 0.34), Vector2(sd * 2.3, EYE + 0.2)]), "beast", "f", 0.1, outer, false])
			# the tail fanned out behind, seen from above
			parts.append([PackedVector2Array([Vector2(-0.12, 0.0), Vector2(0.12, 0.0), Vector2(0.4, 0.75), Vector2(-0.4, 0.75)]), "beast", "top", Vector3(0, EYE - 0.05, 0.3), "root", false])
		"fish":
			A = {"run": 0.5, "gait": 8.0, "weave": 0.0, "hop": 0.0, "pitch": 0.0, "style": "swim"}
			bones["root"] = ["", Vector3(0, EYE, 0), Vector3.FORWARD, "root", 0.0, 0.0]
			bones["mid"] = ["root", Vector3(0.3, EYE, 0), Vector3.FORWARD, "swim", 0.0, 0.12]
			bones["stock"] = ["mid", Vector3(-0.4, EYE, 0), Vector3.FORWARD, "swim", 0.15, 0.2]
			bones["fin"] = ["stock", Vector3(-0.95, EYE, 0), Vector3.FORWARD, "swim", 0.3, 0.3]
			var front := PackedVector2Array([Vector2(0.3, EYE - 0.43)])
			for k in 9:
				var a := -PI * 0.5 + PI * k / 8.0
				var px := cos(a) * 1.0
				if px >= 0.3:
					front.append(Vector2(px, EYE + sin(a) * 0.45))
			front.append(Vector2(0.3, EYE + 0.43))
			head = parts.size()
			parts.append([Glass.ccw(front), "beast", "f", 0.0, "root", true])
			parts.append([PackedVector2Array([Vector2(-0.4, EYE - 0.42), Vector2(0.3, EYE - 0.43), Vector2(0.3, EYE + 0.43), Vector2(-0.4, EYE + 0.42)]), "beast", "f", 0.01, "mid", false])
			parts.append([PackedVector2Array([Vector2(-0.95, EYE - 0.12), Vector2(-0.4, EYE - 0.42), Vector2(-0.4, EYE + 0.42), Vector2(-0.95, EYE + 0.12)]), "beast", "f", 0.02, "stock", false])
			parts.append([PackedVector2Array([Vector2(-0.9, EYE - 0.08), Vector2(-1.6, EYE - 0.6), Vector2(-1.6, EYE + 0.6), Vector2(-0.9, EYE + 0.08)]), "beast", "f", 0.03, "fin", false])
			parts.append([_tri(Vector2(-0.3, EYE + 0.4), Vector2(0.35, EYE + 0.42), Vector2(-0.25, EYE + 0.85)), "beast", "f", 0.02, "mid", false])
			parts.append([_tri(Vector2(0.1, EYE - 0.2), Vector2(0.45, EYE - 0.25), Vector2(-0.05, EYE - 0.55)), "beast", "f", -0.05, "root", false])
			parts.append([Glass.ngon(7, 0.08, Vector2(0.68, EYE + 0.12)), "eye", "f", -0.04, "root", false, true])
	# a world's boss: its own animal, nearly twice the size, slower, and it takes four hits to bring down
	var boss: bool = G.boss_spawn
	var big_k := 1.75 if boss else 1.0
	if boss:
		A.run *= 0.8
	# build the glass (the run's first animal is all thin glass: one ball to the head brings it down)
	var easy: bool = G.opener
	var built := []
	for e in parts:
		if easy and e[1] == "beast_hard":
			e[1] = "beast"
		var plane: String = e[2]
		var p: GPane
		if plane == "f":
			p = G.pane(g, e[0], d + float(e[3]), e[1], -1, e[5] or boss)
		else:
			# a plane seen from above (the back) or from the side (the flanks): turned about its corner
			p = G.pane(g, e[0], d, e[1], -1, false)
			var corner: Vector3 = e[3]
			var bs := Basis(Vector3.RIGHT, -PI * 0.5) if plane == "top" else Basis(Vector3.UP, PI * 0.5)
			var c := Glass.centroid(e[0])
			p.node.transform = Transform3D(bs, Vector3(corner.x, corner.y, -(d + corner.z)) + bs * Vector3(c.x, c.y, 0))
			p.base = p.node.transform
		p.node.mesh = Glass.mosaic_mesh(p.poly, e[1], 0.16 if e[1] != "eye" else 0.06)
		if boss and e[1] != "eye":
			p.node.material_override = _boss_mat()
		built.append(p)
	# the head and the face (snout, nose, eyes, beak): a hit on any of them breaks the whole animal, once
	# (the monster's head takes two balls, and brings six balls back)
	var down := [false]
	var bonus := 6 if kind == MONSTER else 3
	if boss:
		bonus = 10
	for i in built.size():
		if boss:
			break
		if i != head and not (parts[i].size() > 6 and parts[i][6]):
			continue
		var hp: GPane = built[i]
		hp.on_break = func():
			if down[0]:
				return
			down[0] = true
			_felled(G, kind)
			G.chain_break(built.filter(func(q): return q != hp), "%s DOWN  +%d" % [ANIMAL_NAMES[kind], bonus], bonus)
	# the legs: shoot one and the animal stumbles; on the third hit to its legs (sooner, now and then) it falls
	var passby: bool = G.herd_passby
	# in a herd you can move left and right: one that charges keeps turning towards where you are until it is
	# close, then holds its line, so a quick move aside at the last moment lets it go past
	var herd: bool = G.herd_spawn
	var st := {"legs": 0, "hits": 0, "hit_t": -99.0, "side": 1.0, "fall_t": -1.0, "passby": passby, "herd": herd, "aim": 0.0,
		"need": 4 if boss else HITS_TO_FALL, "boss": boss}
	if kind in LEGGED:
		for i in built.size():
			var bn: String = parts[i][4]
			if bn.length() == 3 and bn.substr(0, 2) in LEG_NAMES and bn[2] in ["u", "l"]:
				var leg: String = bn.substr(0, 2)
				built[i].on_break = func(): _hit(G, st, leg, built, down, kind, bonus)
	# every other piece counts too, and so does a hit that only cracks a piece: two hits and it is down
	for i in built.size():
		if not built[i].on_break.is_valid():
			built[i].on_break = func(): _hit(G, st, "", built, down, kind, bonus)
		built[i].on_hold = func(): _hit(G, st, "", built, down, kind, bonus)
	# one that only runs past beside you (in a herd) keeps to its side: it is only in your way if you move into it
	# a new player's first animal: the same glowing rings as a weak spot, on its front legs (shoot here)
	if G.teach_legs or boss:
		for i in built.size():
			if parts[i][4] in ["flu", "fru"] or (boss and (parts[i][4] in ["blu", "bru"] or i == head)):
				_leg_ring(built[i], G.mark_mat)
	# (a boss has no one-ball head: every piece of it counts as a hit)
	# a monster may be only half there: some of them fade out on their own before they reach you
	var ghost: bool = kind == MONSTER and not G.monster_real and G.beast_rng.randf() < 0.5
	var gone_at: float = G.beast_rng.randf_range(22.0, 44.0)
	var gone := [false]
	# moving it all: the skeleton is posed once a frame, and each piece of glass follows its bone
	var lane0 := randf_range(-1.6, 1.6) if not passby else (1.0 if randf() < 0.5 else -1.0) * randf_range(3.3, 3.8)
	var ph := randf() * TAU
	var warned := [false]
	var pose := {"t": -1.0, "ahead": -1.0, "xf": {}}
	for i in built.size():
		var p: GPane = built[i]
		var bone: String = parts[i][4]
		var is_head := i == head
		p.move = func(pp: GPane, t: float, ahead: float):
			if pose.t != t or pose.ahead != ahead:
				pose.t = t
				pose.ahead = ahead
				if herd and not passby and ahead > LOCK_AHEAD:
					st.aim = lerpf(st.aim, G.steer_x, 0.08)
				pose.xf = _pose(G, kind, A, bones, d, t, ahead, lane0, ph, st)
			pp.node.transform = pose.xf[bone] * pp.base
			if big_k != 1.0:
				# grown about the point on the floor under it, where it meets you
				pp.node.transform = Transform3D(Basis.from_scale(Vector3.ONE * big_k), Vector3(0, 0, -d) * (1.0 - big_k)) * pp.node.transform
			if ghost and not gone[0]:
				if ahead < gone_at:
					gone[0] = true
					down[0] = true
					_vanish(G, built, head)
					return
				# it flickers for a few metres before it goes
				pp.node.visible = ahead > gone_at + 14.0 or int(t * 15.0) % 3 != 0
			# it runs at you: what breaks off it flies on at you
			pp.vel = Vector3(0, 0, A.run * G.speed)
			# a charger in a herd that went past you without touching you, by a hair: a near miss
			if is_head and herd and not passby and not down[0] and st.fall_t < 0.0:
				if ahead < 6.0 and not st.has("c0"):
					st.c0 = G.crashes
				elif ahead < -3.0 and st.has("c0") and not st.has("nm"):
					st.nm = true
					var hx: float = pp.node.global_position.x
					if G.crashes == st.c0 and absf(hx - G.cam.global_position.x) < 2.7:
						G.near_miss(pp.node.global_position + Vector3(0, 0, -2.0))
			if is_head and not passby and not warned[0] and ahead < 70.0 and ahead > 20.0:
				warned[0] = true
				G.animal_warn(ANIMAL_NAMES[kind])
	G.mount(G.gates.find(g), kind)


## a hit on an animal that does not break its head: a leg makes it stagger; the second hit of any kind brings
## it down (an animal with legs falls and then goes down in glass, a bird or a fish goes at once)
static func _hit(G, st: Dictionary, leg: String, built: Array, down: Array, kind: String, bonus: int) -> void:
	if down[0] or st.fall_t >= 0.0:
		return
	st.hits += 1
	if leg != "":
		st.legs += 1
		st.hit_t = G.t
		st.side = -1.0 if leg.ends_with("l") else 1.0
	G.sfx.play("heavy", -3.0, randf_range(0.7, 0.85))
	# you feel a leg go: a beat of stillness, a jolt, a buzz
	G.hitstop_until = G._ms() + 55
	G.shake = maxf(G.shake, 0.22)
	G.vibe(18)
	if st.hits < int(st.get("need", HITS_TO_FALL)):
		return
	if kind not in LEGGED:
		down[0] = true
		_felled(G, kind, st.get("boss", false))
		G.chain_break(built.filter(func(q): return q.alive), "%s DOWN  +%d" % [ANIMAL_NAMES[kind], bonus], bonus)
		return
	# down it goes: harmless from here on, and in a moment it breaks
	st.fall_t = G.t
	G.sfx.play("heavy", 0.0, 0.55)
	G.shake = maxf(G.shake, 0.5)
	for p: GPane in built:
		p.blocks = false
	var wait := [0.0]
	G.anims.append(func(dt: float) -> bool:
		wait[0] += dt
		if wait[0] < 0.9:
			return true
		if not down[0]:
			down[0] = true
			_felled(G, kind, st.get("boss", false))
			G.chain_break(built.filter(func(q): return q.alive), "%s FELL  +%d" % [ANIMAL_NAMES[kind], bonus], bonus)
		return false)


## an animal brought down: time slows for a moment and the screen kicks, more for the monster
static func _felled(G, kind: String, boss := false) -> void:
	var big := kind == MONSTER or boss
	G.animal_down(kind)
	if boss:
		G.boss_down()
	G.slow_until = G.t + (0.75 if big else 0.45)
	G.hitstop_until = G._ms() + (90 if big else 60)
	G.fov_kick = maxf(G.fov_kick, 7.0 if big else 4.0)
	G.shake = maxf(G.shake, 0.6 if big else 0.35)
	G.vibe(60 if big else 35)
	if big:
		G.hud.flash_screen(Color("e7c6ff"), 0.35, 0.6)


## a boss is glass with gold in it: the same glass, its shine gold and stronger (one material for all its pieces)
static func _boss_mat() -> Material:
	var base := Glass.glass_mat as ShaderMaterial
	if base == null:
		return Glass.glass_mat
	if _boss_m == null or _boss_m.shader != base.shader:
		_boss_m = base.duplicate() as ShaderMaterial
	for k in ["sky_top", "sky_hor", "ground", "scratch"]:
		_boss_m.set_shader_parameter(k, base.get_shader_parameter(k))
	_boss_m.set_shader_parameter("shine_a", Color("ffd36b"))
	_boss_m.set_shader_parameter("shine_b", Color("ffb627"))
	_boss_m.set_shader_parameter("strength", 1.6)
	_boss_m.set_shader_parameter("film", 1.4)
	return _boss_m


static var _boss_m: ShaderMaterial


## the glowing ring of a weak spot, on a leg: the same sign as everywhere else in the game for "shoot here"
static func _leg_ring(p: GPane, mat: Material) -> void:
	var m := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.17
	tm.outer_radius = 0.24
	m.mesh = tm
	m.material_override = mat
	m.rotation.x = PI * 0.5
	m.position = Vector3(0, 0, Glass.KINDS[p.kind].t * 0.5 + 0.05)
	p.node.add_child(m)


## a monster that was never quite there: it is gone in a flash of light, nothing left to break
static func _vanish(G, built: Array, head: int) -> void:
	var at := Vector3.ZERO
	var hp: GPane = built[head]
	if is_instance_valid(hp.node):
		at = hp.node.global_position
	for p: GPane in built:
		if not p.alive:
			continue
		p.alive = false
		p.blocks = false
		if is_instance_valid(p.node):
			p.node.queue_free()
	G.fx.flash(at, Color("d9a8ff"), 4.0)
	G.fx.spark(at, Color("d9a8ff"), 48, 1.6)
	G.sfx.play("ring", -2.0, 0.6)


## a four-legged body: the chest you see head on, the back seen from above, the flanks from the side,
## and four legs of two parts each (a thigh on the hip, a shin on the knee, a paw)
static func _quadruped(bones: Dictionary, parts: Array, Q: Dictionary) -> void:
	var k1: String = Q.get("k1", "beast")
	var k2: String = Q.get("k2", "beast_hard")
	var w: float = Q.w
	var y0: float = Q.chest[0]
	var y1: float = Q.chest[1]
	var ln: float = Q.len
	parts.append([PackedVector2Array([Vector2(-w, y0 + 0.1), Vector2(-w * 0.6, y0), Vector2(w * 0.6, y0), Vector2(w, y0 + 0.1), Vector2(w, y1 - 0.1), Vector2(w * 0.7, y1), Vector2(-w * 0.7, y1), Vector2(-w, y1 - 0.1)]), k2, "f", 0.35, "root", true])
	# the back, from the shoulders to the haunches
	parts.append([PackedVector2Array([Vector2(-w * 0.8, 0.0), Vector2(w * 0.8, 0.0), Vector2(w * 0.9, ln * 0.7), Vector2(w * 0.6, ln), Vector2(-w * 0.6, ln), Vector2(-w * 0.9, ln * 0.7)]), k1, "top", Vector3(0, y1 - 0.02, 0.4), "root", false])
	for sd in [-1.0, 1.0]:
		# a flank: deep at the chest, tucked up at the belly, round at the haunch
		var tuck := 0.18 if Q.lean == "slim" else 0.05
		parts.append([PackedVector2Array([Vector2(0.0, y0), Vector2(ln, y0 + tuck), Vector2(ln, y1 - 0.05), Vector2(ln * 0.5, y1), Vector2(0.0, y1 - 0.02)]), k1, "side", Vector3(sd * w * 0.92, 0.0, 0.4), "root", false])
	var hip: float = Q.hip
	var knee: float = Q.knee
	var lw: float = Q.lw
	# where each leg sits and its place in the gait
	var legs := [["fl", -Q.fx, 0.45], ["fr", Q.fx, 0.45], ["hl", -Q.hx, 0.4 + ln], ["hr", Q.hx, 0.4 + ln]]
	for L in legs:
		var nm: String = L[0]
		var x: float = L[1]
		var z: float = L[2]
		bones[nm + "u"] = ["root", Vector3(x, hip, z), Vector3.RIGHT, "leg_up", 0.0, 0.5]
		bones[nm + "l"] = [nm + "u", Vector3(x, knee, z), Vector3.RIGHT, "leg_lo", 0.0, 0.8 if nm.begins_with("f") else -0.6]
		parts.append([Glass.rect(x - lw, x + lw, knee - 0.04, hip + 0.08), k1, "f", z, nm + "u", false])
		parts.append([Glass.rect(x - lw * 0.75, x + lw * 0.75, 0.13, knee + 0.02), k1, "f", z, nm + "l", false])
		parts.append([Glass.rect(x - lw * 1.15, x + lw * 1.15, 0.05, 0.15), k2, "f", z - 0.04, nm + "l", false])


## when each leg of a gait comes down (0..1 of a stride)
const GAITS := {
	"gallop": {"fl": 0.0, "fr": 0.1, "hl": 0.5, "hr": 0.6},
	"trot": {"fl": 0.0, "hr": 0.0, "fr": 0.5, "hl": 0.5},
	"bound": {"fl": 0.0, "fr": 0.04, "hl": 0.5, "hr": 0.54},
}


## where every bone of the animal is now: the whole body (running at you, bobbing, pitching, leaning into
## its turns), then each bone turned about its joint on top of its parent
## how far off one in a herd stops turning towards you and holds its line
const LOCK_AHEAD := 11.0


static func _pose(_G, _kind: String, A: Dictionary, bones: Dictionary, d: float, t: float, ahead: float, lane0: float, ph: float, st: Dictionary) -> Dictionary:
	var phi: float = t * A.gait + ph
	# in the last thirty metres it turns into your way; one in a herd that only runs past keeps to its side
	var home := clampf(ahead / 30.0, 0.0, 1.0) if not st.get("passby", false) else 1.0
	var aim: float = st.get("aim", 0.0)
	var lx := func(tt: float) -> float: return aim + (lane0 - aim) * home + sin(tt * 1.3 + ph) * A.weave * home + sin(tt * 2.0 + ph) * 0.12
	var x: float = lx.call(t)
	var vx: float = (lx.call(t + 0.05) - x) / 0.05
	var y := 0.0
	var pitch := 0.0
	var roll := -vx * 0.09
	var z: float = -ahead * A.run
	var mirror := 1.0
	var spin := 0.0
	match A.style:
		"gallop", "trot":
			y = A.hop * (0.5 + 0.5 * sin(phi * 2.0))
			pitch = sin(phi) * A.pitch
		"bound":
			y = A.hop * maxf(0.0, sin(phi))
			pitch = cos(phi) * A.pitch
		"fly":
			# it dives out of the sky as it comes, rising a little on each beat of its wings
			var k := clampf((ahead - 12.0) / 40.0, 0.0, 1.0)
			y = 5.0 * k * k + sin(phi) * 0.12
			pitch = 0.25 * k
			roll = -vx * 0.2
		"swim":
			# leaping from side to side across the way, nose up as it rises and down as it falls
			var u := fposmod(t * 0.55 + ph, 2.0)
			var dir := 1.0 if u < 1.0 else -1.0
			var f := fposmod(u, 1.0)
			x = lerpf(-2.6, 2.6, f) * dir * home + x * (1.0 - home)
			y = sin(f * PI) * 1.3 - 0.5
			if home < 0.3:
				y = lerpf(0.0, y, home / 0.3)
			mirror = dir
			spin = cos(f * PI) * 0.5 * dir
			roll = 0.0
	# legs shot off: it limps (sinks and sways on every step), and a fresh hit makes it stagger
	var legs: int = st.legs
	if legs > 0:
		var stag := exp(-(t - st.hit_t) * 2.5)
		y -= 0.1 * legs
		roll += sin(phi) * 0.06 * legs + st.side * stag * 0.4
		pitch += stag * 0.22
		x += st.side * stag * 0.45
		z *= 1.0 - 0.1 * legs
	# and down: over on its side, sinking, the legs still
	if st.fall_t >= 0.0:
		var k := clampf((t - st.fall_t) / 0.55, 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		roll += st.side * 1.45 * k
		pitch += 0.12 * k
		y -= 0.25 * k
	var rb: Array = bones["root"]
	var rp: Vector3 = rb[1]
	var piv := Vector3(rp.x, rp.y, -(d + rp.z))
	var rot := Basis(Vector3.FORWARD, roll) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.FORWARD, spin)
	if mirror < 0.0:
		rot = rot * Basis.from_scale(Vector3(-1, 1, 1))
	var root := Transform3D(Basis(), Vector3(x, y, z)) * Transform3D(Basis(), piv) * Transform3D(rot, Vector3.ZERO) * Transform3D(Basis(), -piv)
	var out := {"root": root}
	var gait: Dictionary = GAITS.get(A.style, {})
	for name in bones:
		_bone(name, bones, out, gait, phi, d)
	return out


static func _bone(name: String, bones: Dictionary, out: Dictionary, gait: Dictionary, phi: float, d: float) -> Transform3D:
	if out.has(name):
		return out[name]
	var b: Array = bones[name]
	var parent: Transform3D = _bone(b[0], bones, out, gait, phi, d)
	var key: String = b[3]
	var amt: float = b[5]
	var off: float = gait.get(name.substr(0, 2), 0.0) * TAU
	var a := 0.0
	match key:
		"leg_up":
			a = sin(phi + off) * amt
		"leg_lo":
			# the knee folds as the leg swings forward, and is straight while it bears the weight
			a = maxf(0.0, sin(phi + off + PI * 0.5)) * amt
		"neck":
			a = sin(phi * 2.0) * amt
		"head":
			a = -sin(phi * 2.0 + 0.4) * amt
		"ear":
			a = sin(phi * 2.0 + b[4] * TAU) * amt
		"tail":
			a = sin(phi * 0.5) * amt
		"wing_in":
			a = sin(phi) * amt
		"wing_out":
			a = sin(phi - 0.7) * amt
		"swim":
			a = sin(phi - b[4] * TAU) * amt
	var pv: Vector3 = b[1]
	var p := Vector3(pv.x, pv.y, -(d + pv.z))
	var xf := parent * Transform3D(Basis(), p) * Transform3D(Basis(b[2], a), Vector3.ZERO) * Transform3D(Basis(), -p)
	out[name] = xf
	return xf


static func _tri(a: Vector2, b: Vector2, c: Vector2) -> PackedVector2Array:
	return Glass.ccw(PackedVector2Array([a, b, c]))


## a straight bar of glass from a to b
static func _bar(a: Vector2, b: Vector2, w: float) -> PackedVector2Array:
	var n := (b - a).normalized().orthogonal() * w
	return Glass.ccw(PackedVector2Array([a - n, b - n, b + n, a + n]))
