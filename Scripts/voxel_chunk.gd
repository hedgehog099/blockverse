extends Node3D

const CHUNK_SIZE := 16
const WORLD_HEIGHT := 40

var world: Node
var chunk_coord := Vector2i.ZERO
var mesh_instance: MeshInstance3D

const DIRECTIONS: Array[Vector3i] = [
	Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT,
	Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK
]

const FACE_CORNERS: Array = [
	[Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 0, 0)],
	[Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0)],
	[Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(1, 0, 1)]
]


func build(owner_world: Node, coordinate: Vector2i) -> void:
	world = owner_world
	chunk_coord = coordinate
	position = Vector3(coordinate.x * CHUNK_SIZE, 0, coordinate.y * CHUNK_SIZE)
	_rebuild_mesh()


func _rebuild_mesh() -> void:
	if mesh_instance != null:
		mesh_instance.queue_free()
		for child in get_children():
			if child is StaticBody3D:
				child.queue_free()

	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	for local_x in CHUNK_SIZE:
		for local_z in CHUNK_SIZE:
			var world_x: int = chunk_coord.x * CHUNK_SIZE + local_x
			var world_z: int = chunk_coord.y * CHUNK_SIZE + local_z
			for y in WORLD_HEIGHT:
				var block_id: int = world.get_block(Vector3i(world_x, y, world_z))
				if block_id == 0:
					continue
				for face_index in 6:
					var neighbor := Vector3i(world_x, y, world_z) + DIRECTIONS[face_index]
					if world.get_block(neighbor) == 0:
						_append_face(
							Vector3(local_x, y, local_z),
							face_index,
							world.block_color(block_id, face_index),
							vertices, normals, colors, indices
						)

	if vertices.is_empty():
		return

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.92
	mesh.surface_set_material(0, material)

	mesh_instance = MeshInstance3D.new()
	mesh_instance.mesh = mesh
	add_child(mesh_instance)

	var body := StaticBody3D.new()
	body.name = "TerrainCollision"
	var collider := CollisionShape3D.new()
	collider.shape = mesh.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)


func _append_face(
	block_origin: Vector3,
	face_index: int,
	color: Color,
	vertices: PackedVector3Array,
	normals: PackedVector3Array,
	colors: PackedColorArray,
	indices: PackedInt32Array
) -> void:
	var base := vertices.size()
	var corners: Array = FACE_CORNERS[face_index]
	var normal := Vector3(DIRECTIONS[face_index])
	for corner in corners:
		vertices.append(block_origin + corner)
		normals.append(normal)
		colors.append(color)
	indices.append_array(PackedInt32Array([
		base, base + 1, base + 2,
		base, base + 2, base + 3
	]))
