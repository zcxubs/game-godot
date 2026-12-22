shader_type sky;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 5; i++) {
		value += noise(p) * amplitude;
		p *= 2.03;
		amplitude *= 0.5;
	}
	return value;
}

void sky() {
	float height = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 color = mix(vec3(0.72, 0.84, 0.95), vec3(0.16, 0.42, 0.85), pow(height, 0.5));
	float sun = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
	color += vec3(1.0, 0.92, 0.75) * (pow(sun, 900.0) * 3.0 + pow(sun, 8.0) * 0.18);

	if (EYEDIR.y > 0.0) {
		vec2 uv = EYEDIR.xz / (EYEDIR.y + 0.15) * 1.6 + vec2(TIME * 0.015, 0.0);
		float cover = smoothstep(0.46, 0.72, fbm(uv));
		float shade = smoothstep(0.45, 0.8, fbm(uv + LIGHT0_DIRECTION.xz * 0.2));
		vec3 cloud = mix(vec3(1.0, 0.98, 0.95), vec3(0.62, 0.68, 0.8), shade);
		color = mix(color, cloud, cover * smoothstep(0.0, 0.18, EYEDIR.y));
	}
	COLOR = color;
}
