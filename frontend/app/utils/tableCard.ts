import type { ThemeKey } from '~/types/menu'

/**
 * Printable table cards: an A6 portrait card (105 × 148 mm) with the restaurant's name or logo,
 * a short line and the menu QR code. Drawn on a canvas in the browser at 300 dpi.
 */
export const CARD_W = 1240
export const CARD_H = 1748
export const CARD_DPI = 300

export type CardTemplateKey = 'tema' | 'gece' | 'beyaz' | 'renkli'
export type CardHeadline = 'okutun' | 'menu'

export interface CardLook {
  ground: string
  ink: string
  muted: string
  /** The short rule under the name. */
  accent: string
  /** QR modules. Always dark: they sit on the light plate. */
  qrInk: string
  /** The light square behind the QR code. */
  plate: string
  /** Dark grounds put the logo on a light plate, so a dark logo doesn't vanish. */
  darkGround: boolean
  nameFont: string
  nameWeight: number
  nameItalic?: boolean
  bodyFont: string
  bodyWeight: number
  /** Thin frame inset from the edge. */
  frame?: boolean
  /** A strip across the top and bottom edge in the theme's signature colour. */
  band?: string
}

export interface CardTemplate {
  key: CardTemplateKey
  name: string
  description: string
}

export const CARD_TEMPLATES: CardTemplate[] = [
  { key: 'tema', name: 'Menünüzle uyumlu', description: 'Seçtiğiniz menü temasının renkleri ve yazısı.' },
  { key: 'gece', name: 'Gece', description: 'Siyah zemin, beyaz yazı. Koyu akrilik standlara yakışır.' },
  { key: 'beyaz', name: 'Beyaz', description: 'Beyaz zemin, ince çerçeve, büyük harflerle yazı.' },
  { key: 'renkli', name: 'Renkli', description: 'Seçtiğiniz renk zemin, el yazısı gibi restoran adı.' },
]

export const CARD_SWATCHES = [
  { key: 'kum', name: 'Kum', color: '#E6C9A3' },
  { key: 'pembe', name: 'Pembe', color: '#F06AA8' },
  { key: 'nane', name: 'Nane', color: '#BFE3CF' },
  { key: 'gok', name: 'Gök', color: '#BCD7F0' },
] as const

export type CardSwatchKey = typeof CARD_SWATCHES[number]['key']

/** Google Fonts families the cards draw with (latin-ext comes with each). */
export const CARD_FONT_CSS = 'https://fonts.googleapis.com/css2?family=Montserrat:wght@500..800&family=Playfair+Display:ital,wght@1,700&family=Alegreya:wght@600..800&family=Big+Shoulders:opsz,wght@10..72,700..900&family=Jost:wght@400..500&family=Plus+Jakarta+Sans:wght@600..800&family=Bricolage+Grotesque:opsz,wght@12..96,600..800&display=swap'

const THEME_LOOKS: Record<ThemeKey, CardLook> = {
  klasik: { ground: '#F8FAFD', ink: '#2343A0', muted: '#4A5878', accent: '#2343A0', qrInk: '#1A2A52', plate: '#FFFFFF', darkGround: false, nameFont: 'Alegreya', nameWeight: 800, bodyFont: 'Alegreya', bodyWeight: 700, band: '#2343A0' },
  modern: { ground: '#CFE6A1', ink: '#13311C', muted: '#3E5C35', accent: '#13311C', qrInk: '#13311C', plate: '#FFFFFF', darkGround: false, nameFont: 'Big Shoulders', nameWeight: 900, bodyFont: 'Big Shoulders', bodyWeight: 800, band: '#13311C' },
  sade: { ground: '#0F2B31', ink: '#EEF2EC', muted: '#A9BDB9', accent: '#EEF2EC', qrInk: '#0F2B31', plate: '#EEF2EC', darkGround: true, nameFont: 'Jost', nameWeight: 400, bodyFont: 'Jost', bodyWeight: 500 },
  vitrin: { ground: '#F6F4F0', ink: '#1E1B18', muted: '#675F57', accent: '#B4441C', qrInk: '#1E1B18', plate: '#FFFFFF', darkGround: false, nameFont: 'Plus Jakarta Sans', nameWeight: 800, bodyFont: 'Plus Jakarta Sans', bodyWeight: 700, band: '#B4441C' },
  ocak: { ground: '#15110E', ink: '#F4EDE4', muted: '#B5A797', accent: '#F28C28', qrInk: '#15110E', plate: '#FFFFFF', darkGround: true, nameFont: 'Bricolage Grotesque', nameWeight: 800, bodyFont: 'Bricolage Grotesque', bodyWeight: 700, band: '#F28C28' },
}

