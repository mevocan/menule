<!--
  Printable table card: A6 portrait (105 × 148 mm) with the name or logo, a short line and the menu QR code.
  Four templates previewed side by side with the owner's own name; the chosen one downloads as a 300 dpi PNG.
  Drawn entirely in the browser (utils/tableCard.ts). Only offered once the menu is published: the address is fixed then.
-->
<script setup lang="ts">
import type QRCodeStyling from 'qr-code-styling'
import type { CardHeadline, CardLook, CardSwatchKey, CardTemplateKey } from '~/utils/tableCard'
import type { QrStyle } from '~/utils/qrStyles'

const store = useRestaurantStore()
const { apiBase } = useRuntimeConfig().public
const restaurant = computed(() => store.restaurant)
const published = computed(() => !!restaurant.value?.published_at)
const hasLogo = computed(() => !!restaurant.value?.logo_url)
const theme = computed(() => themeInfo(restaurant.value?.theme).key)

const origin = ref(useSiteOrigin())
const url = computed(() => restaurant.value ? `${origin.value}/qr/${restaurant.value.slug}` : '')

const selected = ref<CardTemplateKey>('tema')
const headline = ref<CardHeadline>('okutun')
const swatch = ref<CardSwatchKey>('kum')
const withLogo = ref(hasLogo.value)

const looks = computed(() => Object.fromEntries(
  CARD_TEMPLATES.map(t => [t.key, cardLook(t.key, theme.value, swatch.value)]),
) as Record<CardTemplateKey, CardLook>)

let Lib: typeof QRCodeStyling | null = null
const ready = ref(false)
const failed = ref(false)
const canvases = ref<Partial<Record<CardTemplateKey, HTMLCanvasElement>>>({})

function loadStylesheet(href: string) {
  return new Promise<void>((resolve, reject) => {
    if (document.querySelector(`link[href="${href}"]`)) return resolve()
    const link = Object.assign(document.createElement('link'), { rel: 'stylesheet', href })
    link.onload = () => resolve()
    link.onerror = () => reject(new Error('font css'))
    document.head.append(link)
  })
}

onMounted(async () => {
  if (!useRuntimeConfig().public.siteUrl) origin.value = window.location.origin
  try {
    const [lib] = await Promise.all([import('qr-code-styling'), loadStylesheet(CARD_FONT_CSS)])
    Lib = lib.default
    // Load every face with Turkish letters, so latin-ext is in before the first draw.
    const specs = new Set(CARD_TEMPLATES.flatMap(t => THEMES.map(th => cardLook(t.key, th.key, 'kum'))).flatMap(cardFontSpecs))
    await Promise.all([...specs].map(s => document.fonts.load(s, 'MENÜ Menümüz için ÇçĞğİıÖöŞşÜü')))
    ready.value = true
  }
  catch {
    failed.value = true
  }
})

// The logo comes through the API (same CORS as everything else), so the canvas stays exportable.
const logo = shallowRef<ImageBitmap | null>(null)
const logoState = ref<'idle' | 'loading' | 'error'>('idle')
async function loadLogo() {
  logoState.value = 'loading'
  try {
    const blob = await $fetch<Blob>('/api/restaurant/logo', { baseURL: apiBase, credentials: 'include', responseType: 'blob' })
    logo.value = await createImageBitmap(blob)
    logoState.value = 'idle'
  }
  catch {
    logoState.value = 'error'
    withLogo.value = false
  }
}
watch(withLogo, (on) => {
  if (on && !logo.value) loadLogo()
}, { immediate: true })
watch(() => restaurant.value?.logo_url, (now) => {
  logo.value = null
  withLogo.value = !!now
  if (now) loadLogo()
})

/** One QR image per ink and plate colour, rounded modules, small quiet zone (the plate adds the rest). */
const qrCache = new Map<string, Promise<ImageBitmap>>()
function qrImage(look: CardLook) {
  const key = `${url.value}|${look.qrInk}|${look.plate}`
  if (!qrCache.has(key)) {
    const style: QrStyle = {
      key: 'siyah', name: '', description: '',
      dots: look.qrInk, corners: look.qrInk, background: look.plate,
      dotType: 'rounded', cornerSquareType: 'extra-rounded', cornerDotType: 'dot',
    }
    const size = 640
    const qr = new Lib!({ ...qrOptions(url.value, style, size, null, 'canvas'), margin: Math.round(size * 0.05) })
    qrCache.set(key, qr.getRawData('png').then(data => createImageBitmap(data as Blob)))
  }
  return qrCache.get(key)!
}

async function draw(key: CardTemplateKey, canvas: HTMLCanvasElement) {
  const look = looks.value[key]
  const ctx = canvas.getContext('2d')!
  drawCard(ctx, look, {
    name: restaurant.value?.name ?? '',
    headline: headline.value,
    url: url.value,
    logo: withLogo.value ? logo.value : null,
    qr: await qrImage(look),
  })
}

watchEffect(() => {
  if (!ready.value || !published.value || !url.value) return
  if (withLogo.value && !logo.value) return // wait for the logo instead of flashing a card without it
  // Touch everything a card depends on, so any change redraws all four.
  void [headline.value, looks.value, restaurant.value?.name]
  for (const t of CARD_TEMPLATES) {
    const canvas = canvases.value[t.key]
    if (canvas) draw(t.key, canvas)
  }
})

