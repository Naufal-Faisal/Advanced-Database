import './globals.css'
import type { Metadata } from 'next'
import { Barlow, Barlow_Condensed } from 'next/font/google'

const body = Barlow({ subsets: ['latin'], weight: ['400', '500', '600'], variable: '--font-body' })
const display = Barlow_Condensed({ subsets: ['latin'], weight: ['600', '700'], variable: '--font-display' })

export const metadata: Metadata = { title: 'Rackhouse | Gym desk', description: 'Front-desk and back-office tools for a gym.' }

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${body.variable} ${display.variable}`}>
      <body>{children}</body>
    </html>
  )
}
