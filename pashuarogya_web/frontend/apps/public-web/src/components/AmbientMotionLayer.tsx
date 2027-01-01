import { useEffect, useRef, useState } from 'react'
import type { AmbientScene } from '../data/publicMediaData'

interface Particle {
  x: number
  y: number
  radius: number
  speedY: number
  speedX: number
  alpha: number
  warm: boolean
}

export function AmbientMotesCanvas({ isPlaying = true }: { isPlaying?: boolean }) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null)

  useEffect(() => {
    const canvas = canvasRef.current
    if (!canvas) return
    const ctx = canvas.getContext('2d')
    if (!ctx) return

    const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    if (prefersReduced || !isPlaying) {
      ctx.clearRect(0, 0, canvas.width, canvas.height)
      return
    }

    let rafId = 0
    const particles: Particle[] = []
    const count = 22

    function syncSize() {
      if (!canvas) return
      const rect = canvas.getBoundingClientRect()
      const dpr = Math.min(window.devicePixelRatio || 1, 2)
      canvas.width = Math.max(1, Math.floor(rect.width * dpr))
      canvas.height = Math.max(1, Math.floor(rect.height * dpr))
      ctx?.setTransform(dpr, 0, 0, dpr, 0, 0)
    }

    syncSize()
    window.addEventListener('resize', syncSize)

    const width = canvas.getBoundingClientRect().width || 1200
    const height = canvas.getBoundingClientRect().height || 520

    for (let i = 0; i < count; i += 1) {
      particles.push({
        x: Math.random() * width,
        y: Math.random() * height,
        radius: 1.4 + Math.random() * 2.4,
        speedY: 0.14 + Math.random() * 0.24,
        speedX: (Math.random() - 0.5) * 0.16,
        alpha: 0.14 + Math.random() * 0.28,
        warm: i % 3 === 0,
      })
    }

    function drawFrame() {
      if (!canvas || !ctx) return
      const rect = canvas.getBoundingClientRect()
      const w = rect.width || 1200
      const h = rect.height || 520
      ctx.clearRect(0, 0, w, h)

      for (const p of particles) {
        p.y -= p.speedY
        p.x += p.speedX
        if (p.y < -12) {
          p.y = h + 10
          p.x = Math.random() * w
        }
        if (p.x < -12) p.x = w + 10
        if (p.x > w + 12) p.x = -10

        ctx.beginPath()
        ctx.arc(p.x, p.y, p.radius, 0, Math.PI * 2)
        ctx.fillStyle = p.warm
          ? `rgba(253, 230, 138, ${p.alpha})`
          : `rgba(134, 239, 172, ${p.alpha})`
        ctx.fill()
      }

      rafId = window.requestAnimationFrame(drawFrame)
    }

    rafId = window.requestAnimationFrame(drawFrame)

    return () => {
      window.cancelAnimationFrame(rafId)
      window.removeEventListener('resize', syncSize)
    }
  }, [isPlaying])

  return (
    <canvas
      ref={canvasRef}
      className="pa-ambient-motes-canvas"
      aria-hidden="true"
    />
  )
}

export interface SplitMotionReelWindowProps {
  scenes: readonly AmbientScene[]
  ariaLabel: string
}

const CLIP_DURATION_MS = 5600

export function SplitMotionReelWindow({
  scenes,
  ariaLabel,
}: SplitMotionReelWindowProps) {
  const [activeIndex, setActiveIndex] = useState(0)
  const [isPaused, setIsPaused] = useState(false)

  const total = scenes.length
  const safeIndex = activeIndex % Math.max(1, total)
  const currentScene = scenes[safeIndex]

  useEffect(() => {
    if (isPaused || total <= 1) return

    const timer = window.setInterval(() => {
      setActiveIndex((prev) => (prev + 1) % total)
    }, CLIP_DURATION_MS)

    return () => window.clearInterval(timer)
  }, [isPaused, total])

  return (
    <div
      className={`pa-reel-window ${isPaused ? 'is-paused' : ''}`}
      aria-label={ariaLabel}
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
    >
      {scenes.map((scene, idx) => {
        const active = idx === safeIndex
        return (
          <div
            key={scene.id}
            className={`pa-reel-slide ${active ? 'is-active' : ''}`}
            aria-hidden={!active}
          >
            <img
              src={scene.imageUrl}
              alt={scene.alt}
              className={`pa-reel-img motion-${scene.motion}`}
              style={
                scene.objectPosition
                  ? { objectPosition: scene.objectPosition }
                  : undefined
              }
            />
          </div>
        )
      })}

      <div className="pa-reel-window-scrim" aria-hidden="true" />

      <div className="pa-reel-window-footer">
        <span className="pa-reel-window-caption">{currentScene.title}</span>

        <div className="pa-reel-window-dots" role="tablist" aria-label="Reel scenes">
          {scenes.map((scene, idx) => {
            const isActive = idx === safeIndex
            const isDone = idx < safeIndex
            return (
              <button
                key={scene.id}
                type="button"
                role="tab"
                aria-selected={isActive}
                aria-label={`View ${scene.title}`}
                className={`pa-reel-dot-btn ${isActive ? 'is-active' : ''} ${
                  isDone ? 'is-done' : ''
                }`}
                onClick={() => setActiveIndex(idx)}
              >
                <span
                  key={isActive ? `dot-${safeIndex}` : `dot-idle-${idx}`}
                  className="pa-reel-dot-fill"
                />
              </button>
            )
          })}
        </div>
      </div>
    </div>
  )
}
