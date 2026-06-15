/* Service Worker der HP-Lernkartei
   Macht die App installierbar und offline nutzbar. Lernkarten-Daten selbst
   liegen in localStorage und sind hiervon unabhängig. */
"use strict";

const CACHE = "hp-lernkartei-shell-v5";
const APP_SHELL = [
  "./hp-lernkartei.html",
  "./manifest.webmanifest",
  "./icon-192.png",
  "./icon-512.png",
  "./icon-maskable-192.png",
  "./icon-maskable-512.png",
  "./apple-touch-icon.png"
];

self.addEventListener("install", e => {
  e.waitUntil(
    caches.open(CACHE).then(c => c.addAll(APP_SHELL)).then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", e => {
  e.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", e => {
  const url = new URL(e.request.url);
  // Fremde Ziele (z. B. Claude-API für den KI-Import) unverändert durchlassen
  if (e.request.method !== "GET" || url.origin !== self.location.origin) return;

  // Seitenaufrufe: erst Netz (damit Updates ankommen), offline aus dem Cache
  if (e.request.mode === "navigate") {
    e.respondWith(
      fetch(e.request)
        .then(res => {
          if (res.ok) {
            const copy = res.clone();
            caches.open(CACHE).then(c => c.put(e.request, copy));
          }
          return res;
        })
        .catch(() =>
          caches.match(e.request).then(hit => hit || caches.match("./hp-lernkartei.html"))
        )
    );
    return;
  }

  // Icons, Manifest & Co.: erst Cache, sonst Netz (und dann merken)
  e.respondWith(
    caches.match(e.request).then(hit =>
      hit ||
      fetch(e.request).then(res => {
        if (res.ok) {
          const copy = res.clone();
          caches.open(CACHE).then(c => c.put(e.request, copy));
        }
        return res;
      })
    )
  );
});
