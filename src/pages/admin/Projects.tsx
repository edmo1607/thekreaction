import { useMemo, useRef, useState } from 'react'
import { Icon } from '../../components/Icon'
import { DropZone } from '../../components/admin/DropZone'
import { useAsync } from '../../hooks/useAsync'
import { deleteProject, fetchAllProjects, fetchCategories, saveProject } from '../../lib/api'
import { CoverImage } from '../../components/CoverImage'
import { youtubeId } from '../../lib/video'
import type { Project, ProjectStatus } from '../../lib/types'

interface Draft {
  id: string | null
  title: string
  client: string
  description: string
  song: string
  event_date: string
  cover_path: string | null
  video_path: string | null
  video_url: string
  videoMode: 'upload' | 'link'
  featured: boolean
  status: ProjectStatus
  categoryIds: string[]
}

const EMPTY: Draft = {
  id: null,
  title: '',
  client: '',
  description: '',
  song: '',
  event_date: '',
  cover_path: null,
  video_path: null,
  video_url: '',
  videoMode: 'upload',
  featured: false,
  status: 'draft',
  categoryIds: [],
}

function toDraft(p: Project): Draft {
  return {
    id: p.id,
    title: p.title,
    client: p.client ?? '',
    description: p.description ?? '',
    song: p.song ?? '',
    event_date: p.event_date ?? '',
    cover_path: p.cover_path,
    video_path: p.video_path,
    video_url: p.video_url ?? '',
    videoMode: p.video_url && !p.video_path ? 'link' : 'upload',
    featured: p.featured,
    status: p.status,
    categoryIds: p.categories.map((c) => c.id),
  }
}

