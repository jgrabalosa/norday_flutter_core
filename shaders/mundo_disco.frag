#version 460 core
// La galaxia vista de lejos (Profundidad): el cielo quieto, el disco de polvo
// y las galaxias vecinas, en una sola pasada. Cada foto del disco se lleva del
// píxel al plano de la galaxia, se gira y se vuelve a la foto: así un dibujo
// quieto da vueltas en perspectiva.
//
// Todo en una pasada, y no una capa encima de otra, porque la mezcla que suma
// luz sin quemar (`screen`) no la hace la tarjeta gráfica por su cuenta: en
// Impeller obliga a copiar la pantalla por cada capa.
precision highp float;

#include <flutter/runtime_effect.glsl>

uniform vec2 uCentro;
uniform vec2 uVista;
uniform float uEscala;
uniform vec2 uCielo;      // Lo que mide el cielo en pantalla.
uniform vec2 uTamDisco;
uniform vec2 uTamVecinas;
uniform vec2 uAlfaDisco;  // El del disco A y el del B.
uniform vec2 uRazon;
uniform vec2 uAlfaVecinas;
uniform vec2 uEscalaVecinas;
uniform float uEncoge;    // Lo que se encoge el disco A al nacer la galaxia.
uniform float uGiro;
uniform float uFoco;
uniform vec3 uOjo;
uniform vec3 uFrente;
uniform vec3 uDerecha;
uniform vec3 uArriba;

uniform sampler2D uFotoCielo;
uniform sampler2D uDiscoA;
uniform sampler2D uDiscoB;
uniform sampler2D uVecinasA;
uniform sampler2D uVecinasB;

out vec4 fragColor;

const float PLUMA = 0.12;

vec3 conLuz(vec3 fondo, vec3 luz) { return luz + fondo * (1.0 - luz); }

float borde(vec2 uv) {
  vec2 b = smoothstep(vec2(0.0), vec2(PLUMA), uv) *
           smoothstep(vec2(0.0), vec2(PLUMA), 1.0 - uv);
  return b.x * b.y;
}

float dentro(vec2 uv) {
  vec2 d = step(vec2(0.0), uv) * step(uv, vec2(1.0));
  return d.x * d.y;
}

// Dónde cae en la foto del disco un punto de su plano.
vec2 enFoto(vec3 punto) {
  vec3 q = punto - uOjo;
  float k = uFoco / dot(q, uFrente);
  return vec2(dot(q, uDerecha), -dot(q, uArriba)) * k / uTamDisco + 0.5;
}

void main() {
  vec2 pantalla = FlutterFragCoord().xy - uCentro;
  // En espejo: en una pantalla alargada la foto no llega abajo del todo.
  vec2 uvCielo = pantalla / uCielo + 0.5;
  vec3 color = texture(uFotoCielo, 1.0 - abs(1.0 - abs(uvCielo))).rgb;

  vec2 p = pantalla / uEscala + uVista;
  vec2 pd = p / uEncoge;
  vec3 rayo = uFrente * uFoco + uDerecha * pd.x - uArriba * pd.y;
  vec3 plano = uOjo + rayo * (-uOjo.z / rayo.z);
  float c = cos(uGiro);
  float s = sin(uGiro);
  plano = vec3(plano.x * c + plano.y * s, plano.y * c - plano.x * s, 0.0);

  vec2 uvA = enFoto(plano * uRazon.x);
  color = conLuz(
      color, texture(uDiscoA, uvA).rgb * (uAlfaDisco.x * dentro(uvA)));
  vec2 uvB = enFoto(plano * uRazon.y);
  color = conLuz(
      color, texture(uDiscoB, uvB).rgb * (uAlfaDisco.y * dentro(uvB)));

  vec2 vecA = p / (uEscalaVecinas.x * uTamVecinas) + 0.5;
  color = conLuz(
      color, texture(uVecinasA, vecA).rgb * (uAlfaVecinas.x * borde(vecA)));
  vec2 vecB = p / (uEscalaVecinas.y * uTamVecinas) + 0.5;
  color = conLuz(
      color, texture(uVecinasB, vecB).rgb * (uAlfaVecinas.y * borde(vecB)));

  fragColor = vec4(color, 1.0);
}
