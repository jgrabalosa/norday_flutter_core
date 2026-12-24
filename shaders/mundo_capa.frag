#version 460 core
// Una foto a pantalla completa con los bordes difuminados: el paso de una
// nebulosa a la siguiente, sin que se vea el canto de la que se va.
precision highp float;

#include <flutter/runtime_effect.glsl>

uniform vec2 uCentro;   // Dónde cae el centro de la foto.
uniform vec2 uMedida;   // Lo que mide la foto en pantalla.
uniform float uAlfa;
uniform float uPluma;   // Cuánto se difumina, en partes de la foto.

uniform sampler2D uFoto;

out vec4 fragColor;

void main() {
  vec2 uv = (FlutterFragCoord().xy - uCentro) / uMedida + 0.5;
  vec2 b = smoothstep(vec2(0.0), vec2(uPluma), uv) *
           smoothstep(vec2(0.0), vec2(uPluma), 1.0 - uv);
  float a = uAlfa * b.x * b.y;
  fragColor = vec4(texture(uFoto, uv).rgb * a, a);
}
