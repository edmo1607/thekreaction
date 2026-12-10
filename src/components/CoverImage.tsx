import { useState } from 'react'
import { mediaUrl } from '../lib/supabase'
import { youtubeThumb } from '../lib/video'
import type { Project } from '../lib/types'

/** Preview image: the uploaded/linked cover, falling back to YouTube's thumbnail if it's missing or fails. */
export function CoverImage({ project, alt = '' }: { project: Pick<Project, 'cover_path' | 'video_url'>; alt?: string }) {
  const fallback = youtubeThumb(project.video_url)
  const primary = mediaUrl(project.cover_path) ?? fallback
  const [src, setSrc] = useState(primary)
  if (!src) return null
  return (
    <img
      src={src}
      alt={alt}
      loading="lazy"
      onError={() => {
        if (fallback && src !== fallback) setSrc(fallback)
      }}
    />
  )
}
