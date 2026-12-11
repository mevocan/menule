<script setup lang="ts">
/**
 * İçerik, alerjen ve kalori durumu: eksik ürünleri yapay zekâyla taslak olarak doldurur,
 * onay bekleyen taslaklara götürür. Taslaklar sahip onaylayana kadar menüde görünmez.
 */
const menu = useMenuStore()
const { show } = useToast()

const missing = computed(() => menu.missingInfoItems.length)
const drafts = computed(() => menu.draftInfoItems.length)
const progress = ref<{ done: number, total: number } | null>(null)
const error = ref('')

async function fill() {
  const ids = menu.missingInfoItems.map(i => i.id)
  if (!ids.length) return
  error.value = ''
  progress.value = { done: 0, total: ids.length }
  try {
    await menu.estimateInfo(ids, (done, total) => {
      progress.value = { done, total }
    })
    show(`${ids.length} ürün için tahmin hazır. Kontrol edip onaylayın.`)
  }
  catch (e) {
    error.value = toFormErrors(e).message || 'Tahmin yapılamadı. Biraz sonra tekrar deneyin.'
  }
  finally {
    progress.value = null
  }
}

function goToDraft() {
  const first = menu.draftInfoItems[0]
  if (first) menu.revealItem(first.id)
}
</script>

<template>
  <section v-if="missing || drafts || progress" aria-labelledby="menu-info-title" class="border border-rule p-4">
    <h2 id="menu-info-title" class="text-item font-semibold">
      İçerik, alerjen ve kalori
    </h2>
    <p class="measure mt-1 text-small text-graphite-2">
      Yönetmelik gereği restoran menülerinde alerjen ve içerik bilgisi, sonra da kalori gösterilmeli.
      Eksikleri yapay zekâ tarifin en yaygın hâline göre tahmin eder; siz kontrol edip onaylayana kadar menüde görünmez.
    </p>

    <FormBanner v-if="error" class="mt-4" :message="error" />

    <div class="mt-4 flex flex-wrap items-center gap-x-5 gap-y-3">
      <button
        v-if="missing || progress"
        type="button"
        class="btn-secondary"
        :disabled="progress !== null"
        @click="fill"
      >
        <template v-if="progress">
          Tahmin ediliyor… {{ progress.done }}/{{ progress.total }}
        </template>
        <template v-else>
          {{ missing }} ürünü yapay zekâyla doldur
        </template>
      </button>
      <button v-if="drafts && !progress" type="button" class="btn-text" @click="goToDraft">
        {{ drafts }} ürünün bilgisini onaylayın
      </button>
    </div>
  </section>
</template>
