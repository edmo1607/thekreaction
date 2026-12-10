export interface EmbedOptions {
  autoplay?: boolean
  muted?: boolean
  loop?: boolean
  /** No player UI at all: just the picture (for the showreel) */
  background?: boolean
}

/**
 * Turn a YouTube / Vimeo page URL into an embeddable player URL. Returns null for other hosts.
 * Vimeo is asked for 1080p (honoured on Vimeo Plus/Pro and up; otherwise Vimeo picks).
 * YouTube no longer lets embeds force a quality: it picks from player size and bandwidth.
 */
export function embedUrl(url: string | null | undefined, opts: EmbedOptions = {}): string | null {
  if (!url) return null
  let u: URL
  try {
    u = new URL(url.trim())
  } catch {
    return null
  }
  const host = u.hostname.replace(/^www\.|^m\./, '')

  const ytId = youtubeId(url)
  if (ytId) {
    const q = new URLSearchParams({ rel: '0', playsinline: '1', modestbranding: '1' })
    if (opts.autoplay) q.set('autoplay', '1')
    if (opts.muted) q.set('mute', '1')
    if (opts.background) {
      q.set('controls', '0')
      q.set('disablekb', '1')
      q.set('fs', '0')
      q.set('iv_load_policy', '3')
    }
    if (opts.loop) {
      q.set('loop', '1')
      q.set('playlist', ytId) // YouTube only loops a single video when it is its own playlist
    }
    return `https://www.youtube.com/embed/${ytId}?${q}`
  }

  if (host === 'vimeo.com' || host === 'player.vimeo.com') {
    // vimeo.com/123, vimeo.com/123/abcHASH (unlisted), player.vimeo.com/video/123?h=HASH
    const parts = u.pathname.split('/').filter(Boolean)
    const idIndex = parts.findIndex((p) => /^\d+$/.test(p))
    if (idIndex === -1) return null
    const id = parts[idIndex]
    const hash = u.searchParams.get('h') ?? (host === 'vimeo.com' ? parts[idIndex + 1] : undefined)
    const q = new URLSearchParams({ quality: '1080p', dnt: '1', title: '0', byline: '0', portrait: '0' })
    if (hash && /^[a-f0-9]+$/i.test(hash)) q.set('h', hash)
    if (opts.autoplay) q.set('autoplay', '1')
    if (opts.muted) q.set('muted', '1')
    if (opts.loop) q.set('loop', '1')
    if (opts.background) {
      // background=1 hides every control (Vimeo Plus and up); controls=0 is the fallback
      q.set('background', '1')
      q.set('controls', '0')
    }
    return `https://player.vimeo.com/video/${id}?${q}`
  }
  return null
}

/** YouTube video id from a watch / shorts / youtu.be / embed URL, or null. */
export function youtubeId(url: string | null | undefined): string | null {
  if (!url) return null
  try {
    const u = new URL(url)
    const host = u.hostname.replace(/^www\.|^m\./, '')
    if (host === 'youtu.be') return u.pathname.slice(1) || null
    if (host === 'youtube.com') {
      const m = u.pathname.match(/^\/(?:shorts|embed)\/([^/]+)/)
      return m ? m[1] : u.searchParams.get('v')
    }
  } catch {
    return null
  }
  return null
}

/** True for YouTube Shorts links, which are vertical (9:16). */
export function isVerticalVideo(url: string | null | undefined): boolean {
  return !!url && /youtube\.com\/shorts\//.test(url)
}

/** YouTube's own thumbnail for a video (always exists), or null for other hosts. */
export function youtubeThumb(url: string | null | undefined): string | null {
  const id = youtubeId(url)
  return id ? `https://i.ytimg.com/vi/${id}/hqdefault.jpg` : null
}
