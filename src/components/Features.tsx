import { features } from '../data/content'
import Reveal from './Reveal'
import SectionHead from './SectionHead'

export default function Features() {
  return (
    <section id="features" className="relative z-10 py-28">
      <div className="container mx-auto px-6 max-w-6xl">
        <SectionHead eyebrow="مزايا النظام" sub="كل تفصيل في باسكال لينكس فكّرنا فيه مليّاً — من نواة الكيرنل إلى لون الخط.">
          صُنع بمعايير<br /><span className="gold-glow">لا تُساوَم</span>
        </SectionHead>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {features.map((f, i) => (
            <Reveal key={f.title} delay={(i % 3) * 100}>
              <div className="card-gold h-full p-10 rounded-3xl text-center relative overflow-hidden">
                <span className="absolute top-0 end-3 font-heading font-black text-7xl text-gold/10 select-none pointer-events-none">
                  {String(i + 1).padStart(2, '0')}
                </span>
                <div className="text-5xl mb-5">{f.icon}</div>
                <h3 className="font-heading font-bold text-2xl mb-3 text-gold-light">{f.title}</h3>
                <p className="text-cream-dim leading-relaxed">{f.text}</p>
              </div>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  )
}
