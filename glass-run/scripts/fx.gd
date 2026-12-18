## Little effects: sparks and glitter where glass is hit, glass bursting into cubes, a flash of light,
## trails behind the balls and beams of light from a prism. Made once and reused.
class_name Fx
extends Node3D

var cam: Camera3D
var sparks: Array[CPUParticles3D] = []
var crumbs: Array[CPUParticles3D] = []
var glints: Array[CPUParticles3D] = []
var _gi := 0
var _si := 0
var _ci := 0
var light: OmniLight3D
var lines: ImmediateMesh
var line_node: MeshInstance3D
var beams: Array = []
var quality := 1


func setup(camera: Camera3D, glow: Texture2D) -> void:
	cam = camera
	var spark_mat := StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	spark_mat.vertex_color_use_as_albedo = true
	spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	spark_mat.albedo_texture = glow
	var q := QuadMesh.new()
	q.size = Vector2(0.12, 0.12)
	q.material = spark_mat
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	for i in 8:
		var p := CPUParticles3D.new()
		p.one_shot = true
		p.emitting = false
		p.amount = 28
		p.lifetime = 0.55
		p.explosiveness = 1.0
		p.direction = Vector3(0, 0, 1)
		p.spread = 180.0
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 8.0
		p.gravity = Vector3(0, -7, 0)
		p.damping_min = 2.0
		p.damping_max = 4.0
		p.scale_amount_min = 0.4
		p.scale_amount_max = 1.2
		p.color_ramp = fade
		p.mesh = q
		p.local_coords = false
		add_child(p)
		sparks.append(p)
	# little cubes of tempered glass
	var cube_mat := StandardMaterial3D.new()
	cube_mat.vertex_color_use_as_albedo = true
	cube_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cube_mat.roughness = 0.05
	cube_mat.metallic = 0.3
	var bx := BoxMesh.new()
	bx.size = Vector3(0.06, 0.06, 0.06)
	bx.material = cube_mat
	var fade2 := Gradient.new()
	fade2.set_color(0, Color(1, 1, 1, 1))
	fade2.add_point(0.8, Color(1, 1, 1, 0.9))
	fade2.set_color(1, Color(1, 1, 1, 0))
	for i in 3:
		var p := CPUParticles3D.new()
		p.one_shot = true
		p.emitting = false
		p.amount = 70
		p.lifetime = 1.4
		p.explosiveness = 0.95
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(1.0, 1.0, 0.05)
		p.direction = Vector3(0, 0.3, -1)
		p.spread = 70.0
		p.initial_velocity_min = 1.5
		p.initial_velocity_max = 5.5
		p.gravity = Vector3(0, -14, 0)
		p.angular_velocity_min = -400.0
		p.angular_velocity_max = 400.0
		p.scale_amount_min = 0.5
		p.scale_amount_max = 1.3
		p.color_ramp = fade2
		p.mesh = bx
		p.local_coords = false
		add_child(p)
		crumbs.append(p)
	# glitter: tiny bits of glass that hang in the air after a break and twinkle as they turn in the light
	var twinkle := Gradient.new()
	twinkle.set_color(0, Color(1, 1, 1, 0))
	for k in 9:
		var at := 0.06 + k * 0.1
		twinkle.add_point(at, Color(1, 1, 1, 1.0 if k % 2 == 0 else 0.25))
	twinkle.set_color(twinkle.get_point_count() - 1, Color(1, 1, 1, 0))
	var gq := QuadMesh.new()
	gq.size = Vector2(0.07, 0.07)
	gq.material = spark_mat
	for i in 4:
		var p := CPUParticles3D.new()
		p.one_shot = true
		p.emitting = false
		p.amount = 36
		p.lifetime = 1.3
		p.explosiveness = 0.9
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 0.5
		p.direction = Vector3(0, 0.4, 1)
		p.spread = 160.0
		p.initial_velocity_min = 0.6
		p.initial_velocity_max = 3.2
		p.gravity = Vector3(0, -1.6, 0)
		p.damping_min = 1.0
		p.damping_max = 2.5
		p.scale_amount_min = 0.5
		p.scale_amount_max = 1.4
		p.color_ramp = twinkle
		p.mesh = gq
		p.local_coords = false
		add_child(p)
		glints.append(p)
	light = OmniLight3D.new()
	light.omni_range = 7.0
	light.light_energy = 0.0
	light.visible = false
	add_child(light)
	# trails and beams: one mesh redrawn each frame
	lines = ImmediateMesh.new()
	line_node = MeshInstance3D.new()
	line_node.mesh = lines
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.vertex_color_use_as_albedo = true
	lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	lm.cull_mode = BaseMaterial3D.CULL_DISABLED
	line_node.material_override = lm
	line_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(line_node)


func spark(pos: Vector3, col: Color, n := 28, speed := 1.0) -> void:
	var p := sparks[_si]
	_si = (_si + 1) % sparks.size()
	p.global_position = pos
	p.amount = maxi(6, int(n * (1.0 if quality > 0 else 0.5)))
	p.color = col
	p.initial_velocity_max = 8.0 * speed
	p.restart()
	p.emitting = true


