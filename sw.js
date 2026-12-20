// Bump VERSION with the HTML application-version when publishing a new shell.
const VERSION = '1.2.4'
const prefix = 'life-in-bloom-shell-'
const name = prefix + VERSION
const url = (path) => new URL(path, self.registration.scope).href
const home = url('./'),
  manifest = url('manifest.webmanifest')
self.addEventListener('install', (event) =>
  event.waitUntil(
    (async () => {
      const [html, meta] = await Promise.all(
        [home, manifest].map((path) => fetch(path, { cache: 'reload' })),
      )
      if (
        !html.ok ||
        !meta.ok ||
        !(await html.clone().text()).includes('name="application-version" content="' + VERSION + '"')
      )
        throw Error('Incomplete release')
      await meta.clone().json()
      const cache = await caches.open(name)
      await Promise.all([cache.put(home, html), cache.put(manifest, meta)])
    })(),
  ),
)
self.addEventListener('activate', (event) =>
  event.waitUntil(
    (async () => {
      for (const key of await caches.keys())
        if (key.startsWith(prefix) && key !== name) await caches.delete(key)
      await self.clients.claim()
    })(),
  ),
)
self.addEventListener('message', (event) => {
  if (event.data === 'APPLY_UPDATE') event.waitUntil(self.skipWaiting())
})
self.addEventListener('fetch', (event) => {
  const req = event.request
  if (req.method !== 'GET') return
  const u = new URL(req.url)
  u.search = ''
  u.hash = ''
  const key =
    u.href === manifest
      ? manifest
      : req.mode === 'navigate' && [home, url('index.html')].includes(u.href)
        ? home
        : null
  if (!key) return
  event.respondWith(
    (async () => {
      const cache = await caches.open(name)
      const hit = await cache.match(key)
      if (hit) return hit
      const response = await fetch(req)
      if (response.ok) await cache.put(key, response.clone())
      return response
    })(),
  )
})
