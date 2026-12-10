#!/usr/bin/env python3
"""
Turn a Framer CMS export (projects.csv) into one SQL file for Supabase.

Usage:
    python3 scripts/framer-csv-to-sql.py path/to/projects.csv > supabase/imports/framer-import.sql

Then paste the SQL into Supabase → SQL Editor → Run. Safe to run twice:
categories are upserted and a project that already exists (same title + video)
is skipped.

What it does
- Maps Framer's "Category Reference" onto the site's category slugs (CATEGORY_MAP).
- Cleans YouTube links (trims, drops &t=…, forces https) and keeps Vimeo links.
- Uses the Framer "Thumbnail" image (framerusercontent.com) as the preview;
  the site falls back to the YouTube thumbnail if that image can't load.
- Drops descriptions that only repeat the title, and Framer template filler.
- Publishes everything except rows with no video or a video already used by an
  earlier row: those come in as drafts to review in the dashboard.
"""
import csv
import re
import sys
from urllib.parse import parse_qs, urlparse

# Framer category title -> (slug, display name, sort)
CATEGORY_MAP = {
    'Nightlife & Event': ('nightlife', 'Nightlife & events', 1),
    'Drag Queens': ('drag-queens', 'Drag queens', 2),
    'Dj': ('dj', 'DJ', 3),
    'Live set': ('live-set', 'Live set', 4),
    'Music videos': ('music-videos', 'Music videos', 5),
    'Shorts & Reels': ('shorts-reels', 'Shorts & reels', 6),
    'Promo Videos': ('promo', 'Promo videos', 7),
    'Commercials': ('commercials', 'Commercials', 8),
    'Culinary': ('culinary', 'Culinary', 9),
    'Real State and Lyfestyle': ('real-estate', 'Real estate & lifestyle', 10),
    'Behind The Scene': ('behind-the-scenes', 'Behind the scenes', 11),
}
# Categories the site's services point to that Framer didn't have; kept, sorted last.
EXTRA_SORT = {'festival': 12, 'podcast': 13, 'interior-design': 14}

CLIENT_FIX = {'Palace': 'Palace Bar', 'Vizion production': 'Vizion Production'}

# Text from Framer's template that was never replaced with real content
TEMPLATE_MARKERS = ('Wanderlust Media', 'travel vlogger', 'SocialBuzz')


def q(value):
    """SQL literal."""
    if value is None or value == '':
        return 'null'
    return "'" + str(value).replace("'", "''") + "'"


def clean_text(s):
    return re.sub(r'\s+', ' ', (s or '').strip())


def clean_video(raw):
    """Return (normalized_url, youtube_id) or (None, None) when not a video link."""
    raw = (raw or '').strip()
    if not re.match(r'^https?://', raw):
        return None, None
    u = urlparse(raw)
    host = u.netloc.lower().removeprefix('www.').removeprefix('m.')
    if host == 'youtu.be':
        vid = u.path.strip('/')
    elif host == 'youtube.com':
        m = re.match(r'^/shorts/([^/?#]+)', u.path)
        vid = m.group(1) if m else (parse_qs(u.query).get('v') or [None])[0]
        if not vid:
            return None, None
        return (f'https://www.youtube.com/shorts/{vid}' if m else f'https://www.youtube.com/watch?v={vid}'), vid
    elif 'vimeo.com' in host:
        return raw.replace('http://', 'https://', 1), None
    else:
        return None, None
    return f'https://www.youtube.com/watch?v={vid}', vid


def framer_image(ref):
    """data:framer/asset-reference,ID.png?... -> https://framerusercontent.com/images/ID.png"""
    ref = (ref or '').strip()
    m = re.search(r'data:framer/asset-reference,([A-Za-z0-9_-]+\.(?:png|jpe?g|webp|gif|avif))', ref)
    return f'https://framerusercontent.com/images/{m.group(1)}' if m else None


