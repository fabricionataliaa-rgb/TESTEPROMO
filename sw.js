const CACHE_NAME = 'promocity-v2-dezembro-2025';
const ASSETS = [
  './',
  './index.html',
  './comercio.html',
  './planos.html',
  './css/style.css',
  './js/script.js',
  './data/comercios.json',
  './data/promocoes.json',
  './data/stories.json',
  './data/categorias.json'
];

// Instalação (Salva os arquivos)
self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      return cache.addAll(ASSETS);
    })
  );
});

// Ativação
self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys().then((keys) => {
      return Promise.all(
        keys.filter(key => key !== CACHE_NAME).map(key => caches.delete(key))
      );
    })
  );
});

// Intercepta carregamento (Funciona Offline)
// NÃO interceptar requisições do Supabase (deixar passar direto)
self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  
  // Deixar passar requisições do Supabase sem cache
  if (url.hostname.includes('supabase.co')) {
    return; // Não interceptar, deixar ir direto para o servidor
  }
  
  // Para outros recursos, usar cache com fallback
  e.respondWith(
    caches.match(e.request).then((cachedResponse) => {
      return cachedResponse || fetch(e.request).catch(() => {
        // Se falhar a requisição, tenta usar cache mesmo se não encontrou antes
        return caches.match(e.request);
      });
    })
  );
});
