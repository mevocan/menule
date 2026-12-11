<!--
  Ocak (key `ocak`). The grill at night: charcoal ground, ember-orange prices. An item with a photo
  becomes a full-width tile with its name and price set on the photo; an item without one is a plain row.
  Sticky underlined tabs for categories. See .claude/design/themes.md.
-->
<script setup lang="ts">
import type { PublicMenu } from '~/types/menu'

const props = defineProps<{ menu: PublicMenu, preview?: boolean }>()

useHead({
  link: [{ rel: 'stylesheet', href: 'https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,400..800&display=swap' }],
})

const categories = computed(() => props.menu.categories)
const { anchor, active, go } = useMenuNav(() => categories.value, { offset: 56, enabled: !props.preview })

const strip = ref<HTMLElement | null>(null)
watch(active, (id) => {
  const tab = strip.value?.querySelector<HTMLElement>(`[data-cat="${id}"]`)
  if (!strip.value || !tab) return
  strip.value.scrollTo({ left: tab.offsetLeft - (strip.value.clientWidth - tab.offsetWidth) / 2, behavior: 'smooth' })
})
</script>

<template>
  <div class="ocak" :class="{ 'is-preview': preview }">
    <header class="head">
      <img v-if="menu.logo_url" :src="menu.logo_url" alt="" class="logo">
      <h1 class="name" :class="{ 'has-logo': menu.logo_url }">
        {{ menu.name }}
      </h1>
      <span class="ember" aria-hidden="true" />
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
          <li v-for="item in c.items" :key="item.id" class="item" :class="item.image_url ? 'tile' : 'row'">
            <template v-if="item.image_url">
              <div class="shot">
                <img :src="item.image_url" alt="" loading="lazy">
                <div class="caption">
                  <p class="item-name">
                    {{ item.name }}
                  </p>
                  <p v-if="item.price !== null" class="price">
                    {{ formatPrice(item.price) }}
                  </p>
                </div>
              </div>
              <p v-if="item.description" class="desc">
                {{ item.description }}
              </p>
              <AllergenItemInfo :item="item" />
            </template>
            <template v-else>
              <p class="line">
                <span class="item-name">{{ item.name }}</span>
                <span v-if="item.price !== null" class="price">{{ formatPrice(item.price) }}</span>
              </p>
              <p v-if="item.description" class="desc">
                {{ item.description }}
              </p>
              <AllergenItemInfo :item="item" />
            </template>
          </li>
        </ul>
      </section>
    </component>
    <AllergenNote :menu="menu" />
  </div>
</template>

<style scoped>
.ocak {
  --kor: #15110E;
  --kul: #221B16;
  --sut: #F4EDE4;
  --is: #B5A797;
  --ates: #F28C28;
  --cizgi: #3A2F27;

  min-height: 100dvh;
  padding-bottom: 56px;
  background: var(--kor);
  color: var(--sut);
  font-family: "Bricolage Grotesque", system-ui, sans-serif;
  font-size: 1rem;
  line-height: 1.5;
  font-variant-numeric: lining-nums;
}

.ocak :focus-visible {
  outline: 2px solid var(--ates);
  outline-offset: 3px;
}

.head {
  max-width: 600px;
  margin: 0 auto;
  padding: 44px 20px 24px;
}

.logo {
  display: block;
  max-width: min(200px, 60%);
  max-height: 80px;
  margin-bottom: 16px;
  object-fit: contain;
}

.name {
  font-size: 2.5rem;
  line-height: 1.02;
  font-weight: 800;
  letter-spacing: -0.03em;
  text-wrap: balance;
  overflow-wrap: anywhere;
}

.name.has-logo {
  font-size: 1.625rem;
}

.ember {
  display: block;
  width: 48px;
  height: 4px;
  margin-top: 16px;
  border-radius: 2px;
  background: var(--ates);
}

.tabs {
  position: sticky;
  top: 0;
  z-index: 2;
  background: var(--kor);
  border-bottom: 1px solid var(--cizgi);
}

.tabs-strip {
  display: flex;
  gap: 4px;
  max-width: 600px;
  margin: 0 auto;
  padding: 0 12px;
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
  min-height: 52px;
  padding: 0 10px;
  border-bottom: 3px solid transparent;
  color: var(--is);
  font-size: 1rem;
  font-weight: 600;
  white-space: nowrap;
  text-decoration: none;
}

.tab[aria-current="true"] {
  border-bottom-color: var(--ates);
  color: var(--sut);
}

.list {
  display: block;
  max-width: 600px;
  margin: 0 auto;
  padding: 0 16px;
}

.empty {
  padding: 32px 0;
  color: var(--is);
  text-align: center;
}

.cat {
  padding-top: 32px;
}

.cat-name {
  scroll-margin-top: 68px;
  margin: 0 4px 14px;
  font-size: 1.625rem;
  line-height: 1.1;
  font-weight: 800;
  letter-spacing: -0.02em;
  overflow-wrap: anywhere;
}

.cat-name:focus {
  outline: none;
}

.items {
  list-style: none;
}

/* Photo tile: name and price on a dark fade at the photo's foot. */
.tile {
  margin-bottom: 18px;
}

.shot {
  position: relative;
  overflow: hidden;
  border-radius: 16px;
  background: var(--kul);
}

.shot img {
  display: block;
  width: 100%;
  aspect-ratio: 4 / 3;
  object-fit: cover;
}

.caption {
  position: absolute;
  inset: auto 0 0;
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 12px;
  padding: 48px 16px 14px;
  background: linear-gradient(to top, rgb(21 17 14 / 0.92), rgb(21 17 14 / 0.6) 55%, transparent);
}

.tile .item-name {
  min-width: 0;
  font-size: 1.375rem;
  line-height: 1.15;
  font-weight: 800;
  overflow-wrap: anywhere;
}

.tile .price {
  flex: none;
  padding: 4px 10px;
  border-radius: 999px;
  background: var(--ates);
  color: var(--kor);
  font-size: 1rem;
}

.tile .desc {
  padding: 8px 4px 0;
}

/* No photo: a plain row, ruled from the next. */
.row {
  padding: 14px 4px;
  border-bottom: 1px solid var(--cizgi);
}

.line {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 16px;
}

.row .item-name {
  min-width: 0;
  font-size: 1.125rem;
  line-height: 1.3;
  font-weight: 600;
  overflow-wrap: anywhere;
}

.price {
  font-weight: 800;
  font-variant-numeric: lining-nums tabular-nums;
  white-space: nowrap;
}

.row .price {
  color: var(--ates);
  font-size: 1.0625rem;
}

.desc {
  margin-top: 4px;
  color: var(--is);
  font-size: 0.9375rem;
  line-height: 1.45;
  overflow-wrap: anywhere;
}
</style>
