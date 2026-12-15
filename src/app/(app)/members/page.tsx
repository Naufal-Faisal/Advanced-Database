'use client'
import Crud from '@/components/Crud'
import { today } from '@/lib/format'

export default function Page() {
  return <Crud table="members" pk="member_id" title="Members" noun="member" plural="members" orderBy="full_name"
    blurb="Everyone who trains here, their membership status and assigned trainer."
    fields={[
      { key: 'full_name', label: 'Name', required: true },
      { key: 'email', label: 'Email', type: 'email', required: true },
      { key: 'phone', label: 'Phone' },
      { key: 'gender', label: 'Gender', type: 'select', options: ['male', 'female', 'other'], hideInTable: true },
      { key: 'date_of_birth', label: 'Date of birth', type: 'date', hideInTable: true },
      { key: 'fitness_goal', label: 'Fitness goal', hideInTable: true },
      { key: 'join_date', label: 'Joined', type: 'date', default: today },
      { key: 'expiry_date', label: 'Expires', type: 'date', hint: 'Updated automatically when a payment is recorded.' },
      { key: 'status', label: 'Status', type: 'select', options: ['active', 'expired', 'suspended'], default: 'active' },
      { key: 'trainer_id', label: 'Trainer', ref: { table: 'personnel', pk: 'staff_id', label: 'full_name', filter: (r) => r.role === 'trainer' } },
    ]} />
}
