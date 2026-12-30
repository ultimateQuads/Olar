#version 110
varying vec3 vPos;
varying vec3 vNormal;
void main() {
    vPos = gl_Vertex.xyz;
    vNormal = gl_Normal;
    gl_FrontColor = gl_Color;
    gl_TexCoord[0] = gl_MultiTexCoord0;
    gl_Position = gl_ModelViewProjectionMatrix * gl_Vertex;
}
