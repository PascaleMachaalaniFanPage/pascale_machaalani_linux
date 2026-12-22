const IMG = 'https://www.pascalemachaalanifans.com/images'

export const images = {
  hero: `${IMG}/pascale_machaalani_new_look_4.webp`,
  preview: `${IMG}/pascale_machaalani_new_look_3.webp`,
}

export const links = {
  github: 'https://github.com/mi4874270/pascale_machaalani_linux',
  docsAr: 'https://github.com/mi4874270/pascale_machaalani_linux/blob/main/README.ar.md',
  iso: 'https://drive.usercontent.google.com/download?id=1tXb0qjGCd4YKl1khUSuOothXJHAdhpWP&export=download',
  rootfs: 'https://drive.usercontent.google.com/download?id=1uUURlVQ6AjgaqJRgC5TRgX0u8b4j9Q0g&export=download',
}

export const navLinks = [
  { href: '#features', label: 'المميزات' },
  { href: '#preview', label: 'الاستعراض' },
  { href: '#install', label: 'البناء' },
  { href: '#download', label: 'التحميل' },
  { href: '#faq', label: 'أسئلة' },
]

export const marquee = [
  'باسكال مشعلاني', 'DEBIAN 13 TRIXIE', 'GNOME 48', '14 خلفية حصرية',
  'مفتوح المصدر GPLv2', 'دعم عربي كامل', 'NO SNAP',
]

export const features = [
  { icon: '🏛️', title: 'أساس من صخر', text: 'مبنيّ على ديبايان 13 "تريكسي" مع كيرنل 6.12 وGNOME 48. استقرار لا يهتزّ وأداء لا يُضاهى.' },
  { icon: '🖼️', title: 'هوية بصرية فريدة', text: '14 خلفية حصرية بدقة 4K تُوثّق مسيرة باسكال من 2019 إلى 2026. شاشتك — لوحة فنّية.' },
  { icon: '🔓', title: 'حرية بلا سقف', text: 'لا Snap، لا خوادم مغلقة. مئة بالمئة مفتوح المصدر تحت رخصة GPLv2. حريتك الرقمية ليست للبيع.' },
  { icon: '🌙', title: 'الوضع الداكن العميق', text: 'Dark Mode حقيقي مُحكَم من الجذور — مريح للعين، أنيق في كل لحظة استخدام.' },
  { icon: '🌐', title: 'روح عربية أصيلة', text: 'دعم كامل للغة العربية مع خطوط Cairo وTajawal والكتابة من اليمين إلى اليسار — مثبّتة من اليوم الأول.' },
  { icon: '⚡', title: 'بناء بضغطة واحدة', text: 'سكريبت موحّد يُنجز كل شيء — من تثبيت الأدوات إلى توليد ملف ISO — دون تعقيد.' },
]

export const previewPoints = [
  { title: 'GNOME 48 مخصّص بالكامل', text: 'كل شيء موحّد، من الخطوط إلى الأيقونات، ليعكس ذوقاً رفيعاً.' },
  { title: 'دعم كامل للعربية', text: 'خطوط Ubuntu Arabic وNoto وArabeyes مُثبَّتة مسبقاً مع RTL نظيف.' },
  { title: 'Dark Mode عميق', text: 'ليس مجرد تغيير ألوان — بل تجربة بصرية متماسكة من أعماق النظام.' },
  { title: 'تطبيقات منتقاة بعناية', text: 'Firefox ESR حقيقي، LibreOffice، VLC، Rhythmbox — ولا شيء زائد.' },
]

export const platforms = [
  { icon: '🪟', name: 'Windows WSL2', text: 'يعمل بسلاسة عبر طبقة WSL2' },
  { icon: '🍎', name: 'macOS Docker', text: 'بناء النسخة عبر Docker بسهولة' },
  { icon: '🤖', name: 'Android Termux', text: 'دعم البناء عبر Termux Proot' },
]

export const faqs = [
  { q: 'ما قصة باسكال لينكس؟', a: 'مشروع فنّي تقنيّ يجمع بين عالمَين — قوة لينكس المفتوح وجمال مسيرة الفنانة باسكال مشعلاني. الهدف توفير بيئة عمل عربية متميزة تُحتفى بها بدلاً من أن تُتجاهل.' },
  { q: 'هل هو مجاني إلى الأبد؟', a: 'نعم، تماماً. مُرخَّص تحت GPLv2 ومفتوح المصدر إلى الأبد. لا خطط مدفوعة، لا تتبّع، لا قيود — كما ينبغي لكل برنامج حرّ.' },
  { q: 'هل يعمل داخل ويندوز؟', a: 'بكل سهولة — سواء عبر WSL2 أو برامج الآلات الافتراضية مثل VirtualBox وVMware. تجربة اللينكس الحقيقية دون مغادرة ويندوز.' },
  { q: 'من الفريق خلف المشروع؟', a: 'بناه فريق "مشروع باسكال لينكس" عام 2026 باستخدام أدوات live-build الرسمية من ديبايان، مع اهتمام خاص بتجربة المستخدم العربي.' },
  { q: 'ما متطلبات البناء الأدنى؟', a: 'نظام مبني على ديبايان، مساحة فارغة لا تقل عن 30 جيجابايت، ذاكرة عشوائية 2GB (يُفضَّل 4GB)، اتصال بالإنترنت، وصلاحيات Root.' },
]
