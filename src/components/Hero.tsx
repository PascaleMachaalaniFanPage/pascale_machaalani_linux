import { images } from '../data/content'

export default function Hero() {
  return (
    <header id="top" className="relative min-h-screen flex items-center overflow-hidden pt-24 pb-12">
      <img
        src={images.hero}
        alt="باسكال مشعلاني"
        fetchPriority="high"
        className="absolute inset-0 w-full h-full object-cover object-[center_20%]"
      />
      <div className="absolute inset-0 bg-gradient-to-t from-ink via-ink/70 to-ink/30" />
      <div className="absolute inset-0 bg-gradient-to-l from-ink/85 via-ink/40 to-transparent" />

      <div className="relative z-10 container mx-auto px-6 max-w-6xl">
        <div className="max-w-2xl">
          <span className="badge inline-block px-5 py-1.5 rounded-full mb-8">✦ إصدار 2026 — ديبايان 13 تريكسي ✦</span>
          <div className="mb-4"><span className="float-rose text-7xl select-none">🌹</span></div>
          <h1 className="font-heading font-black leading-none mb-6" style={{ fontSize: 'clamp(3.5rem, 11vw, 8rem)' }}>
            باسكال <span className="gold-glow">لينكس</span>
          </h1>
          <p className="leading-relaxed mb-10 text-lg md:text-xl text-cream-dim">
            لم يكن لينكس يوماً بهذا الجمال — توزيعة حُرّة، مبنية بنفَس فنيّ عربي أصيل، مهداة إلى نجمة لبنان الخالدة{' '}
            <em className="text-gold-light not-italic font-bold">باسكال مشعلاني</em>. قوة ديبايان 13 بروح الفن، ولا قيود.
          </p>
          <div className="flex flex-col sm:flex-row gap-4">
            <a href="#download" className="btn-gold px-10 py-4 rounded-2xl text-lg flex items-center justify-center gap-2">
              <span>📥</span> تحميل ملف ISO
            </a>
            <a href="#install" className="btn-ghost px-10 py-4 rounded-2xl text-lg flex items-center justify-center gap-2">
              <span>⚡</span> البدء السريع
            </a>
          </div>
        </div>
      </div>
    </header>
  )
}
