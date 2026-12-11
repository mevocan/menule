<!--
  Vitrin (key `vitrin`). The display case: warm off-white ground, white cards, a large photo on the
  right of each item. Opens with the first item photo as a cover. Sticky pill tabs for categories.
  See .claude/design/themes.md.
-->
<script setup lang="ts">
import type { PublicMenu } from '~/types/menu'

const props = defineProps<{ menu: PublicMenu, preview?: boolean }>()

useHead({
  link: [{ rel: 'stylesheet', href: 'https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400..800&display=swap' }],
})

const categories = computed(() => props.menu.categories)
const { anchor, active, go } = useMenuNav(() => categories.value, { offset: 64, enabled: !props.preview })

/** The first item photo in menu order opens the page. No photo, no cover. */
const cover = computed(() => {
  for (const c of categories.value) {
    const item = c.items.find(i => i.image_url)
    if (item) return item.image_url
  }
  return null
})

const strip = ref<HTMLElement | null>(null)
watch(active, (id) => {
  const tab = strip.value?.querySelector<HTMLElement>(`[data-cat="${id}"]`)
  if (!strip.value || !tab) return
  strip.value.scrollTo({ left: tab.offsetLeft - (strip.value.clientWidth - tab.offsetWidth) / 2, behavior: 'smooth' })
})
</script>

<template>
  <div class="vitrin" :class="{ 'is-preview': preview, 'has-cover': cover }">
    <div v-if="cover" class="cover" aria-hidden="true">
      <img :src="cover" alt="">
    </div>

    <header class="head">
      <img v-if="menu.logo_url" :src="menu.logo_url" alt="" class="logo">
      <h1 class="name" :class="{ 'has-logo': menu.logo_url }">
        {{ menu.name }}
      </h1>
    </header>

    <nav v-if="categories.length > 1" class="tabs" aria-label="Kategoriler">
      <ul ref="strip" class="tabs-strip">
        <li v-for="c in categories" :key="c.id">
          <a
            :href="`#${anchor(c.id)}`"
            class="tab"
            :data-cat="c.id"
            :aria-current="active === c.id ? 'true' : undefined"
            @click.prevent="go(c.id)"
          >{{ c.name }}</a>
        </li>
      </ul>
    </nav>

    <component :is="preview ? 'div' : 'main'" class="list">
      <p v-if="!categories.length" class="empty">
        Menü hazırlanıyor.
      </p>
      <section v-for="c in categories" :key="c.id" class="cat" :aria-labelledby="anchor(c.id)">
        <h2 :id="anchor(c.id)" class="cat-name" tabindex="-1">
          {{ c.name }}
        </h2>
        <ul class="items">
          <li v-for="item in c.items" :key="item.id" class="card" :class="{ 'has-photo': item.image_url }">
            <div class="body">
              <p class="item-name">
                {{ item.name }}
              </p>
              <p v-if="item.description" class="desc">
                {{ item.description }}
              </p>
              <AllergenItemInfo :item="item" />
              <p v-if="item.price !== null" class="price">
                {{ formatPrice(item.price) }}
              </p>
            </div>
            <img v-if="item.image_url" :src="item.image_url" alt="" class="photo" loading="lazy">
          </li>
        </ul>
      </section>
    </component>
    <AllergenNote :menu="menu" />
  </div>
</template>

<style scoped>
.vitrin {
  --zemin: #F6F4F0;
  --kart: #FFFFFF;
  --murekkep: #1E1B18;
  --soluk: #675F57;
  --kiremit: #B4441C;
  --cizgi: #E7E2DA;

  min-height: 100dvh;
  padding-bottom: 48px;
  background: var(--zemin);
  color: var(--murekkep);
  font-family: "Plus Jakarta Sans", system-ui, sans-serif;
  font-size: 1rem;
  line-height: 1.5;
  font-variant-numeric: lining-nums;
}

.vitrin :focus-visible {
  outline: 2px solid var(--kiremit);
  outline-offset: 3px;
}

