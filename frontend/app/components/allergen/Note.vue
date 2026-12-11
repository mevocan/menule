<script setup lang="ts">
import type { PublicMenu } from '~/types/menu'

/** Menünün sonunda: bilgi verilmişse kısa açıklama ve garson notu. */
const props = defineProps<{ menu: PublicMenu }>()

const shown = computed(() => props.menu.categories.some(c => c.items.some(hasMenuInfo)))
</script>

<template>
  <aside v-if="shown" class="note">
    <p>
      Kalori değerleri bir porsiyon için yaklaşıktır. Alerjen ve içerik bilgisi işletme tarafından verilmiştir.
      Alerjiniz varsa siparişten önce lütfen çalışanlarımıza danışın.
    </p>
  </aside>
</template>

<style scoped>
.note {
  margin: 2.5rem auto 0;
  padding: 0 1.25rem 2rem;
  max-width: 40rem;
  font-size: 0.8125rem;
  line-height: 1.5;
  opacity: 0.75;
}
</style>
