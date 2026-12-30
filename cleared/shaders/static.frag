#version 110
uniform sampler2D uTex;
uniform float uUseTex, uClip;
varying vec3 vLight;
varying float vFog, vX;
void main() {
    if (vX > uClip) discard;
    vec4 base = gl_Color;
    if (uUseTex > 0.5) base *= texture2D(uTex, gl_TexCoord[0].st);
    gl_FragColor = vec4(mix(vec3(0.02, 0.03, 0.08), base.rgb * vLight, vFog), base.a);
}
