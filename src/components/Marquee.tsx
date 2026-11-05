import { marquee } from '../data/content'

export default function Marquee() {
  const items = [...marquee, ...marquee]
  return (
    <div className="overflow-hidden py-4 relative z-10 bg-gold/5 border-y border-gold/10" aria-hidden="true">
      <div className="marquee-track">
        {items.map((t, i) => (
          <span
            key={i}
            className={`text-sm tracking-widest px-10 ${i % 2 === 0 ? 'font-semibold text-gold' : 'text-cream-dim'}`}
          >
            ✦ {t}
          </span>
        ))}
      </div>
    </div>
  )
}
