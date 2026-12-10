import { useEffect, useState } from 'react'
import type { Session } from '@supabase/supabase-js'
import { supabase } from '../lib/supabase'

interface SessionState {
  session: Session | null
  isAdmin: boolean
  loading: boolean
  /** Set when Supabase could not be reached (e.g. the project is paused) */
  error: string | null
}

const TIMEOUT_MS = 12000

/** Current auth session plus whether the user is listed in the `admins` table. */
export function useSession(): SessionState {
  const [state, setState] = useState<SessionState>({
    session: null,
    isAdmin: false,
    loading: !!supabase,
    error: null,
  })

  useEffect(() => {
    if (!supabase) return
    const client = supabase
    let active = true
    let run = 0

    async function resolve(session: Session | null) {
      const mine = ++run
      if (!session) {
        if (active) setState({ session: null, isAdmin: false, loading: false, error: null })
        return
      }
      try {
        const timeout = new Promise<never>((_, reject) =>
          setTimeout(() => reject(new Error('timeout')), TIMEOUT_MS),
        )
        const { data, error } = await Promise.race([client.rpc('is_admin'), timeout])
        if (error) throw error
        if (active && mine === run) setState({ session, isAdmin: data === true, loading: false, error: null })
      } catch (err) {
        if (active && mine === run) {
          setState({
            session,
            isAdmin: false,
            loading: false,
            error:
              err instanceof Error && err.message === 'timeout'
                ? 'Supabase is not responding. If the project is paused, open supabase.com and click “Restore project”.'
                : `Could not check admin access: ${err instanceof Error ? err.message : String(err)}`,
          })
        }
      }
    }

    client.auth
      .getSession()
      .then(({ data }) => resolve(data.session))
      .catch(() => active && setState((s) => ({ ...s, loading: false, error: 'Could not reach Supabase.' })))

    // Never await Supabase calls inside this callback: supabase-js holds an auth
    // lock while it runs, so a nested call (like rpc) would wait forever.
    // Defer the work to the next tick instead.
    const { data: sub } = client.auth.onAuthStateChange((_event, session) => {
      setTimeout(() => void resolve(session), 0)
    })
    return () => {
      active = false
      sub.subscription.unsubscribe()
    }
  }, [])

  return state
}
