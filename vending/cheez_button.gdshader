shader_type canvas_item;

uniform bool enable = false;
uniform vec4 modulate = vec4(1);

void fragment() {
	if (enable) {
		float g = dot(COLOR.rgb, vec3(1)) / 3.0;
		COLOR = vec4(g,g,g,COLOR.a) * modulate;
	}
}
