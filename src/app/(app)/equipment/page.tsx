'use client'
import Crud from '@/components/Crud'

export default function Page() {
  return <Crud table="equipment" pk="equipment_id" title="Equipment" noun="item" plural="equipment" orderBy="equipment_name"
    blurb="Everything on the gym floor and what condition it is in."
    fields={[
      { key: 'equipment_name', label: 'Name', required: true },
      { key: 'category', label: 'Category' },
      { key: 'purchase_date', label: 'Purchased', type: 'date' },
      { key: 'condition_status', label: 'Condition', type: 'select', options: ['operational', 'needs_maintenance', 'out_of_order'], default: 'operational' },
    ]} />
}