def main(path):
    with open(path, newline='', encoding='utf-8') as f:
        rows = list(csv.DictReader(f))

    projects, seen_pair, seen_video, notes = [], set(), {}, []
    for i, r in enumerate(rows, start=2):  # line 1 is the header
        title = clean_text(r.get('Title'))
        if not title:
            continue
        cat = CATEGORY_MAP.get(clean_text(r.get('Category Reference')))
        video, yt = clean_video(r.get('Youtube-Link'))
        if not video:
            video, yt = clean_video(r.get('Vimeo Link'))

        pair = (title.lower(), video)
        if pair in seen_pair:
            notes.append(f'skipped duplicate: "{title}" (same title and video as an earlier row)')
            continue
        seen_pair.add(pair)

        desc = clean_text(r.get('Short Description'))
        desc = re.sub(r'https?://\S+', '', desc).strip()
        if desc.lower() == title.lower() or any(m in desc for m in TEMPLATE_MARKERS):
            desc = None

        status, reason = 'published', None
        if not video:
            status, reason = 'draft', 'no valid video link'
        elif video in seen_video:
            status, reason = 'draft', f'same video as "{seen_video[video]}"'
        else:
            seen_video[video] = title
        if reason:
            notes.append(f'draft: "{title}" ({reason})')

        try:
            order = int(clean_text(r.get('Order')) or 4)
        except ValueError:
            order = 4

        client = clean_text(r.get('Client')) or None
        projects.append({
            'title': title,
            'client': CLIENT_FIX.get(client, client),
            'description': desc,
            'video_url': video,
            'cover': framer_image(r.get('Thumbnail')),
            'status': status,
            'sort': order * 1000 + i,
            'cat': cat[0] if cat else None,
        })

    out = []
    out.append('-- Import of the Framer CMS export: categories + projects')
    out.append(f'-- {len(projects)} projects. Generated by scripts/framer-csv-to-sql.py — safe to run twice.')
    for n in notes:
        out.append(f'--   {n}')
    out.append('begin;\n')

    out.append('-- Categories (matched by slug; names and order updated)')
    vals = ',\n  '.join(f'({q(name)}, {q(slug)}, {sort})' for slug, name, sort in CATEGORY_MAP.values())
    out.append(
        'insert into public.categories (name, slug, sort) values\n  '
        + vals
        + '\non conflict (slug) do update set name = excluded.name, sort = excluded.sort;'
    )
    for slug, sort in EXTRA_SORT.items():
        out.append(f'update public.categories set sort = {sort} where slug = {q(slug)};')
    out.append('')

    out.append('-- Projects')
    out.append('create temp table _import (title text, client text, description text, video_url text, '
               'cover_path text, status text, sort int, cat text) on commit drop;')
    vals = ',\n  '.join(
        '(' + ', '.join([q(p['title']), q(p['client']), q(p['description']), q(p['video_url']),
                         q(p['cover']), q(p['status']), str(p['sort']), q(p['cat'])]) + ')'
        for p in projects
    )
    out.append('insert into _import values\n  ' + vals + ';\n')

    out.append('''insert into public.projects (title, client, description, video_url, cover_path, status, sort)
select i.title, i.client, i.description, i.video_url, i.cover_path, i.status, i.sort
from _import i
where not exists (
  select 1 from public.projects p
  where lower(p.title) = lower(i.title) and coalesce(p.video_url, '') = coalesce(i.video_url, '')
);

insert into public.project_categories (project_id, category_id)
select p.id, c.id
from _import i
join public.projects p
  on lower(p.title) = lower(i.title) and coalesce(p.video_url, '') = coalesce(i.video_url, '')
join public.categories c on c.slug = i.cat
on conflict do nothing;

commit;

-- Check: projects per category
select c.name, count(pc.project_id) as projects
from public.categories c
left join public.project_categories pc on pc.category_id = c.id
group by c.name, c.sort
order by c.sort;''')
    sys.stdout.write('\n'.join(out) + '\n')
    sys.stderr.write(f'{len(projects)} projects, {sum(p["status"] == "draft" for p in projects)} drafts\n')
    for n in notes:
        sys.stderr.write(f'  {n}\n')


if __name__ == '__main__':
    main(sys.argv[1])
