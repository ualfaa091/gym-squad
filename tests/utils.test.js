const test = require('node:test');
const assert = require('node:assert/strict');
const { rangoDelDia, obtenerRutaFoto } = require('../utils.js');

test('rangoDelDia devuelve los límites del día local', () => {
    const date = new Date(2026, 11, 20, 14, 30, 0);
    const { inicio, fin } = rangoDelDia(date);

    const start = new Date(inicio);
    const end = new Date(fin);

    assert.equal(start.getFullYear(), 2026);
    assert.equal(start.getMonth(), 11);
    assert.equal(start.getDate(), 20);
    assert.equal(start.getHours(), 0);
    assert.equal(start.getMinutes(), 0);

    assert.equal(end.getFullYear(), 2026);
    assert.equal(end.getMonth(), 11);
    assert.equal(end.getDate(), 20);
    assert.equal(end.getHours(), 23);
    assert.equal(end.getMinutes(), 59);
    assert.equal(end.getMilliseconds(), 999);
});

test('obtenerRutaFoto convierte URLs públicas antiguas en rutas internas', () => {
    const base = 'https://example.supabase.co';
    const path = 'member-123.jpg';

    assert.equal(
        obtenerRutaFoto(`${base}/storage/v1/object/public/fotos-gym/${path}`, base),
        path
    );
});

test('obtenerRutaFoto conserva rutas internas', () => {
    assert.equal(obtenerRutaFoto('member-123.jpg', 'https://example.supabase.co'), 'member-123.jpg');
});

test('obtenerRutaFoto devuelve null para referencias vacías', () => {
    assert.equal(obtenerRutaFoto(null, 'https://example.supabase.co'), null);
    assert.equal(obtenerRutaFoto('', 'https://example.supabase.co'), null);
});
