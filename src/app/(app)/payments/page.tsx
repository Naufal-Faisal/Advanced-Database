'use client'
import Crud from '@/components/Crud'
import { addDays, today } from '@/lib/format'

export default function Page() {
  return <Crud table="payments" pk="payment_id" title="Payments" noun="payment" plural="payments" orderBy="payment_date" ascending={false}
    blurb="Record a payment and the member's expiry date and status update automatically."
    beforeSave={(v, refs) => {
      const plan = (refs.membership_plans ?? []).find((x) => x.plan_id === v.plan_id)
      if (plan) {
        if (v.amount_paid == null) v.amount_paid = plan.price
        if (!v.valid_until) v.valid_until = addDays(v.payment_date || today(), plan.duration_days)
      }
      return v
    }}
    fields={[
      { key: 'member_id', label: 'Member', required: true, ref: { table: 'members', pk: 'member_id', label: 'full_name' } },
      { key: 'plan_id', label: 'Plan', required: true, ref: { table: 'membership_plans', pk: 'plan_id', label: 'plan_name' } },
      { key: 'amount_paid', label: 'Amount', type: 'money', hint: 'Leave blank to charge the plan price.' },
      { key: 'payment_method', label: 'Method', type: 'select', required: true, options: ['cash', 'card', 'bank_transfer', 'online'], default: 'cash' },
      { key: 'payment_date', label: 'Paid on', type: 'date', default: today },
      { key: 'valid_until', label: 'Valid until', type: 'date', hint: 'Leave blank to use the plan duration.' },
      { key: 'recorded_by', label: 'Recorded by', ref: { table: 'personnel', pk: 'staff_id', label: 'full_name' } },
    ]} />
}
