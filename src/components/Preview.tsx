import { images, previewPoints } from '../data/content'
import Reveal from './Reveal'

export default function Preview() {
  return (
    <section id="preview" className="relative z-10 py-28">
      <div className="container mx-auto px-6 max-w-6xl">
        <div className="flex flex-col lg:flex-row items-center gap-16">
          <Reveal className="lg:w-1/2 w-full">
            <div className="relative overflow-hidden rounded-3xl border border-gold/20 group">
              <img
                src={images.preview}
                alt="باسكال مشعلاني — معاينة باسكال لينكس"
                loading="lazy"
                className="w-full h-auto block transition-transform duration-700 group-hover:scale-105"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-black/70 via-transparent to-transparent flex items-end p-8">
                <span className="badge px-3 py-1 rounded-full">معاينة — إصدار 2026</span>
              </div>
              <div className="absolute top-3 left-3 w-8 h-8 border-t-2 border-l-2 border-gold" />
              <div className="absolute bottom-3 right-3 w-8 h-8 border-b-2 border-r-2 border-gold" />
            </div>
          </Reveal>

          <Reveal className="lg:w-1/2" delay={200}>
            <div className="ornament-line text-xs tracking-widest mb-5 text-gold-dim"><span>تجربة الاستخدام</span></div>
            <h2 className="font-heading font-black text-4xl md:text-5xl leading-tight mb-8">
              واجهة تعكس<br /><span className="gold-glow">روحك الفنية</span>
            </h2>
            <ul className="space-y-5">
              {previewPoints.map((p) => (
                <li key={p.title} className="flex items-start gap-4">
                  <span className="mt-1 text-xl text-gold">◆</span>
                  <div>
                    <strong className="font-heading text-gold-light">{p.title}</strong>
                    <p className="mt-1 text-sm text-cream-dim">{p.text}</p>
                  </div>
                </li>
              ))}
            </ul>
          </Reveal>
        </div>
      </div>
    </section>
  )
}
