shader_type canvas_item;
// Dress-Up Layer 1 (AD-4): palette swap for Lily's hair and tunic on Ye_Oldy_Girl_02_0.png.
// Source colors are fixed by the sheet; DressUpController sets the target uniforms per palette.
// Uniforms are plain vec3 (no source_color hint) so values compare in the sheet's raw sRGB space.

const vec3 KEY_COLOR = vec3(0.9608, 0.3176, 1.0);          // #F551FF background
const vec3 SRC_HAIR_MAIN = vec3(0.7804, 0.4392, 0.1608);   // #C77029
const vec3 SRC_HAIR_SHADOW = vec3(0.5686, 0.2941, 0.2000); // #914B33
const vec3 SRC_TUNIC_MAIN_A = vec3(0.2431, 0.6039, 0.8549);   // #3E9ADA
const vec3 SRC_TUNIC_MAIN_B = vec3(0.2588, 0.6039, 0.8431);   // #429AD7
const vec3 SRC_TUNIC_SHADOW_A = vec3(0.2745, 0.3961, 0.7843); // #4665C8
const vec3 SRC_TUNIC_SHADOW_B = vec3(0.2863, 0.3686, 0.7725); // #495EC5
const float TOLERANCE = 0.012;

uniform vec3 hair_main = vec3(1.0, 0.6196, 0.7961);    // #FF9ECB
uniform vec3 hair_shadow = vec3(0.8392, 0.4078, 0.6196); // #D6689E
uniform vec3 tunic_main = vec3(0.2431, 0.6039, 0.8549);
uniform vec3 tunic_shadow = vec3(0.2745, 0.3961, 0.7843);

varying vec4 modulate_color;

bool near(vec3 a, vec3 b) {
	return distance(a, b) < TOLERANCE;
}

void vertex() {
	modulate_color = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (near(c.rgb, KEY_COLOR)) {
		c.a = 0.0;
	} else if (near(c.rgb, SRC_HAIR_MAIN)) {
		c.rgb = hair_main;
	} else if (near(c.rgb, SRC_HAIR_SHADOW)) {
		c.rgb = hair_shadow;
	} else if (near(c.rgb, SRC_TUNIC_MAIN_A) || near(c.rgb, SRC_TUNIC_MAIN_B)) {
		c.rgb = tunic_main;
	} else if (near(c.rgb, SRC_TUNIC_SHADOW_A) || near(c.rgb, SRC_TUNIC_SHADOW_B)) {
		c.rgb = tunic_shadow;
	}
	COLOR = c * modulate_color;
}
