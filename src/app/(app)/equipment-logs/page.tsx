'use client'
import Crud from '@/components/Crud'

export default function Page() {
  return <Crud table="equipment_logs" pk="log_id" title="Issue log" noun="issue" plural="issues" orderBy="reported_at" ascending={false}
    blurb="Faults reported on equipment and what the repair cost."
    fields={[
      { key: 'equipment_id', label: 'Equipment', required: true, ref: { table: 'equipment', pk: 'equipment_id', label: 'equipment_name' } },
      { key: 'issue_description', label: 'Issue', type: 'textarea', required: true },
      { key: 'reported_by', label: 'Reported by', ref: { table: 'personnel', pk: 'staff_id', label: 'full_name' } },
      { key: 'repair_cost', label: 'Repair cost', type: 'money', default: '0' },
      { key: 'resolved', label: 'Resolved', type: 'checkbox' },
      { key: 'reported_at', label: 'Reported', type: 'datetime', formHidden: true },
    ]} />
}
