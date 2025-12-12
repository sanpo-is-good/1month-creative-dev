#ifdef GL_ES
precision mediump float;
#endif

uniform float u_time;

void main() {
	float anime = abs(sin(u_time));
	gl_FragColor = vec4(1.0,anime,1.0,1.0);
}

