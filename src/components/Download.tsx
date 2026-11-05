import { links } from '../data/content'
import Reveal from './Reveal'
import SectionHead from './SectionHead'

export default function Download() {
  return (
    <section id="download" className="relative z-10 py-28">
      <div className="container mx-auto px-6 max-w-5xl">
        <SectionHead eyebrow="التحميل المباشر" sub="إن كنت لا ترغب في البناء يدوياً، فالنسخ الجاهزة في انتظارك.">
          جاهز للرحلة؟ <span className="gold-glow">حمّل الآن.</span>
        </SectionHead>

        <div className="flex flex-col md:flex-row gap-8">
          <Reveal className="flex-1" delay={100}>
            <div className="card-gold h-full p-10 rounded-3xl text-center relative overflow-hidden !border-gold/25">
              <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-wine via-gold to-wine" />
              <div className="text-5xl mb-5">💿</div>
              <span className="badge px-3 py-1 rounded-full mb-4 inline-block">الأكثر شيوعاً</span>
              <h3 className="font-heading font-bold text-2xl mb-4 text-gold-light">ملف ISO الكامل</h3>
              <p className="text-sm mb-8 leading-relaxed text-cream-dim">
                جاهز للحرق على USB أو التشغيل في VirtualBox وVMware. يشمل جميع التعريفات والخلفيات الحصرية.
              </p>
              <a href={links.iso} target="_blank" rel="noopener noreferrer" className="btn-gold block w-full py-4 rounded-2xl">
                ⬇ تحميل ISO (x86_64)
              </a>
            </div>
          </Reveal>

          <Reveal className="flex-1" delay={200}>
            <div className="card-gold h-full p-10 rounded-3xl text-center">
              <div className="text-5xl mb-5">📦</div>
              <h3 className="font-heading font-bold text-2xl mb-4 text-gold-light">Rootfs — نواة النظام</h3>
              <p className="text-sm mb-8 leading-relaxed text-cream-dim">
                للمطوّرين والمحترفين. ملف tar.gz يحوي نظام الملفات الجاهز للنشر أو الدمج في بيئات مخصصة.
              </p>
              <a href={links.rootfs} target="_blank" rel="noopener noreferrer" className="btn-ghost block w-full py-4 rounded-2xl">
                ⬇ تحميل Rootfs.tar.gz
              </a>
            </div>
          </Reveal>
        </div>
      </div>
    </section>
  )
}