export function cardLook(template: CardTemplateKey, theme: ThemeKey, swatch: CardSwatchKey): CardLook {
  switch (template) {
    case 'gece':
      return { ground: '#121212', ink: '#FFFFFF', muted: '#A8A8A8', accent: '#FFFFFF', qrInk: '#121212', plate: '#FFFFFF', darkGround: true, nameFont: 'Montserrat', nameWeight: 800, bodyFont: 'Montserrat', bodyWeight: 700 }
    case 'beyaz':
      return { ground: '#FFFFFF', ink: '#151515', muted: '#666666', accent: '#151515', qrInk: '#151515', plate: '#FFFFFF', darkGround: false, nameFont: 'Montserrat', nameWeight: 800, bodyFont: 'Montserrat', bodyWeight: 600, frame: true }
    case 'renkli':
      return { ground: CARD_SWATCHES.find(s => s.key === swatch)!.color, ink: '#1E1B18', muted: '#3D3732', accent: '#1E1B18', qrInk: '#1E1B18', plate: '#FFFFFF', darkGround: false, nameFont: 'Playfair Display', nameWeight: 700, nameItalic: true, bodyFont: 'Montserrat', bodyWeight: 700 }
    default:
      return THEME_LOOKS[theme]
  }
}

/** Every family/weight a look draws with, for `document.fonts.load` before drawing. */
export function cardFontSpecs(look: CardLook): string[] {
  return [
    `${look.nameItalic ? 'italic ' : ''}${look.nameWeight} 64px "${look.nameFont}"`,
    `${look.bodyWeight} 64px "${look.bodyFont}"`,
  ]
}

export interface CardContent {
  name: string
  headline: CardHeadline
  /** The menu address, shown small at the foot when the headline already says "scan". */
  url: string
  logo: CanvasImageSource & { width: number, height: number } | null
  qr: CanvasImageSource
}

function font(size: number, weight: number, family: string, italic = false) {
  return `${italic ? 'italic ' : ''}${weight} ${size}px "${family}", sans-serif`
}

/** Largest size (down to `min`) at which `text` wraps into at most `maxLines` lines of `maxW`. */
function fit(ctx: CanvasRenderingContext2D, text: string, maxW: number, max: number, min: number, maxLines: number, f: (size: number) => string) {
  const words = text.split(/\s+/).filter(Boolean)
  for (let size = max; ; size -= 2) {
    ctx.font = f(size)
    const lines: string[] = []
    let line = ''
    for (const w of words) {
      const next = line ? `${line} ${w}` : w
      if (ctx.measureText(next).width <= maxW || !line) line = next
      else {
        lines.push(line)
        line = w
      }
    }
    if (line) lines.push(line)
    const fits = lines.length <= maxLines && lines.every(l => ctx.measureText(l).width <= maxW)
    if (fits || size <= min) return { size, lines: fits ? lines : lines.slice(0, maxLines) }
  }
}

/** Letter-spaced text, centred on `cx`. `ctx.letterSpacing` isn't everywhere yet, so glyph by glyph. */
function spaced(ctx: CanvasRenderingContext2D, text: string, cx: number, y: number, spacing: number) {
  const chars = [...text]
  const widths = chars.map(c => ctx.measureText(c).width)
  const total = widths.reduce((a, b) => a + b, 0) + spacing * (chars.length - 1)
  let x = cx - total / 2
  ctx.textAlign = 'left'
  chars.forEach((c, i) => {
    ctx.fillText(c, x, y)
    x += widths[i]! + spacing
  })
  ctx.textAlign = 'center'
}

function roundRect(ctx: CanvasRenderingContext2D, x: number, y: number, w: number, h: number, r: number) {
  ctx.beginPath()
  ctx.roundRect(x, y, w, h, r)
}

