import type { CSSProperties, ReactNode } from 'react'
import { useReveal } from '../hooks/useReveal'

type Props = { children: ReactNode; className?: string; delay?: number }

export default function Reveal({ children, className = '', delay = 0 }: Props) {
  const ref = useReveal<HTMLDivElement>()
  const style: CSSProperties = delay ? { transitionDelay: `${delay}ms` } : {}
  return (
    <div ref={ref} style={style} className={`reveal ${className}`}>
      {children}
    </div>
  )
}
