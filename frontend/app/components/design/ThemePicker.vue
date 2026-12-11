<!--
  The owner's own menu in one phone frame. The phone stays put; arrows, the ← → keys or a swipe slide
  the menu inside it from one theme to the next. Browsing saves nothing: "Bu temayı kullan" does.
  An empty menu is previewed with a short sample menu.
-->
<script setup lang="ts">
import type { PublicMenu, ThemeKey } from '~/types/menu'

const store = useRestaurantStore()
const menu = useMenuStore()
const { show } = useToast()

/** The preview canvas: a 390px-wide phone, scaled down to fit. */
const PHONE_W = 390
const PHONE_H = 760
const MAX_W = 320
/** Room for an arrow button on each side of the phone. */
const ARROWS = 2 * 60

const restaurant = computed(() => store.restaurant)

const ownMenu = computed<PublicMenu>(() => ({
  name: restaurant.value?.name ?? '',
  slug: restaurant.value?.slug ?? '',
  theme: restaurant.value?.theme ?? null,
  logo_url: restaurant.value?.logo_url ?? null,
  categories: menu.categories
    .filter(c => c.items.length)
    .map(c => ({
      id: c.id,
      name: c.name,
      items: c.items.map(i => ({ id: i.id, name: i.name, description: i.description, price: i.price, image_url: i.image_url })),
    })),
}))
const isSample = computed(() => !ownMenu.value.categories.length)
const previewMenu = computed(() => isSample.value ? sampleMenu(ownMenu.value.name, ownMenu.value.logo_url) : ownMenu.value)

const current = computed(() => themeInfo(restaurant.value?.theme).key)

// What the phone shows. Starts on the saved theme.
const index = ref(Math.max(0, THEMES.findIndex(t => t.key === current.value)))
const shown = computed(() => THEMES[index.value]!)

function go(to: number) {
  index.value = Math.min(THEMES.length - 1, Math.max(0, to))
}

function onKey(event: KeyboardEvent) {
  if (event.key === 'ArrowLeft') go(index.value - 1)
  else if (event.key === 'ArrowRight') go(index.value + 1)
  else return
  event.preventDefault()
}

// Swipe: horizontal moves of 40px or more, clearly more sideways than up or down (that's scrolling the menu).
let startX = 0
let startY = 0
function onTouchStart(event: TouchEvent) {
  startX = event.touches[0]!.clientX
  startY = event.touches[0]!.clientY
}
function onTouchEnd(event: TouchEvent) {
  const dx = event.changedTouches[0]!.clientX - startX
  const dy = event.changedTouches[0]!.clientY - startY
  if (Math.abs(dx) >= 40 && Math.abs(dx) > Math.abs(dy) * 1.5) go(index.value + (dx < 0 ? 1 : -1))
}

const saving = ref(false)
const error = ref('')

async function use(key: ThemeKey) {
  if (saving.value || key === current.value) return
  error.value = ''
  saving.value = true
  try {
    await store.update({ theme: key })
    show(`${themeInfo(key).name} teması seçildi`)
  }
  catch (e) {
    error.value = toFormErrors(e).message || 'Tema kaydedilemedi. Tekrar deneyin.'
  }
  finally {
    saving.value = false
  }
}

// The phone takes what's left after the arrows, up to MAX_W.
const row = ref<HTMLElement | null>(null)
const frameW = ref(280)
let observer: ResizeObserver | undefined
onMounted(() => {
  observer = new ResizeObserver(([entry]) => {
    frameW.value = Math.floor(Math.min(MAX_W, entry!.contentRect.width - ARROWS))
  })
  if (row.value) observer.observe(row.value)
})
onBeforeUnmount(() => observer?.disconnect())

// The frame has a 5px border on each side; the phone fills what is inside it.
const scale = computed(() => (frameW.value - 10) / PHONE_W)
const frameH = computed(() => Math.round(PHONE_H * scale.value))
</script>

