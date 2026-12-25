/* Explicit, single-client update; never reload every game window. */
self.addEventListener('message', event => {
  if (!['sd-build-id','sd-safe-update'].includes(event.data) || !event.ports || event.ports.length !== 1) return;
  const port = event.ports[0];
  event.waitUntil((async () => {
    try {
      const source = event.source;
      if (!source || event.origin !== self.origin ||
          !source.url.startsWith(self.registration.scope)) {
        port.postMessage({status:'blocked'});
        return;
      }
      if (event.data === 'sd-build-id') {
        port.postMessage({build: SD_PWA_BUILD});
        return;
      }
      const games = (await self.clients.matchAll({type:'window', includeUncontrolled:true}))
        .filter(client => client.url.startsWith(self.registration.scope));
      if (games.length !== 1 || games[0].id !== source.id) {
        port.postMessage({status:'blocked'});
        return;
      }
      port.postMessage({status:'approved'});
      await self.skipWaiting();
    } catch (_) {
      port.postMessage({status:'blocked'});
    }
  })());
});
