import { useEffect, useState } from 'react'

type Petal = { id: number; left: number; duration: number; size: number }

/** Occasionally drops a rose petal; skipped for reduced-motion users. */
export default function Petals() {
  const [petals, setPetals] = useState<Petal[]>([])

  useEffect(() => {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
    let id = 0
    const timer = setInterval(() => {
      const petal = { id: id++, left: Math.random() * 100, duration: 8 + Math.random() * 8, size: 0.8 + Math.random() * 0.8 }
      setPetals((p) => [...p.slice(-8), petal])
      setTimeout(() => setPetals((p) => p.filter((x) => x.id !== petal.id)), petal.duration * 1000)
    }, 3500)
    return () => clearInterval(timer)
  }, [])

  return (
    <div aria-hidden="true">
      {petals.map((p) => (
        <span
          key={p.id}
          className="petal"
          style={{ left: `${p.left}vw`, animationDuration: `${p.duration}s`, fontSize: `${p.size}rem` }}
        >
          🌸
        </span>
      ))}
    </div>
  )
}
