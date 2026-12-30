#version 110
// light is already baked into the vertices; only the flashlight and fog are live
uniform float uFlash, uFog;
uniform vec3 uEye, uDir;
varying vec3 vLight;
varying float vFog, vX;
void main() {
    vec3 toEye = uEye - gl_Vertex.xyz;
    float dist = length(toEye);
    vec3 view = toEye / dist;
    vLight = gl_MultiTexCoord1.rgb;
    if (uFlash > 0.5)
        vLight += smoothstep(0.90, 0.96, dot(-view, uDir)) * vec3(1.6, 1.5, 1.3)
                  * abs(dot(gl_Normal, view)) / (0.6 + 0.15 * dist);
    float f = uFog * dist;
    vFog = exp(-f * f);
    vX = gl_Vertex.x;
    gl_FrontColor = gl_Color;
    gl_TexCoord[0] = gl_MultiTexCoord0;
    gl_Position = gl_ModelViewProjectionMatrix * gl_Vertex;
}
