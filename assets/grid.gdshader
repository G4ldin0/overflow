shader_type canvas_item;

uniform vec2 size;

varying vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 output = texture(TEXTURE, UV);
	if (mod(world_position.x, 128.0) < 2.5 || mod(world_position.x, 128.0) > 125.5 ||
		mod(world_position.y, 128.0) < 2.5 || mod(world_position.y, 128.0) > 125.5)
		COLOR.rgb = vec3(0.0, 0.0, 0.0);
	else COLOR = output;
	
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
