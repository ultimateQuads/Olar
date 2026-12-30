#version 110
uniform sampler2D uTex;
uniform float uUseTex, uFlash, uFog, uClip;
uniform vec3 uLightPos[4];
uniform vec3 uLightCol[4];
uniform vec3 uAmbient, uEye, uDir;
varying vec3 vPos;
varying vec3 vNormal;
void main() {
    if (vPos.x > uClip) discard;
    vec4 base = gl_Color;
    if (uUseTex > 0.5) base *= texture2D(uTex, gl_TexCoord[0].st);
    vec3 n = normalize(vNormal);
    vec3 view = normalize(uEye - vPos);
    if (dot(n, view) < 0.0) n = -n;
    vec3 light = uAmbient;
    for (int i = 0; i < 4; i++) {
        if (uLightCol[i] == vec3(0.0)) continue;
        vec3 d = uLightPos[i] - vPos;
        float dist = length(d);
        light += uLightCol[i] * max(dot(n, d / dist), 0.0) / (0.65 + 0.12 * dist * dist);
    }
    vec3 toPoint = -view;
    float spot = smoothstep(0.90, 0.96, dot(toPoint, uDir));
    light += uFlash * spot * vec3(1.6, 1.5, 1.3) * max(dot(n, view), 0.0)
             / (0.6 + 0.15 * length(uEye - vPos));
    vec3 color = base.rgb * (light + vec3(gl_TexCoord[0].p));
    float f = uFog * length(uEye - vPos);
    color = mix(vec3(0.02, 0.03, 0.08), color, exp(-f * f));
    gl_FragColor = vec4(color, base.a);
}
