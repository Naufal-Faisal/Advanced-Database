'use client'
import Crud from '@/components/Crud'

export default function Page() {
  return <Crud table="workout_plans" pk="workout_plan_id" title="Workouts" noun="workout plan" plural="workout plans" orderBy="created_at" ascending={false}
    blurb="Routines and nutrition targets that trainers set for members."
    fields={[
      { key: 'member_id', label: 'Member', required: true, ref: { table: 'members', pk: 'member_id', label: 'full_name' } },
      { key: 'trainer_id', label: 'Trainer', ref: { table: 'personnel', pk: 'staff_id', label: 'full_name', filter: (r) => r.role === 'trainer' } },
      { key: 'title', label: 'Title', required: true },
      { key: 'daily_calorie_target', label: 'Daily calories', type: 'number' },
      { key: 'routine_details', label: 'Routine', type: 'textarea', hideInTable: true },
      { key: 'diet_notes', label: 'Diet notes', type: 'textarea', hideInTable: true },
      { key: 'created_at', label: 'Created', type: 'datetime', formHidden: true },
    ]} />
}
