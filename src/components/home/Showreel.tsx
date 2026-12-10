import { Icon } from '../Icon'
import { CONTACT, SHOWREEL_MOBILE_URL, SHOWREEL_URL } from '../../content/site'
import { useMediaQuery } from '../../hooks/useMediaQuery'
import { embedUrl } from '../../lib/video'

const DESKTOP = ((import.meta.env.VITE_SHOWREEL_URL as string | undefined) || SHOWREEL_URL).trim()
const MOBILE = SHOWREEL_MOBILE_URL.trim()

/**
 * Showreel: plays muted on a loop like a moving poster, with no controls.
 * Phones get the vertical cut; only one video is ever loaded.
 */
export function Showreel() {
  const phone = useMediaQuery('(max-width: 767px)') && !!MOBILE
  const url = phone ? MOBILE : DESKTOP
  const embed = embedUrl(url, { autoplay: true, muted: true, loop: true, background: true })
  const isFile = !embed && /\.(mp4|webm|mov)(\?|$)/i.test(url)
  const hasVideo = !!embed || isFile

  return (
    <section className="wrap" id="reel" aria-label="Showreel">
      <div
        className={`reel${hasVideo ? ' reel--video' : ''}${hasVideo && phone ? ' reel--vertical' : ''}`}
        data-reveal=""
      >
        {embed ? (
          <iframe
            key={embed}
            src={embed}
            title="The K Reaction showreel"
            allow="autoplay; fullscreen; picture-in-picture"
            loading="lazy"
            tabIndex={-1}
          />
        ) : isFile ? (
          <video key={url} src={url} autoPlay muted loop playsInline />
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
