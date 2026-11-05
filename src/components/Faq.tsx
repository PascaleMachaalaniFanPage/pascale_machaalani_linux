import { useState } from 'react'
import { faqs } from '../data/content'
import Reveal from './Reveal'
import SectionHead from './SectionHead'

export default function Faq() {
  const [open, setOpen] = useState<number | null>(null)
  return (
    <section id="faq" className="relative z-10 py-28">
      <div className="container mx-auto px-6 max-w-3xl">
        <SectionHead eyebrow="أسئلة وأجوبة">
          كلّ ما يدور<br /><span className="gold-glow">في ذهنك</span>
        </SectionHead>
        <Reveal className="space-y-3">
          {faqs.map((f, i) => {
            const isOpen = open === i
            return (
              <div key={f.q} className={`faq-item card-gold rounded-2xl overflow-hidden !transform-none ${isOpen ? 'open' : ''}`}>
                <h3>
                  <button
                    aria-expanded={isOpen}
                    aria-controls={`faq-${i}`}
                    onClick={() => setOpen(isOpen ? null : i)}
                    className="w-full flex justify-between items-center text-start p-6 font-heading font-bold text-lg cursor-pointer"
                  >
                    <span>{f.q}</span>
                    <span className="faq-arrow ms-4 text-gold" aria-hidden="true">▾</span>
                  </button>
                </h3>
                <div id={`faq-${i}`} className="faq-body" role="region">
                  <div>
                    <p className="text-sm px-6 pb-5 leading-relaxed text-cream-dim">{f.a}</p>
                  </div>
                </div>
              </div>
            )
          })}
        </Reveal>
      </div>
    </section>
  )
}
