#!/usr/bin/env python3
"""
Turn a Google Takeout YouTube export (video metadata/videos.csv) into one SQL file.

Usage:
    python3 scripts/youtube-takeout-to-sql.py path/to/videos.csv > supabase/imports/youtube-import.sql

Then paste the SQL into Supabase → SQL Editor → Run. Safe to run twice: a video
already on the site (same YouTube id anywhere in its link) is never added again.

- CURATED gives each new video its category and whether it goes live or in as a
  draft (school projects, pitch ideas, site assets and repeated uploads are drafts).
- Videos not listed in CURATED get a category from keywords in the title and come
  in as drafts, so a future export never publishes anything unchecked.
- FIXES repairs projects from the Framer import that pointed at the wrong video.
- Videos up to 60 s get a /shorts/ link so the site opens them in the vertical player.
"""
import csv
import re
import sys

# video id -> (category slug, 'p' published | 'd' draft)
CURATED = {
    'jeIQ99mKO3w': ('music-videos', 'd'),       # School project
    'CW-_9GZ6sSY': ('music-videos', 'd'),       # Student project
    'Vw9yJ1Vpl68': ('promo', 'p'),              # SknElement Promo Video
    'ulBb4kyNJnc': ('promo', 'p'),              # Promo for Estetica Le Fate
    'p7WREQe-bLo': ('commercials', 'd'),        # Gopuff Pitch Idea
    'fsTtqsP7Hpw': ('culinary', 'p'),           # Matana - Tuna Dish
    'B_BPEhA29tk': ('culinary', 'p'),           # Matana - Meat Dish
    'I4gDYZZm2v8': ('drag-queens', 'p'),        # Drag Brunch at Selvatica Costa Rica
    'XiXiADQzLpE': ('nightlife', 'p'),          # Super Bowl Viewing Party at Matana
    'fSX3HMqNsTY': ('nightlife', 'p'),          # Purim Event at Matana
    'ulAf52y7aYM': ('commercials', 'd'),        # Whiskey Pitch Idea
    '9HwzZwaAqHc': ('culinary', 'd'),           # Reel for Matana - Tuna Dish (another cut)
    's94LNm1qlCc': ('culinary', 'd'),           # Matana Tuna Dish (repeat)
    'zVa8gJQjbDo': ('culinary', 'd'),           # Matana Meat Dish (repeat)
    '0TIV_sP-kYA': ('culinary', 'p'),           # Matana Drinks
    'su0L9vNrBQs': ('drag-queens', 'd'),        # Drag Brunch at Selvatica (repeat)
    '8dF3QuuJbW0': ('nightlife', 'd'),          # Super Bowl at Matana (repeat)
    'Zh4-WTHJQas': ('nightlife', 'p'),          # Main Party at C3Lab
    '9n_wgDkc7qQ': ('shorts-reels', 'p'),       # Vlog "Baby Me So Hungry" at DBakers
    'YpgYe9OVfj0': ('shorts-reels', 'd'),       # same vlog (repeat)
    'JR-b4iqCbvw': ('shorts-reels', 'p'),       # Vlog Villerando X Miami
    '_Yhik-e9pEM': ('nightlife', 'p'),          # 25 de Mayo in Miami
    'iR1Y0o_8i3w': ('promo', 'p'),              # Invictus Promo Video
    'Xqt83f4d6Tk': ('promo', 'p'),              # Invictus Promo Video 2
    '4SgU0QtNues': ('festival', 'p'),           # Wynwood Pride 2023 ft. Detox
    '6g0FGVePFzI': ('festival', 'p'),           # Tinashe at Wynwood Pride
    '_lVbzZOgQLM': ('promo', 'p'),              # The K Reaction video promos
    'GHwcIaUflCE': ('drag-queens', 'p'),        # Palace Britney Brunch, Derrick Barry
    'CrnckapWMNE': ('drag-queens', 'p'),        # Plane Jane at Palace Bar
    'dSSoQDVb29I': ('drag-queens', 'p'),        # Palace Bar Drag Queens
    '8s24l8wsN6M': ('promo', 'p'),              # The Manor - La Leche Promo
    'nmjBpAPe0AQ': ('dj', 'p'),                 # Promo DJ David Alvhar
    'RLGZYuXhbxI': ('nightlife', 'p'),          # Vizion Production Winter Party
    'FXCJ8cO2bSY': ('nightlife', 'p'),          # Palace Anniversary 2025
    '-ieCpEcTeHA': ('real-estate', 'd'),        # Boat Lifestyle (2nd cut; "no rights to the song")
    'ABWLEynv-84': ('drag-queens', 'p'),        # Naomi Smalls at No Manors
    '3Ke4X_d6V8A': ('behind-the-scenes', 'd'),  # Show reel Website (4 s site asset)
    'fFxzBNJOszI': ('behind-the-scenes', 'd'),  # palace feature video for website (site asset)
    'E20xZ2byR0Q': ('dj', 'p'),                 # Jerac B2B Leo Blanco, DC Pride
    'NBw3OmQ0tUc': ('dj', 'p'),                 # DJ Dani Brasil at Palace Rooftop
    'yQjnA7ELJPw': ('dj', 'p'),                 # Serch Beach Boys, DJ Juka
    'Tdn7LemkiRU': ('dj', 'p'),                 # Yazz Burrell B2B Yordy at Urge
    'eCmYY_T6KXA': ('dj', 'p'),                 # Jerac B2B Jesus Montanez at Urge
    'ULPn2FDQGJ0': ('real-estate', 'p'),        # Penthouse South Beach
    '11DmOXpQ5sI': ('nightlife', 'p'),          # Full moon party at Palace
    'FSTdM73BleM': ('nightlife', 'p'),          # Full moon party recap
    't3QE-dYsySY': ('festival', 'p'),           # White Festival at The Manor recap
    'H87dYR9LAFk': ('dj', 'p'),                 # Nina Flowers at White Festival
    'Eq819bo1WJY': ('dj', 'p'),                 # DJ Erik Vilar at White Festival
    'lN6zOWtTyes': ('festival', 'p'),           # White Festival weekend recap
    '6pGj2E-wz_0': ('nightlife', 'p'),          # Palace x Serch pool party
    'VErMrirWhPA': ('drag-queens', 'p'),        # Drag Makeover, Turnabout day 1
    'QaAfUeCyjac': ('dj', 'p'),                 # Urge Labor Day, DJ Anne Louise
    '3PBKK5srHSg': ('live-set', 'p'),           # Saucy Santana at Palace
    'OQfvFNdyu_U': ('nightlife', 'p'),          # OMG! Orlando 2025 recap
    'DdntgSiB2vQ': ('drag-queens', 'p'),        # Palace Turnabout day 2
    'J82CdYBHqJM': ('drag-queens', 'p'),        # Teaser Chicago at Palace
    'W0tBUkJkoGc': ('behind-the-scenes', 'p'),  # BTS of Urge
    'VXAdl0v_3uo': ('nightlife', 'd'),          # "February 13, 2026" (no real title)
    'd7Otcr5b7zc': ('nightlife', 'p'),          # Vizion Production, Urge Thanksgiving
    'Pez-f1ysrzs': ('nightlife', 'p'),          # Snow party recap
    'UualobI--v4': ('drag-queens', 'p'),        # Flashing Back to the Future at Palace
    'xpG2JIdXxkg': ('nightlife', 'p'),          # Rooftop vibes
    '--pScB7a7ZY': ('nightlife', 'p'),          # Manlesque
    'yRXo-jOtQ8k': ('drag-queens', 'p'),        # Brooke Lynn Hytes at Palace
    'ZGgQWYcA_90': ('shorts-reels', 'p'),       # Miami Swim Week
    '_6jUqv5Cpow': ('shorts-reels', 'd'),       # Demo reel (better as the showreel)
    'DsFzXnNG7ak': ('shorts-reels', 'd'),       # Horizontal Demo (better as the showreel)
    'TLJ-u0Ai24c': ('music-videos', 'p'),       # Smile by BeaBea premiere
    'aWaulXFtzWc': ('nightlife', 'p'),          # Celebration aboard Virgin Voyages
    'gqRQHstMytQ': ('commercials', 'p'),        # Creative project for The Joker
}