<template>
  <section aria-labelledby="theme-title">
    <h2 id="theme-title" class="font-condensed text-h2">
      Tema
    </h2>
    <p class="measure mt-1 text-graphite-2">
      Müşterileriniz menünüzü telefonda böyle görür. Oklarla ya da telefonu yana kaydırarak temalara bakın, beğendiğinizi seçin.
    </p>
    <p v-if="isSample" class="measure mt-3 text-small">
      <span class="font-semibold">Bu bir örnek menü.</span>
      Menünüze ürün ekleyince önizlemede kendi menünüzü görürsünüz.
    </p>

    <FormBanner v-if="error" class="mt-4" :message="error" />

    <!-- Large screens: phone centred in the column, the name, description and button beside it. -->
    <div class="mt-6 flex flex-col items-center xl:flex-row xl:justify-center xl:gap-10">
      <div
        ref="row"
        class="flex w-full max-w-[480px] items-center justify-center gap-3 xl:w-[480px] xl:shrink-0"
        role="group"
        aria-roledescription="tema gezgini"
        aria-label="Temalar"
        tabindex="0"
        @keydown="onKey"
      >
        <button
          type="button"
          class="grid size-12 shrink-0 place-items-center rounded-full border border-rule bg-paper text-h2 hover:border-line-strong disabled:opacity-30"
          aria-label="Önceki tema"
          :disabled="index === 0"
          @click="go(index - 1)"
        >
          <span aria-hidden="true">‹</span>
        </button>

        <div
          class="relative shrink-0 overflow-hidden rounded-[24px] border-[5px] border-graphite shadow-pop"
          :style="{ width: `${frameW}px`, height: `${frameH + 10}px`, background: shown.ground }"
          @touchstart.passive="onTouchStart"
          @touchend.passive="onTouchEnd"
        >
          <div class="track flex h-full" :style="{ transform: `translateX(-${index * 100}%)` }">
            <div
              v-for="(theme, i) in THEMES"
              :key="theme.key"
              class="h-full w-full shrink-0 overflow-hidden"
              :style="{ background: theme.ground }"
              :aria-hidden="i !== index"
            >
              <div class="origin-top-left" :style="{ width: `${PHONE_W}px`, height: `${PHONE_H}px`, transform: `scale(${scale})` }">
                <!-- The menu scrolls inside the phone; sideways swipes change the theme. -->
                <div class="h-full overflow-y-auto overscroll-contain [scrollbar-width:thin]">
                  <div inert>
                    <MenuTheme :menu="previewMenu" :theme="theme.key" preview />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <button
          type="button"
          class="grid size-12 shrink-0 place-items-center rounded-full border border-rule bg-paper text-h2 hover:border-line-strong disabled:opacity-30"
          aria-label="Sonraki tema"
          :disabled="index === THEMES.length - 1"
          @click="go(index + 1)"
        >
          <span aria-hidden="true">›</span>
        </button>
      </div>

      <div class="mt-5 w-full max-w-[480px] text-center xl:mt-0 xl:w-[300px] xl:text-left">
        <div class="flex justify-center gap-2 xl:-ml-1.5 xl:justify-start" role="group" aria-label="Tema seç">
          <button
            v-for="(theme, i) in THEMES"
            :key="theme.key"
            type="button"
            class="grid size-6 place-items-center"
            :aria-label="theme.name"
            :aria-current="i === index ? 'true' : undefined"
            @click="go(i)"
          >
            <span class="block size-2.5 rounded-full" :class="i === index ? 'bg-ink' : 'bg-rule'" />
          </button>
        </div>

        <p class="mt-3 flex items-baseline justify-center gap-2 xl:justify-start" aria-live="polite">
          <span class="text-item font-semibold">{{ shown.name }}</span>
          <span class="text-small text-graphite-2">{{ index + 1 }}/{{ THEMES.length }}</span>
          <span v-if="shown.key === current" class="text-small font-semibold text-ink">Seçili</span>
        </p>
        <p class="mx-auto mt-1 max-w-[360px] text-small text-graphite-2 xl:mx-0">
          {{ shown.description }}
        </p>

        <button
          v-if="shown.key !== current"
          type="button"
          class="btn-primary mt-4"
          :disabled="saving"
          @click="use(shown.key)"
        >
          {{ saving ? 'Kaydediliyor…' : 'Bu temayı kullan' }}
        </button>
        <p v-else class="mt-4 text-small text-graphite-2">
          Menünüz şu an bu temayla görünüyor.
        </p>
      </div>
    </div>
  </section>
</template>

<style scoped>
.track {
  transition: transform 300ms ease;
}

@media (prefers-reduced-motion: reduce) {
  .track {
    transition: none;
  }
}
</style>
