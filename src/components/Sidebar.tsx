'use client'
import Link from 'next/link'
import { usePathname, useRouter } from 'next/navigation'
import { createClient } from '@/lib/supabase/client'

const NAV = [
  ['/', 'Overview'], ['/members', 'Members'], ['/plans', 'Plans'], ['/payments', 'Payments'],
  ['/attendance', 'Attendance'], ['/workouts', 'Workouts'], ['/equipment', 'Equipment'],
  ['/equipment-logs', 'Issue log'], ['/staff', 'Staff'],
]

export function SignOutButton({ className = 'btn ghost small' }: { className?: string }) {
  const router = useRouter()
  return (
    <button className={className} onClick={async () => { await createClient().auth.signOut(); router.push('/login'); router.refresh() }}>
      Sign out
    </button>
  )
}

export default function Sidebar({ name, role }: { name: string; role: string }) {
  const path = usePathname()
  return (
    <aside className="side">
      <div className="brand"><i />Rackhouse</div>
      <nav className="nav" aria-label="Main">
        {NAV.map(([href, label]) => (
          <Link key={href} href={href} className={(href === '/' ? path === '/' : path.startsWith(href)) ? 'on' : ''}>{label}</Link>
        ))}
      </nav>
      <div className="who"><b>{name}</b><span style={{ textTransform: 'capitalize' }}>{role}</span><div style={{ marginTop: 8 }}><SignOutButton className="btn dark small" /></div></div>
    </aside>
  )
}