export default function Projects() {
  const projects = useAsync(fetchAllProjects)
  const categories = useAsync(fetchCategories)
  const [draft, setDraft] = useState<Draft>(EMPTY)
  const [query, setQuery] = useState('')
  const [catFilter, setCatFilter] = useState('all')
  const editorRef = useRef<HTMLElement>(null)
  const [saving, setSaving] = useState(false)
  const [notice, setNotice] = useState('')
  const [error, setError] = useState('')

  const list = useMemo(() => {
    const q = query.trim().toLowerCase()
    return (projects.data ?? [])
      .filter((p) => !q || `${p.title} ${p.client ?? ''}`.toLowerCase().includes(q))
      .filter((p) =>
        catFilter === 'all' ? true : catFilter === 'none' ? p.categories.length === 0 : p.categories.some((c) => c.id === catFilter),
      )
      .map((p, i) => ({ p, i }))
      .sort((a, b) => Number(b.p.status === 'published') - Number(a.p.status === 'published') || a.i - b.i)
      .map(({ p }) => p)
  }, [projects.data, query, catFilter])

  const catCounts = useMemo(() => {
    const counts = new Map<string, number>()
    let none = 0
    for (const p of projects.data ?? []) {
      if (p.categories.length === 0) none++
      for (const c of p.categories) counts.set(c.id, (counts.get(c.id) ?? 0) + 1)
    }
    return { counts, none }
  }, [projects.data])

  const liveCount = list.filter((p) => p.status === 'published').length

  function set<K extends keyof Draft>(key: K, value: Draft[K]) {
    setDraft((d) => ({ ...d, [key]: value }))
    setNotice('')
  }

  function select(p: Project | null) {
    setDraft(p ? toDraft(p) : EMPTY)
    setNotice('')
    setError('')
    // bring the editor's top into view when you pick a project far down the list
    const el = editorRef.current
    if (el) {
      const top = el.getBoundingClientRect().top
      if (top < 0 || top > window.innerHeight - 120) el.scrollIntoView({ behavior: 'smooth', block: 'start' })
    }
  }

  function toggleCategory(id: string) {
    set('categoryIds', draft.categoryIds.includes(id) ? draft.categoryIds.filter((c) => c !== id) : [...draft.categoryIds, id])
  }

  async function save(status: ProjectStatus) {
    setError('')
    if (!draft.title.trim()) return setError('Add a title first.')
    // A cover is only required for new projects that have no YouTube link to take a thumbnail from.
    // Existing projects (e.g. imported from YouTube) can be updated without one.
    const hasYoutubeThumb = draft.videoMode === 'link' && !!youtubeId(draft.video_url)
    if (status === 'published' && !draft.cover_path && !draft.id && !hasYoutubeThumb)
      return setError('Add a cover image (or a YouTube link) before publishing.')
    setSaving(true)
    try {
      const id = await saveProject(draft.id, {
        title: draft.title,
        client: draft.client,
        description: draft.description,
        song: draft.song,
        event_date: draft.event_date,
        cover_path: draft.cover_path,
        video_path: draft.videoMode === 'upload' ? draft.video_path : null,
        video_url: draft.videoMode === 'link' ? draft.video_url : '',
        featured: draft.featured,
        status,
        categoryIds: draft.categoryIds,
      })
      setDraft((d) => ({ ...d, id, status }))
      setNotice(status === 'published' ? 'Published to website' : 'Draft saved')
      projects.reload()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not save.')
    } finally {
      setSaving(false)
    }
  }

  async function remove() {
    const p = projects.data?.find((x) => x.id === draft.id)
    if (!p || !window.confirm(`Delete “${p.title}”? This also removes its uploaded files.`)) return
    setSaving(true)
    try {
      await deleteProject(p)
      select(null)
      projects.reload()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not delete.')
    } finally {
      setSaving(false)
    }
  }

  return (
    <>
      <div className="admin__head">
        <div>
          <h1>Projects</h1>
          <p>What you publish here shows in “Our work” on the website.</p>
        </div>
        <button type="button" className="btn btn--primary" onClick={() => select(null)}>
          <Icon name="plus" strokeWidth={2.2} /> New project
        </button>
      </div>

      {(projects.error || categories.error) && (
        <p className="notice" style={{ marginBottom: 16 }}>
          {(projects.error ?? categories.error)?.message}
        </p>
      )}

      <div className="split">
        <section className="panel" aria-label="Project list">
          <label className="search">
            <Icon name="search" />
            <span className="sr-only">Search projects</span>
            <input type="search" placeholder="Search projects" value={query} onChange={(e) => setQuery(e.target.value)} />
          </label>
          <div className="plist__filters">
            <label className="select">
              <span className="sr-only">Filter by category</span>
              <select value={catFilter} onChange={(e) => setCatFilter(e.target.value)}>
                <option value="all">All categories ({projects.data?.length ?? 0})</option>
                {(categories.data ?? []).map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name} ({catCounts.counts.get(c.id) ?? 0})
                  </option>
                ))}
                {catCounts.none > 0 && <option value="none">No category ({catCounts.none})</option>}
              </select>
            </label>
            {projects.data && (
              <span className="plist__count">
                {liveCount} live · {list.length - liveCount} draft
              </span>
            )}
          </div>
          <div className="plist">
            {projects.loading && !projects.data && <p className="prow__meta">Loading…</p>}
            {projects.data && list.length === 0 && (
              <p className="prow__meta" style={{ padding: 8 }}>
                {query || catFilter !== 'all' ? 'No matches.' : 'No projects yet — create your first one.'}
              </p>
            )}
            {list.map((p) => {
              return (
                <button
                  key={p.id}
                  type="button"
                  className="prow"
                  aria-current={draft.id === p.id}
                  onClick={() => select(p)}
                >
                  <span className="prow__thumb">
                    {p.cover_path || p.video_url ? <CoverImage project={p} /> : <Icon name="play" size={14} />}
                  </span>
                  <span className="prow__text">
                    <span className="prow__title">
                      {p.featured && <span title="Featured">★ </span>}
                      {p.title}
                    </span>
                    <span className="prow__meta">
                      {[p.client, p.categories.map((c) => c.name).join(', ') || 'No category'].filter(Boolean).join(' · ')}
                    </span>
                  </span>
                  <span className={`pill${p.status === 'published' ? ' pill--live' : ''}`}>
                    {p.status === 'published' ? 'Live' : 'Draft'}
                  </span>
                </button>
              )
            })}
          </div>
        </section>

        <section ref={editorRef} className="panel editor" aria-label="Project editor">
          <div className="editor__top">
            <h2>{draft.id ? 'Edit project' : 'New project'}</h2>
            {notice && (
              <span className="saved" role="status">
                <Icon name="check" strokeWidth={2.4} />
                {notice}
              </span>
            )}
          </div>

          <div className="grid-2">
            <div className="field">
              <span className="field__label">Cover image</span>
              <DropZone kind="cover" path={draft.cover_path} onChange={(p) => set('cover_path', p)} />
            </div>
            <div className="field">
              <span className="field__label">Video</span>
              <div className="toggle-group" role="group" aria-label="Video source">
                <button type="button" aria-pressed={draft.videoMode === 'upload'} onClick={() => set('videoMode', 'upload')}>
                  Upload file
                </button>
                <button type="button" aria-pressed={draft.videoMode === 'link'} onClick={() => set('videoMode', 'link')}>
                  Paste link
                </button>
              </div>
              {draft.videoMode === 'upload' ? (
                <DropZone kind="video" path={draft.video_path} onChange={(p) => set('video_path', p)} />
              ) : (
                <label className="field">
                  YouTube, Instagram or Vimeo link
                  <input
                    className="input"
                    type="url"
                    placeholder="https://www.instagram.com/reel/…"
                    value={draft.video_url}
                    onChange={(e) => set('video_url', e.target.value)}
                  />
                </label>
              )}
            </div>
          </div>

          <div className="grid-2">
            <label className="field">
              Title
              <input
                className="input"
                value={draft.title}
                maxLength={160}
                placeholder="e.g. Pride Month 2024 recap"
                onChange={(e) => set('title', e.target.value)}
              />
            </label>
            <label className="field">
              Client
              <input
                className="input"
                value={draft.client}
                placeholder="e.g. Palace Bar"
                onChange={(e) => set('client', e.target.value)}
              />
            </label>
          </div>

          <div className="field">
            <span className="field__label" id="cats-label">
              Categories · used for the website filters
            </span>
            <div className="chips" role="group" aria-labelledby="cats-label">
              {(categories.data ?? []).map((c) => (
                <button
                  key={c.id}
                  type="button"
                  className="chip"
                  aria-pressed={draft.categoryIds.includes(c.id)}
                  onClick={() => toggleCategory(c.id)}
                >
                  {c.name}
                </button>
              ))}
            </div>
          </div>

          <label className="field">
            Description
            <textarea
              className="input"
              rows={4}
              placeholder="Short story of the project — what, where, the vibe."
              value={draft.description}
              onChange={(e) => set('description', e.target.value)}
            />
          </label>

          <div className="grid-2">
            <label className="field">
              Song / music used
              <input
                className="input"
                value={draft.song}
                placeholder="Artist — Track name"
                onChange={(e) => set('song', e.target.value)}
              />
            </label>
            <label className="field">
              Event date
              <input
                className="input"
                type="date"
                value={draft.event_date}
                onChange={(e) => set('event_date', e.target.value)}
              />
            </label>
          </div>

          <button type="button" className="switch" aria-pressed={draft.featured} onClick={() => set('featured', !draft.featured)}>
            <span className="switch__text">
              Feature on homepage
              <small>Shows first in “Our work”</small>
            </span>
            <span className="switch__track" aria-hidden="true" />
          </button>

          {error && (
            <p className="form__error" role="alert">
              {error}
            </p>
          )}

          <div className="editor__actions">
            {draft.id ? (
              <button type="button" className="btn btn--danger" onClick={remove} disabled={saving}>
                <Icon name="trash" /> Delete
              </button>
            ) : (
              <span />
            )}
            <div>
              <button type="button" className="btn btn--ghost" onClick={() => save('draft')} disabled={saving}>
                {draft.status === 'published' && draft.id ? 'Unpublish' : 'Save draft'}
              </button>
              <button type="button" className="btn btn--primary" onClick={() => save('published')} disabled={saving}>
                {saving ? 'Saving…' : draft.status === 'published' && draft.id ? 'Update website' : 'Publish to website'}
              </button>
            </div>
          </div>
        </section>
      </div>
    </>
  )
}
