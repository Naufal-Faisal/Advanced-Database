'use client'
import Crud from '@/components/Crud'
import { today } from '@/lib/format'

export default function Page() {
  return <Crud table="personnel" pk="staff_id" title="Staff" noun="staff member" plural="staff" orderBy="full_name"
    blurb="Trainers, reception and maintenance. Only admins can change this list."
    fields={[
      { key: 'full_name', label: 'Name', required: true },
      { key: 'email', label: 'Email', type: 'email', required: true },
      { key: 'phone', label: 'Phone' },
      { key: 'role', label: 'Role', type: 'select', required: true, options: ['admin', 'trainer', 'receptionist', 'maintenance'] },
      { key: 'specialization', label: 'Specialization', hideInTable: true },
      { key: 'shift', label: 'Shift', hideInTable: true },
      { key: 'salary', label: 'Salary', type: 'money', hideInTable: true },
      { key: 'is_active', label: 'Active', type: 'checkbox', default: true },
      { key: 'hire_date', label: 'Hired', type: 'date', default: today },
    ]} />
}
