import { links } from '../data/content'

export default function Footer() {
  return (
    <footer className="relative z-10 py-20 bg-ink/95 border-t border-gold/10">
      <div className="container mx-auto px-6 text-center">
        <span className="text-5xl mb-6 block float-rose">🌹</span>
        <h2 className="font-heading font-black text-3xl mb-2 tracking-widest text-gold">باسكال لينكس</h2>
        <p className="text-xs tracking-widest mb-10 text-gold-dim">PASCALE LINUX PROJECT — 2026</p>
        <div className="flex justify-center gap-8 mb-12 text-3xl">
          <a href={links.github} target="_blank" rel="noopener noreferrer" title="GitHub" aria-label="GitHub"
             className="transition-transform hover:scale-125 duration-300">💻</a>
          <a href={links.docsAr} target="_blank" rel="noopener noreferrer" title="الوثائق العربية" aria-label="الوثائق العربية"
             className="transition-transform hover:scale-125 duration-300">📖</a>
        </div>
        <div className="fancy-hr max-w-sm mx-auto mb-8 opacity-40" />
        <p className="text-xs text-cream-dim/40">
          &copy; {new Date().getFullYear()} — صُنع بكل حب لجمهور الأرزة اللبنانية باسكال مشعلاني. مرخّص تحت GPLv2 — حرّ ومفتوح إلى الأبد.
        </p>
      </div>
    </footer>
  )
}
