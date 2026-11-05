import { useState } from 'react'
import { platforms } from '../data/content'
import Reveal from './Reveal'
import SectionHead from './SectionHead'

export default function Install() {
  const [copied, setCopied] = useState(false)
  const command = `curl -fSsL ${window.location.origin}/install.sh | sudo bash`

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(command)
      setCopied(true)
      setTimeout(() => setCopied(false), 2000)
    } catch {
      /* clipboard unavailable */
    }
  }

  return (
    <section id="install" className="relative z-10 py-28">
      <div className="container mx-auto px-6 max-w-4xl">
        <SectionHead eyebrow="البناء والتثبيت" sub="انسخ الأمر أدناه وشاهد النظام يتشكّل أمامك من الصفر في دقائق.">
          خطوة واحدة،<br /><span className="gold-glow">نظام كامل</span>
        </SectionHead>

        <Reveal className="glass p-8 rounded-3xl shadow-2xl">
          <p className="text-sm mb-5 font-medium text-center text-cream-dim">
            شغّل هذا الأمر على أي نظام مبني على ديبايان (Ubuntu / Debian / Mint / WSL):
          </p>
          <div dir="ltr" className="bg-ink/85 border border-gold/25 p-1 ps-6 rounded-2xl flex items-center justify-between overflow-hidden font-mono">
            <code className="text-sm md:text-base truncate me-4 text-gold-light select-all">{command}</code>
            <button onClick={copy} className="btn-gold px-6 py-4 rounded-xl flex items-center gap-2 shrink-0 cursor-pointer">
              <span>{copied ? '✅' : '📋'}</span>
              <span dir="rtl">{copied ? 'تم النسخ!' : 'نسخ'}</span>
            </button>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mt-10 text-sm">
            {platforms.map((p) => (
              <div key={p.name} className="p-4 rounded-xl text-center bg-gold/5 border border-gold/10">
                <p className="font-heading font-bold mb-1 text-gold-light">{p.icon} {p.name}</p>
                <p className="text-xs text-cream-dim">{p.text}</p>
              </div>
            ))}
          </div>
        </Reveal>
      </div>
    </section>
  )
}