# Framer-import projects that pointed at the wrong video (or none): title -> correct id
FIXES = {
    'Ben Bakson playing at OMG Orlando': 'ghjbN7C2-TE',
    'Alex Acosta at OMG Orlando': 'YCyxwdlmgOI',
    'Nina Flowers at OMG Orlando': 'yh2ME55_SBk',
    'Jerac Playing at OMG Orlando After hours': 'e3ySmR_Hs00',
    'TUFF Leather party': 'xqSz8BwuJ3s',
}

# Keyword fallbacks for videos added to the channel after this list was made
KEYWORDS = [
    (r'\bdrag|queen|turnabout|palace\b', 'drag-queens'),
    (r'\bdj\b|b2b|playing at|plays at', 'dj'),
    (r'festival|pride', 'festival'),
    (r'podcast', 'podcast'),
    (r'interior|design', 'interior-design'),
    (r'music video', 'music-videos'),
    (r'promo|commercial', 'promo'),
    (r'dish|food|drink|cocktail|menu', 'culinary'),
    (r'real estate|penthouse|boat', 'real-estate'),
    (r'behind the scene|\bbts\b', 'behind-the-scenes'),
]

CLIENTS = [
    (r'palace', 'Palace Bar'), (r'matana', 'Matana'), (r'no ?manors', 'No Manors'),
    (r'the manor', 'The Manor'), (r'\burge\b', 'Urge'), (r'vizion', 'Vizion Production'),
    (r'omg', 'OMG Orlando'), (r'serch', 'Serch Productions'), (r'invictus', 'Invictus'),
    (r'sknelement', 'SknElements'), (r'dbakers', 'DBakers'), (r'wyndwood|wynwood', 'Wynwood Pride'),
    (r'virgin voyages', 'Virgin Voyages'), (r'beabea', 'BeaBea'), (r'estetica le fate', 'Estetica Le Fate'),
]


