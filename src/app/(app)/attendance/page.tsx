'use client'
import Crud from '@/components/Crud'
import { createClient } from '@/lib/supabase/client'
import { nowLocal } from '@/lib/format'

export default function Page() {
  return <Crud table="member_attendance" pk="attendance_id" title="Attendance" noun="check-in" plural="check-ins" orderBy="check_in_time" ascending={false}
    blurb="Who is in the building. Add a check-in, then use Check out when they leave."
    rowActions={(row, reload) => row.check_out_time ? null : (
      <button className="btn dark small" onClick={async () => {
        await createClient().from('member_attendance').update({ check_out_time: new Date().toISOString() }).eq('attendance_id', row.attendance_id)
        reload()
      }}>Check out</button>
    )}
    fields={[
      { key: 'member_id', label: 'Member', required: true, ref: { table: 'members', pk: 'member_id', label: 'full_name' } },
      { key: 'check_in_time', label: 'Checked in', type: 'datetime', required: true, default: nowLocal },
      { key: 'check_out_time', label: 'Checked out', type: 'datetime' },
    ]} />
}
