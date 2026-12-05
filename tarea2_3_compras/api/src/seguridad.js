// Contraseñas con scrypt (incluido en Node) y tokens de sesión aleatorios.

const crypto = require('node:crypto');

function hashClave(clave, sal = crypto.randomBytes(16).toString('hex')) {
  const hash = crypto.scryptSync(clave, sal, 32).toString('hex');
  return `${sal}:${hash}`;
}

function verificarClave(clave, guardada) {
  const [sal, hash] = String(guardada).split(':');
  if (!sal || !hash) return false;
  const calculado = Buffer.from(hashClave(clave, sal).split(':')[1], 'hex');
  const esperado = Buffer.from(hash, 'hex');
  return calculado.length === esperado.length && crypto.timingSafeEqual(calculado, esperado);
}

function crearToken() {
  return crypto.randomBytes(24).toString('hex');
}

module.exports = { hashClave, verificarClave, crearToken };