/** Draws the whole card at CARD_W × CARD_H on `ctx`. Fonts must already be loaded. */
export function drawCard(ctx: CanvasRenderingContext2D, look: CardLook, c: CardContent) {
  const W = CARD_W
  const H = CARD_H
  const pad = 120
  const innerW = W - pad * 2
  const cx = W / 2

  ctx.save()
  ctx.fillStyle = look.ground
  ctx.fillRect(0, 0, W, H)
  if (look.frame) {
    ctx.strokeStyle = look.ink
    ctx.lineWidth = 5
    roundRect(ctx, 56, 56, W - 112, H - 112, 28)
    ctx.stroke()
  }
  if (look.band) {
    ctx.fillStyle = look.band
    ctx.fillRect(0, 0, W, 36)
    ctx.fillRect(0, H - 36, W, 36)
  }
  ctx.textAlign = 'center'
  ctx.textBaseline = 'alphabetic'

  // Measure every block first, then centre the stack vertically.
  const logoBox = { w: innerW * 0.6, h: 230 }
  let logoW = 0
  let logoH = 0
  if (c.logo) {
    const k = Math.min(logoBox.w / c.logo.width, logoBox.h / c.logo.height)
    logoW = c.logo.width * k
    logoH = c.logo.height * k
  }
  const logoPlatePad = look.darkGround && c.logo ? 32 : 0

  const nameFont = (s: number) => font(s, look.nameWeight, look.nameFont, look.nameItalic)
  const name = c.logo
    ? fit(ctx, c.name, innerW, 64, 40, 2, nameFont)
    : fit(ctx, c.name, innerW, 150, 56, 2, nameFont)
  const nameLH = name.size * 1.12

  const headFont = (s: number) => font(s, look.bodyWeight, look.bodyFont)
  const headLines = c.headline === 'menu' ? ['MENÜ'] : ['Menümüz için', 'QR kodu okutunuz']
  const headSize = c.headline === 'menu' ? 150 : 70
  const headLH = headSize * 1.18

  let plate = 700
  const footSize = 34
  const foot = c.headline === 'menu' ? 'Telefonunuzun kamerasıyla okutun' : c.url.replace(/^https?:\/\//, '')

  const gaps = { afterLogo: 48, afterName: 40, rule: 8, afterRule: 64, afterHead: 64, afterPlate: 56 }
  let total
    = (c.logo ? logoH + logoPlatePad * 2 + gaps.afterLogo : 0)
      + name.lines.length * nameLH + gaps.afterName + gaps.rule + gaps.afterRule
      + headLines.length * headLH + gaps.afterHead
      + plate + gaps.afterPlate + footSize

  // A logo with a long two-line name can run out of room: the QR plate gives way first, down to 540.
  const overflow = total - (H - pad * 2)
  if (overflow > 0) {
    const shrink = Math.min(overflow, plate - 540)
    plate -= shrink
    total -= shrink
  }
  const qrSize = Math.round(plate * 0.886)

  let y = Math.max(pad, (H - total) / 2)

  if (c.logo) {
    if (logoPlatePad) {
      ctx.fillStyle = look.plate
      roundRect(ctx, cx - logoW / 2 - logoPlatePad, y, logoW + logoPlatePad * 2, logoH + logoPlatePad * 2, 28)
      ctx.fill()
    }
    ctx.drawImage(c.logo, cx - logoW / 2, y + logoPlatePad, logoW, logoH)
    y += logoH + logoPlatePad * 2 + gaps.afterLogo
  }

  ctx.fillStyle = look.ink
  ctx.font = nameFont(name.size)
  for (const line of name.lines) {
    y += nameLH
    ctx.fillText(line, cx, y - nameLH * 0.22)
  }
  y += gaps.afterName

  ctx.fillStyle = look.accent
  ctx.fillRect(cx - 50, y, 100, gaps.rule)
  y += gaps.rule + gaps.afterRule

  ctx.fillStyle = look.ink
  ctx.font = headFont(headSize)
  for (const line of headLines) {
    y += headLH
    if (c.headline === 'menu') spaced(ctx, line, cx, y - headLH * 0.18, 28)
    else ctx.fillText(line, cx, y - headLH * 0.2)
  }
  y += gaps.afterHead

  ctx.fillStyle = look.plate
  roundRect(ctx, cx - plate / 2, y, plate, plate, 40)
  ctx.fill()
  if (!look.darkGround && look.plate.toUpperCase() === look.ground.toUpperCase()) {
    ctx.strokeStyle = look.ink
    ctx.lineWidth = 4
    ctx.stroke()
  }
  ctx.drawImage(c.qr, cx - qrSize / 2, y + (plate - qrSize) / 2, qrSize, qrSize)
  y += plate + gaps.afterPlate

  ctx.fillStyle = look.muted
  ctx.font = font(footSize, 500, look.bodyFont)
  ctx.fillText(fit(ctx, foot, innerW, footSize, 24, 1, s => font(s, 500, look.bodyFont)).lines[0] ?? '', cx, y + footSize * 0.8)
  ctx.restore()
}

// PNG has no notion of print size unless a pHYs chunk says so. Without it, printers assume 72 or 96 dpi.
const CRC_TABLE = Array.from({ length: 256 }, (_, n) => {
  let c = n
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1
  return c >>> 0
})

function crc32(bytes: Uint8Array) {
  let c = 0xFFFFFFFF
  for (const b of bytes) c = CRC_TABLE[(c ^ b) & 0xFF]! ^ (c >>> 8)
  return (c ^ 0xFFFFFFFF) >>> 0
}

/** Inserts a pHYs chunk (pixels per metre) right after IHDR, so the PNG prints at A6. */
export async function withDpi(png: Blob, dpi: number): Promise<Blob> {
  const src = new Uint8Array(await png.arrayBuffer())
  const ppm = Math.round(dpi / 0.0254)
  const chunk = new Uint8Array(21)
  const view = new DataView(chunk.buffer)
  view.setUint32(0, 9)
  chunk.set([0x70, 0x48, 0x59, 0x73], 4) // "pHYs"
  view.setUint32(8, ppm)
  view.setUint32(12, ppm)
  chunk[16] = 1 // unit: metre
  view.setUint32(17, crc32(chunk.subarray(4, 17)))
  const ihdrEnd = 8 + 25 // signature + IHDR (4 length + 4 type + 13 data + 4 crc)
  const out = new Uint8Array(src.length + chunk.length)
  out.set(src.subarray(0, ihdrEnd), 0)
  out.set(chunk, ihdrEnd)
  out.set(src.subarray(ihdrEnd), ihdrEnd + chunk.length)
  return new Blob([out], { type: 'image/png' })
}
