<script setup lang="ts">
import type { PublicItem } from '~/types/menu'

/** Ürün altında kalori, alerjen ve içindekiler. Renk ve yazı tipini temadan alır. */
const props = defineProps<{ item: PublicItem }>()

const allergens = computed(() => props.item.allergens == null ? null : allergenNames(props.item.allergens))
</script>

<template>
  <div v-if="hasMenuInfo(item)" class="info">
    <p v-if="item.calories != null || allergens" class="facts">
      <span v-if="item.calories != null" class="kcal">{{ item.calories }} kcal</span>
      <template v-if="allergens">
        <span v-if="allergens.length" class="allergens">
          <span class="sr-only">Alerjenler: </span>
          <span v-for="a in allergens" :key="a" class="chip">{{ a }}</span>
        </span>
        <span v-else class="none">Alerjen içermez</span>
      </template>
    </p>
    <p v-if="item.ingredients" class="ingredients">
      <span class="ing-label">İçindekiler:</span> {{ item.ingredients }}
    </p>
  </div>
</template>

<style scoped>
.info {
  margin-top: 0.35em;
  font-size: 0.8em;
  line-height: 1.4;
}

.facts {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.3em 0.5em;
}

.kcal {
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

.allergens {
  display: contents;
}

.chip {
  border: 1px solid currentColor;
  border-radius: 999px;
  padding: 0 0.55em;
  opacity: 0.85;
}

.none,
.ingredients {
  opacity: 0.75;
}

.ingredients {
  margin-top: 0.25em;
}

.ing-label {
  font-weight: 600;
}
</style>