def q(v):
    if v is None or v == '':
        return 'null'
    return "'" + str(v).replace("'", "''") + "'"


def clean_title(t):
    t = re.sub(r'(\s#\w+)+\s*$', '', t or '')  # trailing hashtags
    t = re.sub(r'\s+', ' ', t).strip().rstrip('.').strip()
    return t


def clean_description(d):
    d = (d or '').strip()
    if not d:
        return None
    d = re.sub(r'#\w+', '', d)
    first = re.split(r'\n\s*\n', d)[0]  # first paragraph only
    first = re.sub(r'\s+', ' ', first).strip()
    if len(first) > 400:
        first = first[:397].rsplit(' ', 1)[0] + '…'
    return first or None


def guess(title, table, default=None):
    low = title.lower()
    for pattern, value in table:
        if re.search(pattern, low):
            return value
    return default


def main(path):
    rows = list(csv.DictReader(open(path, encoding='utf-8-sig')))
    fix_ids = set(FIXES.values())
    out_rows, notes, uncurated = [], [], 0
    rows.sort(key=lambda r: r['Video Publish Timestamp'], reverse=True)  # newest first
    for rank, r in enumerate(rows):
        vid = r['Video ID'].strip()
        if not vid or vid in fix_ids or r.get('Privacy', 'Public') != 'Public':
            continue
        title = clean_title(r['Video Title (Original)'])
        secs = int(r['Approx Duration (ms)'] or 0) // 1000
        if vid in CURATED:
            cat, st = CURATED[vid]
        else:
            cat, st = guess(title, KEYWORDS, 'nightlife'), 'd'
            uncurated += 1
        vertical = secs <= 60 and 'horizontal' not in title.lower()
        url = f'https://www.youtube.com/shorts/{vid}' if vertical else f'https://www.youtube.com/watch?v={vid}'
        year = r['Video Publish Timestamp'][:4]
        # newer work first: 2025+ ahead of the Framer projects (sort 1000+), older after them
        sort = 100 + rank if year >= '2025' else 6000 + rank
        out_rows.append({
            'vid': vid, 'title': title, 'client': guess(title, CLIENTS),
            'description': clean_description(r.get('Video Description (Original)')),
            'video_url': url, 'status': 'published' if st == 'p' else 'draft',
            'sort': sort, 'cat': cat,
        })

    if uncurated:
        notes.append(f'{uncurated} videos not in the curated list: skipped if already on the site, '
                     'otherwise added as drafts with a guessed category')
    pub = sum(o['status'] == 'published' for o in out_rows if o['vid'] in CURATED)
    o = []
    o.append('-- Import of YouTube channel videos (Google Takeout videos.csv)')
    cur = sum(x['vid'] in CURATED for x in out_rows)
    o.append(f'-- {cur} new videos: {pub} published, {cur - pub} drafts. Also fixes {len(FIXES)} '
             'projects from the Framer import. Safe to run twice.')
    for n in notes:
        o.append(f'--   {n}')
    o.append('begin;\n')
    o.append('-- 1) Fix Framer projects that pointed at the wrong video (only while still wrong)')
    for title, vid in FIXES.items():
        o.append(
            f"update public.projects set video_url = 'https://www.youtube.com/shorts/{vid}', status = 'published'\n"
            f"where title = {q(title)} and (video_url is null or video_url not like '%{vid}%' or status = 'draft');"
        )
    o.append('')
    o.append('-- 2) New videos')
    o.append('create temp table _yt (vid text, title text, client text, description text, video_url text, '
             'status text, sort int, cat text) on commit drop;')
    vals = ',\n  '.join(
        '(' + ', '.join([q(x['vid']), q(x['title']), q(x['client']), q(x['description']), q(x['video_url']),
                         q(x['status']), str(x['sort']), q(x['cat'])]) + ')'
        for x in out_rows
    )
    o.append('insert into _yt values\n  ' + vals + ';\n')
    o.append('''-- Add only videos whose YouTube id isn't on the site yet, and give just those their category
with added as (
  insert into public.projects (title, client, description, video_url, status, sort)
  select y.title, y.client, y.description, y.video_url, y.status, y.sort
  from _yt y
  where not exists (select 1 from public.projects p where p.video_url like '%' || y.vid || '%')
  returning id, video_url
)
insert into public.project_categories (project_id, category_id)
select a.id, c.id
from added a
join _yt y on y.video_url = a.video_url
join public.categories c on c.slug = y.cat
on conflict do nothing;

commit;

-- Check
select
  (select count(*) from public.projects) as total_projects,
  (select count(*) from public.projects where status = 'published') as published,
  (select count(*) from public.projects where status = 'draft') as drafts;''')
    sys.stdout.write('\n'.join(o) + '\n')
    sys.stderr.write(f'{cur} curated new videos ({pub} published), {uncurated} uncurated rows, {len(FIXES)} fixes\n')
    for n in notes:
        sys.stderr.write(f'  {n}\n')


if __name__ == '__main__':
    main(sys.argv[1])
