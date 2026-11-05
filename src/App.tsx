import Download from './components/Download'
import Faq from './components/Faq'
import Features from './components/Features'
import Footer from './components/Footer'
import Hero from './components/Hero'
import Install from './components/Install'
import Marquee from './components/Marquee'
import Nav from './components/Nav'
import Petals from './components/Petals'
import Preview from './components/Preview'
import StarField from './components/StarField'

const Divider = () => <hr className="fancy-hr mx-auto max-w-3xl opacity-50" />

export default function App() {
  return (
    <>
      <StarField />
      <Petals />
      <Nav />
      <Hero />
      <Marquee />
      <Features />
      <Divider />
      <Preview />
      <Divider />
      <Install />
      <Divider />
      <Download />
      <Divider />
      <Faq />
      <Footer />
    </>
  )
}
