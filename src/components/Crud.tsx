'use client'
import { useCallback, useEffect, useMemo, useState, type ReactNode } from 'react'
import { createClient } from '@/lib/supabase/client'
import { money, toLocalInput } from '@/lib/format'

type Row = Record<string, any>
export type Field = {
  key: string
  label: string
  type?: 'text' | 'email' | 'number' | 'money' | 'date' | 'datetime' | 'checkbox' | 'select' | 'textarea'
  options?: string[]
  ref?: { table: string; pk: string; label: string; filter?: (r: Row) => boolean }
  required?: boolean
  hideInTable?: boolean
  formHidden?: boolean
  default?: string | boolean | (() => string)
  hint?: string
}
type Props = {
  table: string; pk: string; title: string; blurb: string
  noun: string; plural: string
  fields: Field[]; orderBy: string; ascending?: boolean
  beforeSave?: (v: Row, refs: Record<string, Row[]>) => Row
  rowActions?: (row: Row, reload: () => void) => ReactNode
}

export default function Crud(p: Props) {
  const supabase = useMemo(() => createClient(), [])
  const [rows, setRows] = useState<Row[]>([])
  const [refs, setRefs] = useState<Record<string, Row[]>>({})
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [q, setQ] = useState('')
  const [modal, setModal] = useState<{ row: Row | null } | null>(null)
  const [values, setValues] = useState<Row>({})
  const [saving, setSaving] = useState(false)
  const [formError, setFormError] = useState('')

  const load = useCallback(async () => {
    setError('')
    const { data, error } = await supabase.from(p.table).select('*').order(p.orderBy, { ascending: p.ascending ?? true })
    if (error) setError(error.message)
    setRows(data ?? [])
    const tables = [...new Set(p.fields.filter((f) => f.ref).map((f) => f.ref!.table))]
    const out: Record<string, Row[]> = {}
    await Promise.all(tables.map(async (t) => { const r = await supabase.from(t).select('*'); out[t] = r.data ?? [] }))
    setRefs(out)
    setLoading(false)
  }, [supabase, p.table, p.orderBy, p.ascending, p.fields])

  useEffect(() => { load() }, [load])

  const refLabel = (f: Field, v: any) =>
    f.ref ? (refs[f.ref.table] ?? []).find((r) => r[f.ref!.pk] === v)?.[f.ref.label] ?? '—' : v

  function cell(f: Field, row: Row): ReactNode {
    const v = row[f.key]
    if (v === null || v === undefined || v === '') return <span className="muted">—</span>
    if (f.ref) return refLabel(f, v)
    if (f.type === 'checkbox') return v ? 'Yes' : 'No'
    if (f.type === 'select') return <span className={`tag tag-${v}`}>{String(v).replace(/_/g, ' ')}</span>
    if (f.type === 'money') return money(v)
    if (f.type === 'datetime') return new Date(v).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' })
    if (f.type === 'date') return new Date(v + 'T12:00:00').toLocaleDateString([], { dateStyle: 'medium' })
    return String(v)
  }

  const shown = useMemo(() => {
    const s = q.trim().toLowerCase()
    if (!s) return rows
    return rows.filter((r) => p.fields.map((f) => String(f.ref ? refLabel(f, r[f.key]) : r[f.key] ?? '')).join(' ').toLowerCase().includes(s))
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [rows, q, refs])

  function open(row: Row | null) {
    const v: Row = {}
    for (const f of p.fields) {
      if (f.formHidden) continue
      if (row) {
        v[f.key] = f.type === 'datetime' ? toLocalInput(row[f.key]) : row[f.key] ?? (f.type === 'checkbox' ? false : '')
      } else {
        const d = typeof f.default === 'function' ? f.default() : f.default
        v[f.key] = d ?? (f.type === 'checkbox' ? false : '')
      }
    }
    setValues(v); setFormError(''); setModal({ row })
  }

  async function save(e: React.FormEvent) {
    e.preventDefault()
    setSaving(true); setFormError('')
    let payload: Row = {}
    for (const f of p.fields) {
      if (f.formHidden) continue
      const v = values[f.key]
      if (f.type === 'checkbox') payload[f.key] = !!v
      else if (v === '' || v === undefined || v === null) payload[f.key] = null
      else if (f.type === 'number' || f.type === 'money') payload[f.key] = Number(v)
      else if (f.type === 'datetime') payload[f.key] = new Date(v).toISOString()
      else payload[f.key] = v
    }
    if (p.beforeSave) payload = p.beforeSave(payload, refs)
    const editing = modal!.row
    let res
    if (editing) res = await supabase.from(p.table).update(payload).eq(p.pk, editing[p.pk])
    else {
      // leave blanks out on insert so database defaults apply
      Object.keys(payload).forEach((k) => payload[k] === null && delete payload[k])
      res = await supabase.from(p.table).insert(payload)
    }
    setSaving(false)
    if (res.error) { setFormError(res.error.message); return }
    setModal(null); load()
  }

  async function remove(row: Row) {
    if (!window.confirm(`Delete this ${p.noun}? This cannot be undone.`)) return
    const { error } = await supabase.from(p.table).delete().eq(p.pk, row[p.pk])
    if (error) setError(error.message); else load()
  }

  const cols = p.fields.filter((f) => !f.hideInTable)

  return (
    <>
      <div className="head">
        <div><h1>{p.title}</h1><p>{p.blurb}</p></div>
        <div className="tools">
          <input className="search" type="search" aria-label={`Search ${p.plural}`} placeholder={`Search ${p.plural}`} value={q} onChange={(e) => setQ(e.target.value)} />
          <button className="btn" onClick={() => open(null)}>Add {p.noun}</button>
        </div>
      </div>
      {error && <div className="alert" role="alert">{error}</div>}
      <div className="wrap">
        {loading ? <div className="empty">Loading…</div> : shown.length === 0 ? (
          <div className="empty">{rows.length ? `No ${p.plural} match “${q}”.` : `No ${p.plural} yet. Add the first ${p.noun} to get started.`}</div>
        ) : (
          <table>
            <thead><tr>{cols.map((f) => <th key={f.key}>{f.label}</th>)}<th /></tr></thead>
            <tbody>
              {shown.map((r) => (
                <tr key={r[p.pk]}>
                  {cols.map((f) => <td key={f.key}>{cell(f, r)}</td>)}
                  <td className="act">
                    {p.rowActions?.(r, load)}
                    <button className="btn ghost small" onClick={() => open(r)}>Edit</button>
                    <button className="btn danger small" onClick={() => remove(r)}>Delete</button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>

      {modal && (
        <div className="overlay" onMouseDown={(e) => e.target === e.currentTarget && setModal(null)} onKeyDown={(e) => e.key === 'Escape' && setModal(null)}>
          <form className="modal" role="dialog" aria-modal="true" aria-label={modal.row ? `Edit ${p.noun}` : `Add ${p.noun}`} onSubmit={save}>
            <h2>{modal.row ? `Edit ${p.noun}` : `Add ${p.noun}`}</h2>
            {formError && <div className="alert" role="alert">{formError}</div>}
            <div className="grid">
              {p.fields.filter((f) => !f.formHidden).map((f, i) => {
                const id = `f_${f.key}`
                const set = (v: any) => setValues((s) => ({ ...s, [f.key]: v }))
                if (f.type === 'checkbox')
                  return <div className="check" key={f.key}><input id={id} type="checkbox" checked={!!values[f.key]} onChange={(e) => set(e.target.checked)} /><label htmlFor={id}>{f.label}</label></div>
                const common = { id, value: values[f.key] ?? '', required: f.required, autoFocus: i === 0 }
                let input: ReactNode
                if (f.ref) {
                  const list = (refs[f.ref.table] ?? []).filter(f.ref.filter ?? (() => true))
                  input = <select {...common} onChange={(e) => set(e.target.value)}><option value="">{f.required ? 'Select…' : 'None'}</option>{list.map((r) => <option key={r[f.ref!.pk]} value={r[f.ref!.pk]}>{r[f.ref!.label]}</option>)}</select>
                } else if (f.type === 'select')
                  input = <select {...common} onChange={(e) => set(e.target.value)}><option value="">{f.required ? 'Select…' : 'None'}</option>{f.options!.map((o) => <option key={o} value={o}>{o.replace(/_/g, ' ')}</option>)}</select>
                else if (f.type === 'textarea') input = <textarea {...common} onChange={(e) => set(e.target.value)} />
                else {
                  const t = f.type === 'money' || f.type === 'number' ? 'number' : f.type === 'datetime' ? 'datetime-local' : f.type ?? 'text'
                  input = <input {...common} type={t} step={f.type === 'money' ? '0.01' : undefined} min={f.type === 'money' || f.type === 'number' ? 0 : undefined} onChange={(e) => set(e.target.value)} />
                }
                return <div key={f.key} className={f.type === 'textarea' ? 'full' : ''}><label htmlFor={id}>{f.label}</label>{input}{f.hint && <div className="hint">{f.hint}</div>}</div>
              })}
            </div>
            <div className="foot">
              <button type="button" className="btn ghost" onClick={() => setModal(null)}>Cancel</button>
              <button className="btn" disabled={saving}>{saving ? 'Saving…' : 'Save changes'}</button>
            </div>
          </form>
        </div>
      )}
    </>
  )
}
