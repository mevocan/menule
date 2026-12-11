<!--
  Landing page worked example: a paper menu photo on one side, the menu Menüle makes from it
  on the other, live in a phone frame with a theme switch. Data: utils/demoMenu.ts.
-->
<script setup lang="ts">
import type { ThemeKey } from '~/types/menu'

/** Same canvas as the theme picker: a 390px-wide phone, scaled into the frame. */
const PHONE_W = 390
const PHONE_H = 760
const FRAME_W = 300
const scale = (FRAME_W - 10) / PHONE_W

const theme = ref<ThemeKey>('klasik')
const ground = computed(() => themeInfo(theme.value).ground)

const itemCount = DEMO_MENU.categories.reduce((n, c) => n + c.items.length, 0)
const categoryCount = DEMO_MENU.categories.length
</script>

<template>
  <section id="ornek" aria-labelledby="ornek-title" class="scroll-mt-4 py-16 lg:py-24">
    <div class="mx-auto max-w-6xl px-4 md:px-8">
      <h2 id="ornek-title" class="font-condensed text-h1">
        Bir örnek: Usta Kebap
      </h2>
      <p class="measure mt-2 text-graphite-2">
        Soldaki kâğıt menünün fotoğrafı yüklendi. Sağdaki menü ondan oluştu; müşteri QR kodu okutunca bunu görür.
      </p>

      <div class="mt-10 grid items-center gap-8 lg:grid-cols-[minmax(0,5fr)_auto_minmax(0,6fr)] lg:gap-6">
        <figure>
          <div class="relative mx-auto w-full max-w-[400px]">
            <img
              :src="DEMO_MENU_PHOTO"
              width="960"
              height="1201"
              alt="Restoran masasında Usta Kebap'ın kâğıt menüsü; bir el telefonla menünün fotoğrafını çekiyor."
              loading="lazy"
              class="w-full rounded-sheet border border-rule shadow-pop"
            >
            <!-- The generated scene is atmosphere; this inset is the real menu the example was read from. -->
            <a
              :href="DEMO_MENU_SCAN"
              target="_blank"
              rel="noopener"
              class="absolute -right-3 -bottom-5 block w-[34%] rounded-sheet bg-paper p-1.5 shadow-pop ring-1 ring-rule hover:ring-ink md:-right-6"
            >
              <img
                :src="DEMO_MENU_SCAN"
                width="1131"
                height="1600"
                alt="Okunan fotoğraf: Usta Kebap'ın kâğıt menüsü, fiyatlarıyla. Büyük hâlini yeni sekmede açar."
                loading="lazy"
                class="w-full rounded-[2px]"
              >
              <span class="mt-1 block text-center text-[0.75rem] font-semibold leading-tight text-graphite">Okunan fotoğraf</span>
            </a>
          </div>
          <figcaption class="mt-8 text-center text-small text-graphite-2">
            <span class="font-semibold text-graphite">1.</span> Menünün fotoğrafı çekilir
          </figcaption>
        </figure>

        <div class="flex flex-col items-center gap-2 text-center" aria-hidden="true">
          <span class="text-h1 leading-none text-ink lg:hidden">↓</span>
          <span class="hidden text-h1 leading-none text-ink lg:block">→</span>
        </div>
        <p class="sr-only">
          Menüle fotoğraftan {{ categoryCount }} kategori ve {{ itemCount }} ürünü fiyatlarıyla okudu.
        </p>

        <div class="flex flex-col items-center">
          <p class="mb-4 text-center text-small text-graphite-2" aria-hidden="true">
            <span class="font-semibold text-graphite">{{ categoryCount }} kategori, {{ itemCount }} ürün</span> fiyatlarıyla okundu
          </p>

          <div
            class="overflow-hidden rounded-[22px] border-[5px] border-graphite shadow-pop"
            :style="{ width: `${FRAME_W}px`, height: `${Math.round(PHONE_H * scale) + 10}px`, background: ground }"
          >
            <div class="origin-top-left" :style="{ width: `${PHONE_W}px`, height: `${PHONE_H}px`, transform: `scale(${scale})` }">
              <div class="h-full overflow-y-auto overscroll-contain [scrollbar-width:none]">
                <div inert aria-hidden="true">
                  <MenuTheme :menu="DEMO_MENU" :theme="theme" preview />
                </div>
              </div>
            </div>
          </div>

          <div role="group" aria-label="Tema" class="mt-5 inline-flex rounded-control border border-rule p-1">
            <button
              v-for="t in THEMES"
              :key="t.key"
              type="button"
              class="h-9 rounded-[6px] px-4 text-small font-semibold"
              :class="theme === t.key ? 'bg-graphite text-paper' : 'text-graphite-2 hover:text-graphite'"
              :aria-pressed="theme === t.key"
              @click="theme = t.key"
            >
              {{ t.name }}
            </button>
          </div>
          <p class="mt-3 text-center text-small text-graphite-2">
            <span class="font-semibold text-graphite">2.</span> Müşterinin telefonunda, seçtiğiniz temayla
          </p>
        </div>
      </div>

      <details class="mt-10 text-small text-graphite-2">
        <summary class="cursor-pointer">
          Ürün fotoğrafları: Wikimedia Commons
        </summary>
        <ul class="mt-2 space-y-1">
          <li v-for="c in DEMO_PHOTO_CREDITS" :key="c.item">
            {{ c.item }}: <a :href="c.url" class="underline" target="_blank" rel="noopener">{{ c.author }}</a>, {{ c.license }}
          </li>
        </ul>
      </details>
    </div>
  </section>
</template>
