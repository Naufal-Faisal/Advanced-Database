'use client'
import Crud from '@/components/Crud'

export default function Page() {
  return <Crud table="membership_plans" pk="plan_id" title="Plans" noun="plan" plural="plans" orderBy="price"
    blurb="The memberships you sell. Only admins can change these."
    fields={[
      { key: 'plan_name', label: 'Plan', required: true },
      { key: 'duration_days', label: 'Duration (days)', type: 'number', required: true },
      { key: 'price', label: 'Price', type: 'money', required: true },
      { key: 'includes_personal_trainer', label: 'Includes personal trainer', type: 'checkbox' },
    ]} />
}
