-- Import of YouTube channel videos (Google Takeout videos.csv)
-- 71 new videos: 55 published, 16 drafts. Also fixes 5 projects from the Framer import. Safe to run twice.
--   91 videos not in the curated list: skipped if already on the site, otherwise added as drafts with a guessed category
begin;

-- 1) Fix Framer projects that pointed at the wrong video (only while still wrong)
update public.projects set video_url = 'https://www.youtube.com/shorts/ghjbN7C2-TE', status = 'published'
where title = 'Ben Bakson playing at OMG Orlando' and (video_url is null or video_url not like '%ghjbN7C2-TE%' or status = 'draft');
update public.projects set video_url = 'https://www.youtube.com/shorts/YCyxwdlmgOI', status = 'published'
where title = 'Alex Acosta at OMG Orlando' and (video_url is null or video_url not like '%YCyxwdlmgOI%' or status = 'draft');
update public.projects set video_url = 'https://www.youtube.com/shorts/yh2ME55_SBk', status = 'published'
where title = 'Nina Flowers at OMG Orlando' and (video_url is null or video_url not like '%yh2ME55_SBk%' or status = 'draft');
update public.projects set video_url = 'https://www.youtube.com/shorts/e3ySmR_Hs00', status = 'published'
where title = 'Jerac Playing at OMG Orlando After hours' and (video_url is null or video_url not like '%e3ySmR_Hs00%' or status = 'draft');
update public.projects set video_url = 'https://www.youtube.com/shorts/xqSz8BwuJ3s', status = 'published'
where title = 'TUFF Leather party' and (video_url is null or video_url not like '%xqSz8BwuJ3s%' or status = 'draft');