func crumble(pos: Vector3, basis: Basis, half: Vector2, col: Color, dir: Vector3) -> void:
	var p := crumbs[_ci]
	_ci = (_ci + 1) % crumbs.size()
	p.global_position = pos
	p.emission_box_extents = Vector3(half.x, half.y, 0.05)
	p.global_transform = Transform3D(basis, pos)
	p.direction = (basis.inverse() * (dir + Vector3(0, 0.3, 0))).normalized()
	p.color = col
	p.amount = 70 if quality > 0 else 35
	p.restart()
	p.emitting = true


func glitter(pos: Vector3, col: Color, size := 1.0) -> void:
	var p := glints[_gi]
	_gi = (_gi + 1) % glints.size()
	p.global_position = pos
	p.emission_sphere_radius = 0.3 + 0.4 * size
	p.amount = maxi(8, int(36 * size * (1.0 if quality > 0 else 0.4)))
	p.color = col.lerp(Color.WHITE, 0.55)
	p.restart()
	p.emitting = true


func flash(pos: Vector3, col: Color, energy := 2.5) -> void:
	light.global_position = pos
	light.light_color = col
	light.light_energy = energy
	light.visible = true


func beam(a: Vector3, b: Vector3, col: Color, life := 0.6, width := 0.07) -> void:
	beams.append({"a": a, "b": b, "c": col, "t": 0.0, "life": life, "w": width})


## a soft round glow facing the camera: bright in the middle, gone at the edge
func _glow(at: Vector3, r: float, col: Color) -> void:
	var view := (cam.global_position - at).normalized()
	var u := view.cross(Vector3.UP).normalized()
	if u.length_squared() < 0.5:
		u = Vector3.RIGHT
	var v := u.cross(view).normalized()
	var mid := Color(col, 0.75)
	var edge := Color(col, 0.0)
	for i in 8:
		var a0 := TAU * i / 8.0
		var a1 := TAU * (i + 1) / 8.0
		lines.surface_set_color(mid)
		lines.surface_add_vertex(at)
		lines.surface_set_color(edge)
		lines.surface_add_vertex(at + (u * cos(a0) + v * sin(a0)) * r)
		lines.surface_set_color(edge)
		lines.surface_add_vertex(at + (u * cos(a1) + v * sin(a1)) * r)


func _quad_line(a: Vector3, b: Vector3, w0: float, w1: float, c0: Color, c1: Color) -> void:
	var view := (cam.global_position - (a + b) * 0.5).normalized()
	var d := (b - a)
	if d.length_squared() < 1e-8:
		return
	var side := d.cross(view).normalized()
	var a0 := a + side * w0
	var a1 := a - side * w0
	var b0 := b + side * w1
	var b1 := b - side * w1
	lines.surface_set_color(c0)
	lines.surface_add_vertex(a0)
	lines.surface_set_color(c1)
	lines.surface_add_vertex(b0)
	lines.surface_add_vertex(b1)
	lines.surface_set_color(c0)
	lines.surface_add_vertex(a0)
	lines.surface_set_color(c1)
	lines.surface_add_vertex(b1)
	lines.surface_set_color(c0)
	lines.surface_add_vertex(a1)


var _t := 0.0


## each frame: the light fades, trails and beams are drawn
func step(dt: float, trails: Array) -> void:
	_t += dt
	if light.visible:
		light.light_energy *= exp(-dt * 14.0)
		if light.light_energy < 0.05:
			light.visible = false
	lines.clear_surfaces()
	var any := false
	for tr in trails:
		var pts: Array = tr.pts
		if pts.size() >= 2:
			any = true
			break
	if not any and beams.is_empty():
		return
	lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	# a triangle of nothing, so the surface is never empty
	lines.surface_set_color(Color(0, 0, 0, 0))
	for k in 3:
		lines.surface_add_vertex(cam.global_position + Vector3(0, -50, 0))
	for tr in trails:
		var pts: Array = tr.pts
		var col: Color = tr.col
		var w: float = tr.get("w", 0.06)
		var rb: bool = tr.get("rb", false)
		var a0 := 0.5 if w <= 0.06 else 0.75
		var n := pts.size()
		for k in range(n - 1):
			var f0 := float(k) / n
			var f1 := float(k + 1) / n
			var c0 := col
			var c1 := col
			if rb:
				# the rainbow trail: the colours run along it
				var h := _t * 0.6
				c0 = Color.from_hsv(fmod(h + f0 * 0.8, 1.0), 0.65, 1.0)
				c1 = Color.from_hsv(fmod(h + f1 * 0.8, 1.0), 0.65, 1.0)
			_quad_line(pts[k], pts[k + 1], w * f0, w * f1, Color(c0, a0 * f0), Color(c1, a0 * f1))
		# a trail you chose also glows round the ball, so you see it from behind too
		if w > 0.06 and n > 0:
			var gc := col if not rb else Color.from_hsv(fmod(_t * 0.6 + 0.8, 1.0), 0.65, 1.0)
			_glow(pts[n - 1], 0.3 + w * 3.0, gc)
	var j := beams.size() - 1
	while j >= 0:
		var b: Dictionary = beams[j]
		b.t += dt
		var k: float = b.t / b.life
		if k >= 1.0:
			beams.remove_at(j)
		else:
			var col: Color = b.c
			var a := 1.0 - k
			_quad_line(b.a, b.b, b.w, b.w, Color(col, a), Color(col, a * 0.8))
			_quad_line(b.a, b.b, b.w * 0.35, b.w * 0.35, Color(1, 1, 1, a), Color(1, 1, 1, a))
		j -= 1
	lines.surface_end()
