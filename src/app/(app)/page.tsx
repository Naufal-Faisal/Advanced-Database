import { createClient } from '@/lib/supabase/server'
import { money } from '@/lib/format'

export const dynamic = 'force-dynamic'

export default async function Overview() {
  const sb = await createClient()
  const now = new Date()
  const today = now.toISOString().slice(0, 10)
  const monthStart = today.slice(0, 8) + '01'
  const in7 = new Date(now.getTime() + 7 * 864e5).toISOString().slice(0, 10)
  const dayStart = new Date(now); dayStart.setHours(0, 0, 0, 0)

  const [active, checkins, issues, pays, expiring, openLogs] = await Promise.all([
    sb.from('members').select('*', { count: 'exact', head: true }).eq('status', 'active'),
    sb.from('member_attendance').select('*', { count: 'exact', head: true }).gte('check_in_time', dayStart.toISOString()),
    sb.from('equipment_logs').select('*', { count: 'exact', head: true }).eq('resolved', false),
    sb.from('payments').select('amount_paid').gte('payment_date', monthStart),
    sb.from('members').select('member_id, full_name, expiry_date').gte('expiry_date', today).lte('expiry_date', in7).order('expiry_date').limit(8),
    sb.from('equipment_logs').select('log_id, issue_description, reported_at, equipment(equipment_name)').eq('resolved', false).order('reported_at', { ascending: false }).limit(6),
  ])
  const revenue = (pays.data ?? []).reduce((s: number, r: any) => s + Number(r.amount_paid || 0), 0)
  const stats: [string, string | number][] = [
    ['Active members', active.count ?? 0], ['Check-ins today', checkins.count ?? 0],
    ['Revenue this month', money(revenue)], ['Open equipment issues', issues.count ?? 0],
  ]

  return (
    <>
      <div className="head"><div><h1>Overview</h1><p>What needs attention at the desk today.</p></div></div>
      <div className="stats">{stats.map(([l, v]) => <div className="stat" key={l}><span>{l}</span><b>{v}</b></div>)}</div>
      <div className="cols">
        <section className="panel">
          <h2>Memberships ending in 7 days</h2>
          {(expiring.data ?? []).length === 0 ? <p className="muted">No memberships are ending this week.</p> : (
            <ul>{expiring.data!.map((m: any) => <li key={m.member_id}><span>{m.full_name}</span><span className="muted">{new Date(m.expiry_date + 'T12:00:00').toLocaleDateString([], { dateStyle: 'medium' })}</span></li>)}</ul>
          )}
        </section>
        <section className="panel">
          <h2>Open equipment issues</h2>
          {(openLogs.data ?? []).length === 0 ? <p className="muted">Nothing is broken right now.</p> : (
            <ul>{openLogs.data!.map((l: any) => <li key={l.log_id}><span><b>{(Array.isArray(l.equipment) ? l.equipment[0] : l.equipment)?.equipment_name ?? 'Equipment'}</b> <span className="muted">{l.issue_description}</span></span></li>)}</ul>
          )}
        </section>
      </div>
    </>
  )
}
