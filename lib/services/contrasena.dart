/// Lo mínimo para una contraseña nueva (P9, D-157): crear la cuenta, guardar a
/// Nori, cambiarla y recuperarla. Entrar con una más corta de antes sigue
/// valiendo: el servidor aún admite 6, que es lo que dice la Habits publicada.
const int minimoContrasena = 8;

/// Si [texto] vale como contraseña nueva.
bool contrasenaValida(String texto) => texto.length >= minimoContrasena;
