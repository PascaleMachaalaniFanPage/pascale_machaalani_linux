import type { ReactNode } from 'react'
import Reveal from './Reveal'

type Props = { eyebrow: string; children: ReactNode; sub?: string }

export default function SectionHead({ eyebrow, children, sub }: Props) {
  return (
    <Reveal className="text-center mb-16">
      <div className="ornament-line text-xs tracking-widest mb-5 text-gold-dim">
        <span>{eyebrow}</span>
      </div>
      <h2 className="font-heading font-black text-4xl md:text-6xl mb-4 leading-tight">{children}</h2>
      {sub && <p className="max-w-xl mx-auto text-lg text-cream-dim">{sub}</p>}
    </Reveal>
  )
}