.cover {
  height: 220px;
  overflow: hidden;
  background: var(--cizgi);
}

.cover img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

/* With a cover, the name sits on a white card that overlaps the photo's lower edge. */
.head {
  position: relative;
  max-width: 600px;
  margin: 0 auto;
  padding: 36px 20px 20px;
  text-align: center;
}

.has-cover .head {
  margin: -40px 16px 0;
  padding: 22px 20px 20px;
  border-radius: 20px;
  background: var(--kart);
  box-shadow: 0 10px 30px -12px rgb(30 27 24 / 0.25);
}

@media (min-width: 640px) {
  .has-cover .head {
    margin-inline: auto;
  }
}

.logo {
  display: block;
  max-width: min(200px, 60%);
  max-height: 72px;
  margin: 0 auto 10px;
  object-fit: contain;
}

.name {
  font-size: 1.875rem;
  line-height: 1.15;
  font-weight: 800;
  letter-spacing: -0.02em;
  text-wrap: balance;
  overflow-wrap: anywhere;
}

.name.has-logo {
  font-size: 1.375rem;
  font-weight: 700;
}

.tabs {
  position: sticky;
  top: 0;
  z-index: 2;
  margin-top: 16px;
  background: var(--zemin);
}

.tabs-strip {
  display: flex;
  gap: 8px;
  max-width: 600px;
  margin: 0 auto;
  padding: 10px 16px;
  overflow-x: auto;
  scrollbar-width: none;
  list-style: none;
}

.tabs-strip::-webkit-scrollbar {
  display: none;
}

.tab {
  display: flex;
  align-items: center;
  min-height: 44px;
  padding: 0 18px;
  border: 1px solid var(--cizgi);
  border-radius: 999px;
  background: var(--kart);
  color: var(--murekkep);
  font-size: 0.9375rem;
  font-weight: 600;
  white-space: nowrap;
  text-decoration: none;
}

.tab[aria-current="true"] {
  border-color: var(--murekkep);
  background: var(--murekkep);
  color: var(--kart);
}

.list {
  display: block;
  max-width: 600px;
  margin: 0 auto;
  padding: 0 16px;
}

.empty {
  padding: 32px 0;
  color: var(--soluk);
  text-align: center;
}

.cat {
  padding-top: 24px;
}

.cat-name {
  scroll-margin-top: 76px;
  margin: 0 4px 12px;
  font-size: 1.375rem;
  line-height: 1.2;
  font-weight: 800;
  letter-spacing: -0.01em;
  overflow-wrap: anywhere;
}

.cat-name:focus {
  outline: none;
}

.items {
  display: grid;
  gap: 12px;
  list-style: none;
}

.card {
  display: flex;
  gap: 14px;
  align-items: flex-start;
  min-height: 72px;
  padding: 16px;
  border-radius: 16px;
  background: var(--kart);
  box-shadow: 0 1px 2px rgb(30 27 24 / 0.06), 0 0 0 1px var(--cizgi);
}

.card.has-photo {
  padding: 12px 12px 12px 16px;
}

.body {
  flex: 1 1 auto;
  min-width: 0;
  padding-top: 2px;
}

.item-name {
  font-size: 1.0625rem;
  line-height: 1.3;
  font-weight: 700;
  overflow-wrap: anywhere;
}

.desc {
  display: -webkit-box;
  margin-top: 4px;
  overflow: hidden;
  color: var(--soluk);
  font-size: 0.9375rem;
  line-height: 1.45;
  overflow-wrap: anywhere;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
}

.price {
  margin-top: 8px;
  color: var(--kiremit);
  font-size: 1.0625rem;
  font-weight: 800;
  font-variant-numeric: lining-nums tabular-nums;
}

.photo {
  flex: none;
  width: 116px;
  height: 116px;
  border-radius: 12px;
  object-fit: cover;
  background: var(--cizgi);
}

@media (min-width: 480px) {
  .photo {
    width: 136px;
    height: 136px;
  }
}
</style>
