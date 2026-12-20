const CACHE_NAME = 'gym-squad-v12';
const APP_SHELL = [
  './',
  'index.html',
  'app.js',
  'utils.js',
  'style.css',
  'manifest.json',
  'icon-192.png',
  'icon-512.png'
];

// Se instala y guarda en caché los archivos básicos de la app (no las fotos ni las llamadas a Supabase)
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(APP_SHELL))
  );
  self.skipWaiting();
});

// Limpia cachés antiguas cuando se actualiza el service worker
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((key) => key !== CACHE_NAME).map((key) => caches.delete(key)))
    )
  );
  self.clients.claim();
});

// Solo intercepta peticiones GET de tu propio dominio.
// Todo lo de Supabase (login, fotos, base de datos) va siempre directo a la red, sin tocarlo.
self.addEventListener('fetch', (event) => {
  const url = new URL(event.request.url);
  if (event.request.method !== 'GET' || url.origin !== self.location.origin) {
    return;
  }
  event.respondWith(
    caches.match(event.request).then((cached) => cached || fetch(event.request))
  );
});
