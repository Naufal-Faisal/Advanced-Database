export const CURRENCY = '' // e.g. 'Rs' or '$'. Leave empty for plain numbers.

export const money = (n: number | string) =>
  `${CURRENCY ? CURRENCY + ' ' : ''}${Number(n).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`

export const toLocalInput = (iso?: string | null) => {
  if (!iso) return ''
  const d = new Date(iso)
  d.setMinutes(d.getMinutes() - d.getTimezoneOffset())
  return d.toISOString().slice(0, 16)
}
export const nowLocal = () => toLocalInput(new Date().toISOString())
export const today = () => nowLocal().slice(0, 10)
export const addDays = (s: string, n: number) => {
  const d = new Date(s + 'T12:00:00')
  d.setDate(d.getDate() + n)
  return d.toISOString().slice(0, 10)
}