-- 2) New videos
create temp table _yt (vid text, title text, client text, description text, video_url text, status text, sort int, cat text) on commit drop;
insert into _yt values
  ('gqRQHstMytQ', 'A look at a recent creative project for The Joker. 🎬', null, null, 'https://www.youtube.com/shorts/gqRQHstMytQ', 'published', 100, 'commercials'),
  ('aWaulXFtzWc', 'A beautiful celebration of love aboard Virgin Voyages. ⚓❤️', 'Virgin Voyages', 'The K Reaction had the pleasure of capturing this special wedding at sea, documenting the emotions, intimate moments, and unforgettable memories of a couple celebrating their love in the middle of the ocean.', 'https://www.youtube.com/watch?v=aWaulXFtzWc', 'published', 101, 'nightlife'),
  ('TLJ-u0Ai24c', 'Exclusive Music Video Premiere of Smile by BeaBea', 'BeaBea', null, 'https://www.youtube.com/shorts/TLJ-u0Ai24c', 'published', 102, 'music-videos'),
  ('DsFzXnNG7ak', 'Horizontal Demo', null, null, 'https://www.youtube.com/watch?v=DsFzXnNG7ak', 'draft', 103, 'shorts-reels'),
  ('_6jUqv5Cpow', 'New Video Demo Reel - The best of my work', null, null, 'https://www.youtube.com/shorts/_6jUqv5Cpow', 'draft', 104, 'shorts-reels'),
  ('ZGgQWYcA_90', 'Miami Swim Week', null, null, 'https://www.youtube.com/shorts/ZGgQWYcA_90', 'published', 105, 'shorts-reels'),
  ('yRXo-jOtQ8k', 'Drag Race super star Brooke Lynn Hytes at the legendary Palace of South Beach', 'Palace Bar', null, 'https://www.youtube.com/shorts/yRXo-jOtQ8k', 'published', 106, 'drag-queens'),
  ('--pScB7a7ZY', 'Manlesque', null, null, 'https://www.youtube.com/shorts/--pScB7a7ZY', 'published', 107, 'nightlife'),
  ('xpG2JIdXxkg', 'Rooftop vibes', null, null, 'https://www.youtube.com/shorts/xpG2JIdXxkg', 'published', 108, 'nightlife'),
  ('UualobI--v4', 'Flashing Back to the Future at Palace', 'Palace Bar', null, 'https://www.youtube.com/watch?v=UualobI--v4', 'published', 109, 'drag-queens'),
  ('Pez-f1ysrzs', 'Snow party recap', null, null, 'https://www.youtube.com/shorts/Pez-f1ysrzs', 'published', 110, 'nightlife'),
  ('d7Otcr5b7zc', 'Vizion Production during Urge Thanksgiving weekend', 'Urge', null, 'https://www.youtube.com/shorts/d7Otcr5b7zc', 'published', 111, 'nightlife'),
  ('VXAdl0v_3uo', 'February 13, 2026', null, null, 'https://www.youtube.com/shorts/VXAdl0v_3uo', 'draft', 112, 'nightlife'),
  ('W0tBUkJkoGc', 'Real conversations, real pressure — the parts you don’t usually see. BTS of Urge production', 'Urge', null, 'https://www.youtube.com/watch?v=W0tBUkJkoGc', 'published', 113, 'behind-the-scenes'),
  ('J82CdYBHqJM', 'Teaser Chicago at Palace', 'Palace Bar', null, 'https://www.youtube.com/shorts/J82CdYBHqJM', 'published', 114, 'drag-queens'),
  ('DdntgSiB2vQ', 'Palace Turnabout 2nd day', 'Palace Bar', null, 'https://www.youtube.com/watch?v=DdntgSiB2vQ', 'published', 115, 'drag-queens'),
  ('OQfvFNdyu_U', 'OMG! Orlando 2025 recap', 'OMG Orlando', null, 'https://www.youtube.com/shorts/OQfvFNdyu_U', 'published', 116, 'nightlife'),
  ('3PBKK5srHSg', 'Saucy Santana at Palace', 'Palace Bar', null, 'https://www.youtube.com/shorts/3PBKK5srHSg', 'published', 117, 'live-set'),
  ('QaAfUeCyjac', 'Urge Labor Day weekend - DJ Anne Louise', 'Urge', null, 'https://www.youtube.com/shorts/QaAfUeCyjac', 'published', 118, 'dj'),
  ('VErMrirWhPA', 'Drag Makeover at the legendary Palace of South Beach Miami. Turnabout Day 1', 'Palace Bar', null, 'https://www.youtube.com/watch?v=VErMrirWhPA', 'published', 119, 'drag-queens'),
  ('6pGj2E-wz_0', 'Palace Bar X Serch Production join forces for energy pool party', 'Palace Bar', null, 'https://www.youtube.com/watch?v=6pGj2E-wz_0', 'published', 120, 'nightlife'),
  ('lN6zOWtTyes', 'Weekend Recap of The Manor White Festival', 'The Manor', null, 'https://www.youtube.com/watch?v=lN6zOWtTyes', 'published', 121, 'festival'),
  ('Eq819bo1WJY', 'International DJ Erik Vilar at The Manor for White Festival 2025', 'The Manor', null, 'https://www.youtube.com/shorts/Eq819bo1WJY', 'published', 122, 'dj'),
  ('H87dYR9LAFk', 'Nina Flowers at The Manor for White Festival', 'The Manor', null, 'https://www.youtube.com/shorts/H87dYR9LAFk', 'published', 123, 'dj'),
  ('t3QE-dYsySY', 'White Festival at The Manor Friday recap', 'The Manor', null, 'https://www.youtube.com/shorts/t3QE-dYsySY', 'published', 124, 'festival'),
  ('FSTdM73BleM', 'Full moon part recap at Palace rooftop', 'Palace Bar', null, 'https://www.youtube.com/shorts/FSTdM73BleM', 'published', 125, 'nightlife'),
  ('11DmOXpQ5sI', 'Full moon party at Palace', 'Palace Bar', null, 'https://www.youtube.com/shorts/11DmOXpQ5sI', 'published', 126, 'nightlife'),
  ('ULPn2FDQGJ0', 'Penthouse south beach', null, null, 'https://www.youtube.com/watch?v=ULPn2FDQGJ0', 'published', 127, 'real-estate'),
  ('eCmYY_T6KXA', 'DJ Jerac B2B Jesus Montanez at Urge 4th of July', 'Urge', null, 'https://www.youtube.com/shorts/eCmYY_T6KXA', 'published', 128, 'dj'),
  ('Tdn7LemkiRU', 'Yazz Burrell B2B Yordy at urge Indepen Dnce', 'Urge', null, 'https://www.youtube.com/shorts/Tdn7LemkiRU', 'published', 129, 'dj'),
  ('yQjnA7ELJPw', 'Serch Productions Beach Boys at Palace Rooftop with DJ Juka', 'Palace Bar', null, 'https://www.youtube.com/shorts/yQjnA7ELJPw', 'published', 130, 'dj'),
  ('NBw3OmQ0tUc', 'International DJ Dani Brasil at Palace Rooftop', 'Palace Bar', null, 'https://www.youtube.com/shorts/NBw3OmQ0tUc', 'published', 131, 'dj'),
  ('E20xZ2byR0Q', 'Jerac B2B Leo Blanco at Washington DC Pride 2025 Kinetic presents', null, null, 'https://www.youtube.com/shorts/E20xZ2byR0Q', 'published', 132, 'dj'),
  ('fFxzBNJOszI', 'palace show featurevideo for website', 'Palace Bar', null, 'https://www.youtube.com/shorts/fFxzBNJOszI', 'draft', 133, 'behind-the-scenes'),
  ('3Ke4X_d6V8A', 'Show reel Website', null, null, 'https://www.youtube.com/shorts/3Ke4X_d6V8A', 'draft', 134, 'behind-the-scenes'),
  ('neu3BDKJxYM', 'Rupaul Drag race star Naomi Smalls at Nomanors bar', 'No Manors', null, 'https://www.youtube.com/shorts/neu3BDKJxYM', 'draft', 135, 'drag-queens'),
  ('r5h21L01Vp4', 'Go Freddie Event at No Manors with Drag Race super star Naomi Smalls performing', 'No Manors', null, 'https://www.youtube.com/shorts/r5h21L01Vp4', 'draft', 136, 'drag-queens'),
  ('ABWLEynv-84', 'Naomi Smalls at No Manors - GoFreddie event', 'No Manors', null, 'https://www.youtube.com/shorts/ABWLEynv-84', 'published', 137, 'drag-queens'),
  ('yoZL55wdN2E', 'LPN Action Finale after closing party', null, null, 'https://www.youtube.com/shorts/yoZL55wdN2E', 'draft', 138, 'nightlife'),
  ('SDsMVAw6rQk', 'LPN Winter party weekend Miami', null, null, 'https://www.youtube.com/shorts/SDsMVAw6rQk', 'draft', 139, 'nightlife'),
  ('Za254TuoAns', 'TUFF Party', null, null, 'https://www.youtube.com/shorts/Za254TuoAns', 'draft', 140, 'nightlife'),
  ('ugV1W1iJIS0', 'TUFF recap Cartfish on the decks', null, null, 'https://www.youtube.com/shorts/ugV1W1iJIS0', 'draft', 142, 'nightlife'),
  ('oP5YRJtudAs', 'LPN Cowboy weekend', null, null, 'https://www.youtube.com/shorts/oP5YRJtudAs', 'draft', 143, 'nightlife'),
  ('-ieCpEcTeHA', 'Boat Lifestyle', null, '(I do not own the rights of the song) not monetizing', 'https://www.youtube.com/shorts/-ieCpEcTeHA', 'draft', 144, 'real-estate'),
  ('CpA2E1b1BQw', 'Boat lifestyle', null, null, 'https://www.youtube.com/watch?v=CpA2E1b1BQw', 'draft', 145, 'real-estate'),
  ('BJxnyJITUQY', 'Last dance of the year at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/watch?v=BJxnyJITUQY', 'draft', 146, 'drag-queens'),
  ('S_PwlcenvX4', 'Recap New Years Disco Ball at Palace', 'Palace Bar', null, 'https://www.youtube.com/shorts/S_PwlcenvX4', 'draft', 147, 'drag-queens'),
  ('fC52AhsHd5U', 'New years recap at Palace', 'Palace Bar', null, 'https://www.youtube.com/shorts/fC52AhsHd5U', 'draft', 148, 'drag-queens'),
  ('FXCJ8cO2bSY', 'Palace Anniversary 2025', 'Palace Bar', null, 'https://www.youtube.com/watch?v=FXCJ8cO2bSY', 'published', 149, 'nightlife'),
  ('dsvw-TTJ5wM', 'Moulin Rouge anniversary at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/dsvw-TTJ5wM', 'draft', 150, 'drag-queens'),
  ('62cstMJiM_8', 'TS Maddison hosting at Palace Bar Miami Beach', 'Palace Bar', null, 'https://www.youtube.com/watch?v=62cstMJiM_8', 'draft', 151, 'drag-queens'),
  ('wlw6cl6v_9M', 'No Manors Got Talent Commercial Promo', 'No Manors', null, 'https://www.youtube.com/watch?v=wlw6cl6v_9M', 'draft', 152, 'promo'),
  ('bwUKQMBoRbY', 'Vizion Production Miami Beach at Winter Party', 'Vizion Production', null, 'https://www.youtube.com/shorts/bwUKQMBoRbY', 'draft', 153, 'nightlife'),
  ('B397WkK3o8I', 'Vizion Productions at Winter Party', 'Vizion Production', null, 'https://www.youtube.com/shorts/B397WkK3o8I', 'draft', 154, 'nightlife'),
  ('RLGZYuXhbxI', 'Video for Vizion Production Winter Party Miami Beach', 'Vizion Production', null, 'https://www.youtube.com/shorts/RLGZYuXhbxI', 'published', 155, 'nightlife'),
  ('HZaXXF2ZgwI', 'Eliad Cohen Alfie Acuri, Steve Levi - Spectrum (Say My Name) (Visualizer)', null, null, 'https://www.youtube.com/watch?v=HZaXXF2ZgwI', 'draft', 156, 'nightlife'),
  ('168EByR1ObU', 'Drag Race Winner Trinity The Tuck at Palace Bar Miami', 'Palace Bar', null, 'https://www.youtube.com/shorts/168EByR1ObU', 'draft', 157, 'drag-queens'),
  ('Z4Z3c-O_Ehg', 'Disco Glitter weekend at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/Z4Z3c-O_Ehg', 'draft', 158, 'drag-queens'),
  ('B8kQpiCGC2s', 'Promo food at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/B8kQpiCGC2s', 'draft', 159, 'drag-queens'),
  ('QCM07tYG5Xg', 'Cocktails at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/QCM07tYG5Xg', 'draft', 160, 'drag-queens'),
  ('IwTbwxynvuw', 'Promo video of cocktails for Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/IwTbwxynvuw', 'draft', 161, 'drag-queens'),
  ('Oo-y0bD3Yss', 'London Adour serving drinks', null, null, 'https://www.youtube.com/shorts/Oo-y0bD3Yss', 'draft', 162, 'culinary'),
  ('oxcXPeftTBM', 'Palace Bar drinks', 'Palace Bar', null, 'https://www.youtube.com/shorts/oxcXPeftTBM', 'draft', 163, 'drag-queens'),
  ('VJUXlIsN33w', 'Drink Promo at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/VJUXlIsN33w', 'draft', 164, 'drag-queens'),
  ('vdxmh8JKdGc', 'Drinks at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/vdxmh8JKdGc', 'draft', 165, 'drag-queens'),
  ('pl32XVFLj6I', 'The queens of Palace having lunch', 'Palace Bar', null, 'https://www.youtube.com/shorts/pl32XVFLj6I', 'draft', 166, 'drag-queens'),
  ('8R7rWrhJZ4c', 'Making pasta Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/8R7rWrhJZ4c', 'draft', 167, 'drag-queens'),
  ('_yXoF38Y41k', 'Palace Bar menú promo', 'Palace Bar', null, 'https://www.youtube.com/shorts/_yXoF38Y41k', 'draft', 168, 'drag-queens'),
  ('Rg_nIQxZfhY', 'Promo video menu for Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/Rg_nIQxZfhY', 'draft', 169, 'drag-queens'),
  ('A9FasmQVRZw', 'DJ Vicky Kuba playing at LPN AFTERHOURS', null, null, 'https://www.youtube.com/shorts/A9FasmQVRZw', 'draft', 170, 'dj'),
  ('UehNn7rs7Js', 'DJ Juka🇲🇽 playing at LPN AFTERHOURS', null, null, 'https://www.youtube.com/shorts/UehNn7rs7Js', 'draft', 171, 'dj'),
  ('274wypqA8yU', 'Recap LPN Jungle weekend', null, null, 'https://www.youtube.com/watch?v=274wypqA8yU', 'draft', 172, 'nightlife'),
  ('z7KkjiCUvfQ', 'DJ Jerac playing at Urge Pool Party', 'Urge', null, 'https://www.youtube.com/shorts/z7KkjiCUvfQ', 'draft', 173, 'dj'),
  ('bWmfCJJ488o', 'Yazz Burrell playing at OMG Orlando', 'OMG Orlando', null, 'https://www.youtube.com/shorts/bWmfCJJ488o', 'draft', 174, 'dj'),
  ('YyS9I7596mQ', 'Promo for Tito’s Vodka at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/YyS9I7596mQ', 'draft', 179, 'drag-queens'),
  ('pAICHnAKXMg', 'Eliad Cohen Playing at Urge Pool Party', 'Urge', null, 'https://www.youtube.com/shorts/pAICHnAKXMg', 'draft', 180, 'dj'),
  ('4thg75oyvF0', 'Tiffany Fantasia Promo for Tito’s Vodka', null, null, 'https://www.youtube.com/shorts/4thg75oyvF0', 'draft', 181, 'promo'),
  ('n-kwvkikp34', 'Tito’s Vodka promo with Tiffany Fantasia from Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/n-kwvkikp34', 'draft', 182, 'drag-queens'),
  ('sU36Jzq7804', 'Urbn Village Real Estate Video 2', null, null, 'https://www.youtube.com/shorts/sU36Jzq7804', 'draft', 183, 'real-estate'),
  ('7pOkWiqVY0Q', 'Urbn Village On Fifth Avenue Real Estate Video', null, null, 'https://www.youtube.com/watch?v=7pOkWiqVY0Q', 'draft', 184, 'real-estate'),
  ('F4TifAStDQI', 'The Missionary of Happiness - International DJ Anne Louise playing at OMG Orlando AfterHours', 'OMG Orlando', null, 'https://www.youtube.com/shorts/F4TifAStDQI', 'draft', 185, 'dj'),
  ('a_zyzguf_4I', 'DJ Yordy Batista playing at OMG Orlando', 'OMG Orlando', null, 'https://www.youtube.com/shorts/a_zyzguf_4I', 'draft', 186, 'dj'),
  ('fWVU3qzG7Ec', 'OMG Orlando Recap weekend 2023', 'OMG Orlando', null, 'https://www.youtube.com/shorts/fWVU3qzG7Ec', 'draft', 187, 'nightlife'),
  ('W3vMH6hmXc0', 'Adrián Dalera last performance at LPN 🕊️', null, null, 'https://www.youtube.com/shorts/W3vMH6hmXc0', 'draft', 188, 'nightlife'),
  ('dkpTZwSkCwc', 'Arkan DJs playing at LPN AfterHours Miami', null, null, 'https://www.youtube.com/shorts/dkpTZwSkCwc', 'draft', 189, 'dj'),
  ('JCRHs2nGpn0', 'DJ Verenzuela plays at LPN', null, null, 'https://www.youtube.com/shorts/JCRHs2nGpn0', 'draft', 190, 'dj'),
  ('3TjvUP83vlg', 'Howgarts at LPN Miami - Halloween weekend', null, null, 'https://www.youtube.com/shorts/3TjvUP83vlg', 'draft', 191, 'nightlife'),
  ('eyzSHDNDcto', 'Living on My Own - Eliad Cohen playing at The Manors', 'The Manor', null, 'https://www.youtube.com/shorts/eyzSHDNDcto', 'draft', 192, 'dj'),
  ('jX326BIi8Hs', 'Promo Video DJ Cesar Hernandz Plays at LPN AfterHours Miami', null, null, 'https://www.youtube.com/shorts/jX326BIi8Hs', 'draft', 193, 'dj'),
  ('UHVb5aOCeHg', 'DJ Cesar Hernandz Plays at LPN', null, null, 'https://www.youtube.com/shorts/UHVb5aOCeHg', 'draft', 194, 'dj'),
  ('0m4l5Zrmsks', 'Promo Video for DJ Cesar Hernandz', null, null, 'https://www.youtube.com/shorts/0m4l5Zrmsks', 'draft', 195, 'dj'),
  ('lfxsnXeSze8', 'Dj David Alvhar plays at LPN 12 years Anniversary', null, null, 'https://www.youtube.com/shorts/lfxsnXeSze8', 'draft', 196, 'dj'),
  ('nmjBpAPe0AQ', 'Promo video for DJ David Alvhar', null, null, 'https://www.youtube.com/shorts/nmjBpAPe0AQ', 'published', 197, 'dj'),
  ('yd0ecE3oX-w', 'F*ck it Friday at OG Cannabis Cafe', null, null, 'https://www.youtube.com/shorts/yd0ecE3oX-w', 'draft', 198, 'nightlife'),
  ('Lyiqmo3KuxE', 'Fuck It Friday 2 in LA', null, null, 'https://www.youtube.com/shorts/Lyiqmo3KuxE', 'draft', 199, 'nightlife'),
  ('3iF1GvdZecQ', 'F*ck It Friday Event Recap', null, null, 'https://www.youtube.com/shorts/3iF1GvdZecQ', 'draft', 200, 'nightlife'),
  ('NqnkY9wiCzY', 'Drag Brunch LA Fun at OG Cannabis Cafe', null, null, 'https://www.youtube.com/shorts/NqnkY9wiCzY', 'draft', 201, 'drag-queens'),
  ('S5kI5ar8iMU', 'Drag Brunch LA', null, null, 'https://www.youtube.com/shorts/S5kI5ar8iMU', 'draft', 202, 'drag-queens'),
  ('ksbdTqbuh-U', 'No Manors Promo Viideos Social Media', 'No Manors', null, 'https://www.youtube.com/shorts/ksbdTqbuh-U', 'draft', 203, 'promo'),
  ('fEhLk6IZiag', 'Stripped Down Saturday No Manors', 'No Manors', null, 'https://www.youtube.com/shorts/fEhLk6IZiag', 'draft', 204, 'nightlife'),
  ('tREIV8Kmqo4', 'Thursday Latin Night at No Manors', 'No Manors', null, 'https://www.youtube.com/shorts/tREIV8Kmqo4', 'draft', 205, 'nightlife'),
  ('imCKeHXcvdg', 'No Manors Bar & Lounge One Year Anniversary 2023', 'No Manors', null, 'https://www.youtube.com/shorts/imCKeHXcvdg', 'draft', 206, 'nightlife'),
  ('_keH_xSaMJI', 'Promo Infused Drinks', null, null, 'https://www.youtube.com/shorts/_keH_xSaMJI', 'draft', 207, 'promo'),
  ('C6xPVp5yYIY', 'Infused Drinks', null, null, 'https://www.youtube.com/shorts/C6xPVp5yYIY', 'draft', 208, 'culinary'),
  ('PTSbhSQkUOY', 'Cannabis Caffee food', null, null, 'https://www.youtube.com/shorts/PTSbhSQkUOY', 'draft', 209, 'culinary'),
  ('a0BijsA1jOQ', 'Drag Brunch LA! Recap', null, null, 'https://www.youtube.com/shorts/a0BijsA1jOQ', 'draft', 210, 'drag-queens'),
  ('F7CVzdQL3JM', 'Infused Tea reels', null, null, 'https://www.youtube.com/shorts/F7CVzdQL3JM', 'draft', 211, 'nightlife'),
  ('DJ4DtbBo0m8', 'Eliad Cohen - Touch Me', null, null, 'https://www.youtube.com/shorts/DJ4DtbBo0m8', 'draft', 6112, 'nightlife'),
  ('VQCTdC-JtCU', 'Eliad Cohen - Dangerous', null, null, 'https://www.youtube.com/shorts/VQCTdC-JtCU', 'draft', 6113, 'nightlife'),
  ('dD_ukLvbUoA', 'Eliad Cohen - Enjoy the Silence', null, null, 'https://www.youtube.com/shorts/dD_ukLvbUoA', 'draft', 6114, 'nightlife'),
  ('9iBlXhpszYw', 'Eliad Cohen Pride', null, null, 'https://www.youtube.com/shorts/9iBlXhpszYw', 'draft', 6115, 'festival'),
  ('jxn3gEDj5sc', 'Eliad Cohen kick off Pride', null, null, 'https://www.youtube.com/shorts/jxn3gEDj5sc', 'draft', 6116, 'festival'),
  ('xkoID3PMf8Q', 'Pride Kick off Eliad Cohen - Ain’t Your Geisha', null, null, 'https://www.youtube.com/shorts/xkoID3PMf8Q', 'draft', 6117, 'festival'),
  ('fhjWtaxdMEI', 'White Festival', null, null, 'https://www.youtube.com/shorts/fhjWtaxdMEI', 'draft', 6118, 'festival'),
  ('pIP88TJSku4', 'White Fort Lauderdale Party', null, null, 'https://www.youtube.com/shorts/pIP88TJSku4', 'draft', 6119, 'nightlife'),
  ('WKLAOGmnc9w', 'Miami Beach Pride 2024', null, null, 'https://www.youtube.com/shorts/WKLAOGmnc9w', 'draft', 6120, 'festival'),
  ('WTMPwkrh2zw', 'No Manors Burlesque show', 'No Manors', null, 'https://www.youtube.com/shorts/WTMPwkrh2zw', 'draft', 6121, 'nightlife'),
  ('Y3LHYwiozGQ', 'Burlesque show at No Manors', 'No Manors', null, 'https://www.youtube.com/shorts/Y3LHYwiozGQ', 'draft', 6122, 'nightlife'),
  ('uKYAi4QLmkQ', 'No Manors - Promo Video 1', 'No Manors', null, 'https://www.youtube.com/shorts/uKYAi4QLmkQ', 'draft', 6123, 'promo'),
  ('8s24l8wsN6M', 'The Manor Complex - Matinee Group La Leche Promo', 'The Manor', null, 'https://www.youtube.com/shorts/8s24l8wsN6M', 'published', 6124, 'promo'),
  ('esIn7ELifps', 'The Drag queens of Palace Bar Miami Beach', 'Palace Bar', null, 'https://www.youtube.com/shorts/esIn7ELifps', 'draft', 6125, 'drag-queens'),
  ('hdMmL2KlW0s', 'Ada Vox at Palace Bar singing Live!', 'Palace Bar', null, 'https://www.youtube.com/shorts/hdMmL2KlW0s', 'draft', 6126, 'drag-queens'),
  ('dSSoQDVb29I', 'Palace Bar Drag Queens: Embodying Glamour', 'Palace Bar', null, 'https://www.youtube.com/shorts/dSSoQDVb29I', 'published', 6127, 'drag-queens'),
  ('CrnckapWMNE', 'Plane Jane at Palace Bar', 'Palace Bar', null, 'https://www.youtube.com/shorts/CrnckapWMNE', 'published', 6128, 'drag-queens'),
  ('JkyRBIB6Jr0', 'Miami Beach through my lens', null, null, 'https://www.youtube.com/shorts/JkyRBIB6Jr0', 'draft', 6129, 'nightlife'),
  ('GXTAD3exOYY', 'Britney weekend at Palace Bar Miami Beach Ft Derrick Barry', 'Palace Bar', null, 'https://www.youtube.com/shorts/GXTAD3exOYY', 'draft', 6130, 'drag-queens'),
  ('GHwcIaUflCE', 'Palace Bar Britney Brunch: Drag Royalty and Derrick Barry LIVE!| Recap Event', 'Palace Bar', null, 'https://www.youtube.com/shorts/GHwcIaUflCE', 'published', 6131, 'drag-queens'),
  ('_lVbzZOgQLM', 'The K Reaction video promos', null, null, 'https://www.youtube.com/shorts/_lVbzZOgQLM', 'published', 6132, 'promo'),
  ('N8nWYSDg4e4', 'Tinashe''s Spectacular Performance at Wyndwood Pride 2023', 'Wynwood Pride', null, 'https://www.youtube.com/watch?v=N8nWYSDg4e4', 'draft', 6133, 'festival'),
  ('6g0FGVePFzI', 'Tinashe''s Unforgettable Performance at Wyndwood Pride | Event Recap', 'Wynwood Pride', 'Step into the heart of Wyndwood Pride as Tinashe takes the stage in a performance that left us all in awe! Join us in this vibrant recap video that captures the essence of the event and the electrifying energy of Tinashe''s showstopping moment along with all the drag queen performances.', 'https://www.youtube.com/watch?v=6g0FGVePFzI', 'published', 6134, 'festival'),
  ('4SgU0QtNues', 'Wyndwood Pride 2023: Electrifying LGBTQ+ Event in Miami ft. Detox from RuPaul''s Drag Race', 'Wynwood Pride', '🌈 Experience the vibrant energy of Wyndwood Pride 2023 in Miami! 🎉✨', 'https://www.youtube.com/watch?v=4SgU0QtNues', 'published', 6135, 'festival'),
  ('Xqt83f4d6Tk', 'Invictus Promo Video 2', 'Invictus', null, 'https://www.youtube.com/shorts/Xqt83f4d6Tk', 'published', 6136, 'promo'),
  ('iR1Y0o_8i3w', 'Invictus Promo Video', 'Invictus', null, 'https://www.youtube.com/shorts/iR1Y0o_8i3w', 'published', 6137, 'promo'),
  ('CXLM8TFwtU0', 'Invictus shorts promo', 'Invictus', null, 'https://www.youtube.com/shorts/CXLM8TFwtU0', 'draft', 6138, 'promo'),
  ('_Yhik-e9pEM', '25 de Mayo in Miami: Celebrating Argentine Culture Across Borders', null, null, 'https://www.youtube.com/watch?v=_Yhik-e9pEM', 'published', 6139, 'nightlife'),
  ('MS1PokPEMJY', 'Video Blog Villereando X Miami', null, null, 'https://www.youtube.com/shorts/MS1PokPEMJY', 'draft', 6140, 'nightlife'),
  ('pz9SDhJNUjE', 'SknElements Promo Video', 'SknElements', null, 'https://www.youtube.com/shorts/pz9SDhJNUjE', 'draft', 6141, 'promo'),
  ('e782VVEjSIk', 'SknElements Promo Video', 'SknElements', null, 'https://www.youtube.com/shorts/e782VVEjSIk', 'draft', 6142, 'promo'),
  ('JR-b4iqCbvw', 'Vlog for "Villerando X Miami" At World Baseball Classic', null, null, 'https://www.youtube.com/shorts/JR-b4iqCbvw', 'published', 6143, 'shorts-reels'),
  ('YpgYe9OVfj0', 'Vlog For “Baby Me So Hungry” at DBakers', 'DBakers', null, 'https://www.youtube.com/watch?v=YpgYe9OVfj0', 'draft', 6144, 'shorts-reels'),
  ('9n_wgDkc7qQ', 'Vlog for "Baby Me So Hungry" at DBakers', 'DBakers', null, 'https://www.youtube.com/shorts/9n_wgDkc7qQ', 'published', 6145, 'shorts-reels'),
  ('TYcbV4lRPWo', 'Behind The Scenes for Vision Movie', null, null, 'https://www.youtube.com/shorts/TYcbV4lRPWo', 'draft', 6146, 'behind-the-scenes'),
  ('Zh4-WTHJQas', 'Main Party at C3Lab', null, null, 'https://www.youtube.com/shorts/Zh4-WTHJQas', 'published', 6147, 'nightlife'),
  ('8dF3QuuJbW0', 'Super Bowl Viewing Party at Matana', 'Matana', null, 'https://www.youtube.com/shorts/8dF3QuuJbW0', 'draft', 6148, 'nightlife'),
  ('su0L9vNrBQs', 'Drag Brunch at Selvatica Costa Rica', null, null, 'https://www.youtube.com/shorts/su0L9vNrBQs', 'draft', 6149, 'drag-queens'),
  ('0TIV_sP-kYA', 'Matana Drinks', 'Matana', null, 'https://www.youtube.com/shorts/0TIV_sP-kYA', 'published', 6150, 'culinary'),
  ('zVa8gJQjbDo', 'Matana Meat Dish', 'Matana', null, 'https://www.youtube.com/shorts/zVa8gJQjbDo', 'draft', 6151, 'culinary'),
  ('s94LNm1qlCc', 'Matana Tuna Dish', 'Matana', null, 'https://www.youtube.com/shorts/s94LNm1qlCc', 'draft', 6152, 'culinary'),
  ('9HwzZwaAqHc', 'Reel for Matana - Tuna Dish', 'Matana', null, 'https://www.youtube.com/shorts/9HwzZwaAqHc', 'draft', 6153, 'culinary'),
  ('ulAf52y7aYM', 'Whiskey Pitch Idea', null, null, 'https://www.youtube.com/shorts/ulAf52y7aYM', 'draft', 6154, 'commercials'),
  ('fSX3HMqNsTY', 'Purim Event at Matana', 'Matana', null, 'https://www.youtube.com/shorts/fSX3HMqNsTY', 'published', 6155, 'nightlife'),
  ('XiXiADQzLpE', 'Super Bowl Viewing Party at Matana', 'Matana', null, 'https://www.youtube.com/shorts/XiXiADQzLpE', 'published', 6156, 'nightlife'),
  ('I4gDYZZm2v8', 'Drag Brunch at Selvatica Costa Rica', null, null, 'https://www.youtube.com/shorts/I4gDYZZm2v8', 'published', 6157, 'drag-queens'),
  ('B_BPEhA29tk', 'Matana - Meat Dish', 'Matana', null, 'https://www.youtube.com/shorts/B_BPEhA29tk', 'published', 6158, 'culinary'),
  ('fsTtqsP7Hpw', 'Matana - Tuna Dish', 'Matana', null, 'https://www.youtube.com/shorts/fsTtqsP7Hpw', 'published', 6159, 'culinary'),
  ('nrhXdVv-VbU', 'Behind The Scenes for Vision Movies', null, null, 'https://www.youtube.com/shorts/nrhXdVv-VbU', 'draft', 6160, 'behind-the-scenes'),
  ('SKPOOesEIWg', 'Music video Irie Reyna Ft Prez P - Only One', null, 'Music video for Irie Reyna', 'https://www.youtube.com/watch?v=SKPOOesEIWg', 'draft', 6161, 'music-videos'),
  ('p7WREQe-bLo', 'Gopuff Pitch Idea', null, null, 'https://www.youtube.com/watch?v=p7WREQe-bLo', 'draft', 6162, 'commercials'),
  ('ulBb4kyNJnc', 'Promo for Estetica Le Fate', 'Estetica Le Fate', null, 'https://www.youtube.com/watch?v=ulBb4kyNJnc', 'published', 6163, 'promo'),
  ('Vw9yJ1Vpl68', 'SknElement Promo Video', 'SknElements', null, 'https://www.youtube.com/watch?v=Vw9yJ1Vpl68', 'published', 6164, 'promo'),
  ('CW-_9GZ6sSY', 'Breathin a song by Ariana Grande (Student Project)', null, null, 'https://www.youtube.com/watch?v=CW-_9GZ6sSY', 'draft', 6165, 'music-videos'),
  ('jeIQ99mKO3w', 'Dancin'' In Circles song by Lady Gaga (School Project)', null, null, 'https://www.youtube.com/watch?v=jeIQ99mKO3w', 'draft', 6166, 'music-videos');

-- Add only videos whose YouTube id isn't on the site yet, and give just those their category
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
  (select count(*) from public.projects where status = 'draft') as drafts;
