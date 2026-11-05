import { useEffect, useState } from 'react'
import { navLinks } from '../data/content'

export default function Nav() {
  const [scrolled, setScrolled] = useState(false)
  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 40)
    onScroll()
    window.addEventListener('scroll', onScroll, { passive: true })
    return () => window.removeEventListener('scroll', onScroll)
  }, [])

  return (
    <nav
      className={`fixed top-0 w-full z-50 px-6 py-4 transition-all duration-500 ${
        scrolled ? 'bg-ink/90 backdrop-blur-xl border-b border-gold/10' : 'bg-transparent'
      }`}
    >
      <div className="max-w-7xl mx-auto flex justify-between items-center">
        <a href="#top" className="flex items-center gap-3">
          <span className="text-2xl">🌹</span>
          <span className="text-xl font-extrabold tracking-widest font-heading text-gold">باسكال لينكس</span>
        </a>
        <div className="hidden md:flex gap-8 text-sm font-medium text-cream-dim">
          {navLinks.map((l) => (
            <a key={l.href} href={l.href} className="hover:text-gold-light transition-colors">
              {l.label}
            </a>
          ))}
        </div>
        <a href="#download" className="btn-gold px-6 py-2 rounded-full text-sm">حمّل الآن</a>
      </div>
    </nav>
  )
}
