import { redirect } from 'next/navigation'
import { createClient } from '@/lib/supabase/server'
import Sidebar, { SignOutButton } from '@/components/Sidebar'

export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) redirect('/login')

  const { data: staff, error } = await supabase
    .from('personnel').select('staff_id, full_name, role, is_active').eq('auth_user_id', user.id).maybeSingle()

  if (!staff || !staff.is_active) {
    return (
      <div className="login"><div className="panel2" style={{ gridColumn: '1/-1' }}>
        <div className="card"><div className="tape" /><div style={{ padding: 24, display: 'grid', gap: 12 }}>
          <h2>No staff access</h2>
          <p className="muted" style={{ margin: 0 }}>
            {error ? `Could not read your staff record: ${error.message}` : `${user.email} is not linked to an active staff record. Ask an admin to set auth_user_id on your personnel row.`}
          </p>
          <SignOutButton className="btn" />
        </div></div>
      </div></div>
    )
  }

  return (
    <div className="shell">
      <Sidebar name={staff.full_name} role={staff.role} />
      <main className="main">{children}</main>
    </div>
  )
}