const downloading = ref(false)
const downloadError = ref('')
async function download() {
  const canvas = canvases.value[selected.value]
  if (!canvas) return
  downloading.value = true
  downloadError.value = ''
  try {
    await draw(selected.value, canvas)
    const png = await new Promise<Blob>((resolve, reject) => canvas.toBlob(b => (b ? resolve(b) : reject(new Error('png'))), 'image/png'))
    const href = URL.createObjectURL(await withDpi(png, CARD_DPI))
    const a = Object.assign(document.createElement('a'), { href, download: `${restaurant.value?.slug ?? 'menu'}-masa-karti.png` })
    a.click()
    setTimeout(() => URL.revokeObjectURL(href), 1000)
  }
  catch {
    downloadError.value = 'Masa kartı indirilemedi. Tekrar deneyin.'
  }
  finally {
    downloading.value = false
  }
}

const waiting = computed(() => !ready.value || (withLogo.value && logoState.value === 'loading'))
</script>

<template>
  <section v-if="restaurant && published" aria-labelledby="card-title">
    <h2 id="card-title" class="font-condensed text-h2">
      Masa kartı
    </h2>
    <p class="measure mt-2 text-graphite-2">
      Masalara koyacağınız, basılmaya hazır kart: adınız ya da logonuz, kısa bir yazı ve QR kodu. A6 boyutunda (10,5 × 14,8 cm), akrilik masa standlarına uyar.
    </p>

    <FormBanner v-if="failed" class="mt-4" message="Masa kartı hazırlanamadı. Sayfayı yenileyip tekrar deneyin." />

    <fieldset class="mt-6 min-w-0">
      <legend class="label">
        Şablon
      </legend>
      <div class="grid grid-cols-2 gap-4 sm:grid-cols-4">
        <label v-for="t in CARD_TEMPLATES" :key="t.key" class="group block cursor-pointer">
          <input
            v-model="selected"
            type="radio"
            name="card-template"
            class="peer sr-only"
            :value="t.key"
            :aria-describedby="`card-${t.key}-desc`"
          >
          <span
            class="relative block overflow-hidden rounded-control border-2 peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-ink"
            :class="selected === t.key ? 'border-ink' : 'border-rule group-hover:border-line-strong'"
            :style="{ aspectRatio: `${CARD_W} / ${CARD_H}`, background: looks[t.key].ground }"
          >
            <canvas
              :ref="el => { if (el) canvases[t.key] = el as HTMLCanvasElement }"
              :width="CARD_W"
              :height="CARD_H"
              class="block size-full"
              aria-hidden="true"
            />
            <span v-if="waiting" class="absolute inset-0 grid place-items-center text-small" :style="{ background: looks[t.key].ground, color: looks[t.key].muted }">
              Hazırlanıyor…
            </span>
          </span>
          <span class="mt-2 block text-small" :class="selected === t.key ? 'font-semibold text-graphite' : 'text-graphite-2'">{{ t.name }}</span>
          <span :id="`card-${t.key}-desc`" class="sr-only">{{ t.description }}</span>
        </label>
      </div>
    </fieldset>
    <p class="mt-2 text-small text-graphite-2">
      {{ CARD_TEMPLATES.find(t => t.key === selected)!.description }}
    </p>

    <div class="mt-6 grid gap-6 sm:grid-cols-2">
      <fieldset>
        <legend class="label">
          Yazı
        </legend>
        <label class="flex min-h-11 cursor-pointer items-center gap-3">
          <input v-model="headline" type="radio" name="card-headline" value="okutun" class="size-5 accent-ink">
          <span>Menümüz için QR kodu okutunuz</span>
        </label>
        <label class="flex min-h-11 cursor-pointer items-center gap-3">
          <input v-model="headline" type="radio" name="card-headline" value="menu" class="size-5 accent-ink">
          <span>MENÜ</span>
        </label>
      </fieldset>

      <div>
        <fieldset v-if="selected === 'renkli'">
          <legend class="label">
            Renk
          </legend>
          <div class="flex gap-3">
            <label v-for="s in CARD_SWATCHES" :key="s.key" class="flex cursor-pointer flex-col items-center gap-1">
              <input v-model="swatch" type="radio" name="card-swatch" :value="s.key" class="peer sr-only">
              <span
                class="size-10 rounded-full border-2 peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-ink"
                :class="swatch === s.key ? 'border-ink' : 'border-rule'"
                :style="{ background: s.color }"
              />
              <span class="text-small" :class="swatch === s.key ? 'font-semibold' : 'text-graphite-2'">{{ s.name }}</span>
            </label>
          </div>
        </fieldset>

        <div :class="selected === 'renkli' && 'mt-4'">
          <label v-if="hasLogo" class="flex min-h-11 cursor-pointer items-center gap-3">
            <input v-model="withLogo" type="checkbox" class="size-5 shrink-0 accent-ink" :disabled="logoState === 'loading'">
            <span class="font-semibold">Logoyu göster</span>
          </label>
          <p v-else class="measure text-small text-graphite-2">
            Kartta logonuz da görünsün isterseniz restoran bilgilerinden logo yükleyin.
          </p>
          <p v-if="logoState === 'error'" class="mt-1 text-small text-redpen" role="alert">
            Logo yüklenemedi. Tekrar deneyin.
          </p>
        </div>
      </div>
    </div>

    <button type="button" class="btn-primary mt-6" :disabled="waiting || failed || downloading" @click="download">
      {{ downloading ? 'Hazırlanıyor…' : 'Masa kartını indir (PNG)' }}
    </button>
    <FieldError v-if="downloadError" id="card-download-error" :message="downloadError" />
    <p class="measure mt-4 text-small text-graphite-2">
      Dosya 300 dpi, A6 ölçüsünde basılır. Matbaaya ya da fotokopiciye "A6, ölçeklemeden" diye verin. Bastırmadan önce telefonunuzla okutup menünün açıldığını deneyin.
    </p>
  </section>
</template>
