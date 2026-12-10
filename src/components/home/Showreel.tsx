import { Icon } from '../Icon'
import { CONTACT, SHOWREEL_URL } from '../../content/site'
import { embedUrl } from '../../lib/video'

const SHOWREEL = ((import.meta.env.VITE_SHOWREEL_URL as string | undefined) || SHOWREEL_URL).trim()
// Plays muted on a loop like a moving poster; viewers can unmute or go fullscreen from the player.
const EMBED = embedUrl(SHOWREEL, { autoplay: true, muted: true, loop: true })
const IS_FILE = !EMBED && /\.(mp4|webm|mov)(\?|$)/i.test(SHOWREEL)

export function Showreel() {
  return (
    <section className="wrap" id="reel" aria-label="Showreel">
      <div className={`reel${EMBED || IS_FILE ? ' reel--video' : ''}`} data-reveal="">
        {EMBED ? (
          <iframe
            src={EMBED}
            title="The K Reaction showreel"
            allow="autoplay; fullscreen; picture-in-picture"
            allowFullScreen
            loading="lazy"
          />
        ) : IS_FILE ? (
          <video src={SHOWREEL} autoPlay muted loop playsInline controls />
        ) : (
          <>
            <a className="reel__play" href={CONTACT.youtube} target="_blank" rel="noopener" aria-label="Watch our work on YouTube">
              <Icon name="play" size={28} color="#fff" />
            </a>
            <span className="reel__caption">Showreel 2026</span>
          </>
        )}
      </div>
    </section>
  )
}
