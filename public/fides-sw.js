const CACHE_NAME = "fides-et-oratio-static-v4";
const OFFLINE_URL = "/offline.html";
const PRE_CACHE_URLS = [
  "/",
  OFFLINE_URL,
  "/fides-icon.svg",
  "/manifest.webmanifest",
  "/bible/index.json",
  "/bible/credits.json",
  "/bible/study-notes.json",
  "/bible/LICENSE-CC0.txt",
  "/bible/volume-1.json",
  "/bible/volume-2.json",
  "/bible/volume-3.json",
  "/bible/volume-4.json",
  "/liturgy/credits.json",
  "/liturgy/LICENSE-MIT.txt",
  "/liturgy/ordinary-brazil-2026.json",
  "/liturgy/ordinary-brazil-2027.json"
];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => cache.addAll(PRE_CACHE_URLS))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((key) => key !== CACHE_NAME).map((key) => caches.delete(key))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== "GET" || url.origin !== self.location.origin) return;

  if (request.mode === "navigate") {
    event.respondWith((async () => {
      try {
        const response = await fetch(request);
        if (response.ok) {
          const cache = await caches.open(CACHE_NAME);
          await cache.put("/", response.clone());
        }
        return response;
      } catch {
        const cached = await caches.match(request) || await caches.match("/");
        return cached || (await caches.match(OFFLINE_URL)) || Response.error();
      }
    })());
    return;
  }

  const localContent =
    url.pathname.startsWith("/bible/") ||
    url.pathname.startsWith("/liturgy/") ||
    url.pathname.startsWith("/assets/") ||
    url.pathname === "/manifest.webmanifest" ||
    url.pathname === "/fides-icon.svg" ||
    /\.(?:svg|png|webp|ico|woff2?|json)$/i.test(url.pathname);

  if (localContent) {
    event.respondWith((async () => {
      const cache = await caches.open(CACHE_NAME);
      const cached = await cache.match(request);
      if (cached) return cached;
      const response = await fetch(request);
      if (response.ok && response.type === "basic") await cache.put(request, response.clone());
      return response;
    })());
  }
});
