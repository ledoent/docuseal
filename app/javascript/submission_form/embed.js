// ledoent/docuseal fork: tells the embedding page (EMBED_FRAME_ANCESTORS, sent as
// a meta tag) that the form is done. Returns true when an embedder was told, so
// the caller skips a redirect that would otherwise load inside the iframe.
export function notifyEmbedder (type, data = {}) {
  if (window.parent === window) return false

  const meta = document.querySelector('meta[name="docuseal-embed-origins"]')
  const origins = (meta?.content || '').split(/\s+/).filter(Boolean)

  origins.forEach((origin) => {
    window.parent.postMessage({ type, ...data }, origin)
  })

  return origins.length > 0
}
