<script setup lang="ts">
import type Item from '~/models/Item'
import type { FormErrors } from '~/composables/useApi'
import type { ItemInput } from '~/stores/menu'

// Without `item` the same card adds a new item to `categoryId`.
const props = defineProps<{
  item?: Item | null
  categoryId: number
  index?: number
  count?: number
  categories?: { id: number, name: string }[]
  rowId?: string
}>()

const menu = useMenuStore()
const { show } = useToast()

const isNew = !props.item
const uid = props.item ? `item-${props.item.id}-edit` : `add-${props.categoryId}`
const name = ref(props.item?.name ?? '')
const description = ref(props.item?.description ?? '')
const price = ref(props.item?.price == null ? '' : formatAmount(props.item.price))
const categoryId = ref(props.item?.category_id ?? props.categoryId)
const ingredients = ref(props.item?.ingredients ?? '')
const allergens = ref<string[]>([...(props.item?.allergens ?? [])])
// [] (alerjen yok) ile null (bilgi girilmemiş) ayrı: ikisi de boş işaret listesi gösterir.
const noAllergens = ref(props.item?.allergens != null && props.item.allergens.length === 0)
const calories = ref(props.item?.calories == null ? '' : String(props.item.calories))

// A new item has no id yet: the picked image waits here and is uploaded right after it is created.
const pendingImage = ref<Blob | null>(null)
const pendingUrl = ref<string | null>(null)
const imageUrl = computed(() => props.item?.image_url ?? pendingUrl.value)
function setPending(image: Blob | null) {
  if (pendingUrl.value) URL.revokeObjectURL(pendingUrl.value)
  pendingImage.value = image
  pendingUrl.value = image ? URL.createObjectURL(image) : null
}
onBeforeUnmount(() => setPending(null))
const announced = ref('')

watch(allergens, (list) => {
  if (list.length) noAllergens.value = false
})
watch(noAllergens, (none) => {
  if (none) allergens.value = []
})

const noErrors = (): FormErrors => ({ message: '', fields: {} })
const errors = ref<FormErrors>(noErrors())
const imageError = ref('')

type Busy = 'save' | 'save-again' | 'confirm' | 'confirm-info' | 'up' | 'down' | 'delete' | 'image' | 'remove-image'
const busy = ref<Busy | null>(null)
const confirming = ref<'delete' | 'remove-image' | null>(null)

const nameInput = ref<HTMLInputElement | null>(null)
const priceInput = ref<{ focus: () => void } | null>(null)
const caloriesInput = ref<HTMLInputElement | null>(null)
const fileInput = ref<HTMLInputElement | null>(null)
const upButton = ref<HTMLButtonElement | null>(null)
const downButton = ref<HTMLButtonElement | null>(null)
const confirmCancel = ref<HTMLButtonElement | null>(null)

/** Inline confirmation in place of the button; focus lands on the safe choice. */
async function ask(what: 'delete' | 'remove-image') {
  confirming.value = what
  await nextTick()
  confirmCancel.value?.focus()
}

const dialog = ref<HTMLDialogElement | null>(null)

onMounted(() => {
  // Native modal: focus stays inside, Esc fires `cancel`, the page behind is inert.
  dialog.value?.showModal()
  nameInput.value?.focus()
})

function fail(error: unknown) {
  errors.value = toFormErrors(error)
}

function cancel() {
  menu.close(props.item ? props.rowId : `add-btn-${props.categoryId}`)
}

/** `again`: after adding, empty the card for the next item instead of closing it. */
async function save(again = false) {
  errors.value = noErrors()
  const parsed = parsePrice(price.value)
  const fields: Record<string, string> = {}
  if (!name.value.trim()) fields.name = 'Ürün adını yazın.'
  if (parsed === undefined) fields.price = PRICE_ERROR
  const kcalText = calories.value.trim()
  const kcal = kcalText === '' ? null : Number(kcalText)
  if (kcal !== null && (!Number.isInteger(kcal) || kcal < 0 || kcal > 5000)) fields.calories = 'Kaloriyi 0 ile 5000 arasında tam sayı olarak yazın.'
  if (Object.keys(fields).length) {
    errors.value = { message: '', fields }
    if (fields.name) nameInput.value?.focus()
    else if (fields.price) priceInput.value?.focus()
    else caloriesInput.value?.focus()
    return
  }

  const body: ItemInput = {
    name: name.value.trim(),
    description: description.value.trim() || null,
    price: parsed ?? null,
    ingredients: ingredients.value.trim() || null,
    allergens: allergens.value.length ? ALLERGENS.map(a => a.key).filter(k => allergens.value.includes(k)) : noAllergens.value ? [] : null,
    calories: kcal,
  }

  if (!props.item) {
    busy.value = again ? 'save-again' : 'save'
    try {
      await addNew({ ...body, name: body.name! }, again)
    }
    catch (error) {
      fail(error)
    }
    finally {
      busy.value = null
    }
    return
  }

  // Saving an item the reader was unsure about means the owner has checked it.
  if (props.item.uncertain) body.uncertain = false
  // Same for an AI draft of the menu info: saving it is the owner's approval.
  if (props.item.info_draft) body.info_draft = false
  const target = props.categories?.find(c => c.id === categoryId.value)
  const moving = categoryId.value !== props.item.category_id
  if (moving) body.category_id = categoryId.value

  busy.value = 'save'
  try {
    await menu.updateItem(props.item.id, body)
    menu.close(props.rowId, `item:${props.item.id}`)
    show(moving && target ? `${target.name} kategorisine taşındı` : 'Kaydedildi')
  }
  catch (error) {
    fail(error)
  }
  finally {
    busy.value = null
  }
}

async function addNew(body: ItemInput & { name: string }, again: boolean) {
  const created = await menu.addItem(categoryId.value, body)
  let imageFailed = false
  if (pendingImage.value) {
    try {
      await menu.uploadImage(created.id, pendingImage.value)
    }
    catch {
      imageFailed = true
    }
  }
  const note = imageFailed ? `${created.name} eklendi, görsel yüklenemedi` : `${created.name} eklendi`
  if (!again) {
    menu.close(`item-${created.id}`)
    show(note)
    return
  }
  name.value = ''
  description.value = ''
  price.value = ''
  ingredients.value = ''
  allergens.value = []
  noAllergens.value = false
  calories.value = ''
  setPending(null)
  announced.value = `${note}.`
  nameInput.value?.focus()
}

async function confirmCorrect() {
  if (!props.item) return
  errors.value = noErrors()
  busy.value = 'confirm'
  try {
    await menu.updateItem(props.item.id, { uncertain: false })
    menu.close(props.rowId, `item:${props.item.id}`)
  }
  catch (error) {
    fail(error)
  }
  finally {
    busy.value = null
  }
}

async function confirmInfo() {
  if (!props.item) return
  errors.value = noErrors()
  busy.value = 'confirm-info'
  try {
    await menu.updateItem(props.item.id, { info_draft: false })
    show('Bilgi onaylandı, menüde görünecek')
  }
  catch (error) {
    fail(error)
  }
  finally {
    busy.value = null
  }
}

async function move(delta: -1 | 1) {
  if (!props.item) return
  errors.value = noErrors()
  busy.value = delta < 0 ? 'up' : 'down'
  try {
    await menu.moveItem(props.item.id, delta)
  }
  catch (error) {
    fail(error)
  }
  finally {
    busy.value = null
  }
  // The row moved in the DOM, which drops focus. Put it back on the same button, or the other one at an end.
  await nextTick()
  const [same, other] = delta < 0 ? [upButton.value, downButton.value] : [downButton.value, upButton.value]
  ;(same && !same.disabled ? same : other)?.focus()
}

async function remove() {
  if (!props.item) return
  errors.value = noErrors()
  busy.value = 'delete'
  try {
    await menu.deleteItem(props.item.id)
    menu.close(`add-btn-${props.item.category_id}`, `item:${props.item.id}`)
    show('Ürün silindi')
  }
  catch (error) {
    confirming.value = null
    busy.value = null
    fail(error)
  }
}

async function pickImage(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return

  imageError.value = ''
  busy.value = 'image'
  try {
    let image: Blob
    try {
      image = await resizeImage(file)
    }
    catch {
      imageError.value = 'Bu dosya açılamadı. JPG, PNG veya WEBP bir fotoğraf seçin.'
      return
    }
    if (!props.item) {
      setPending(image)
      return
    }
    await menu.uploadImage(props.item.id, image)
  }
  catch (error) {
    const e = toFormErrors(error)
    imageError.value = e.fields.image ?? e.message
  }
  finally {
    busy.value = null
  }
}

async function removeImage() {
  imageError.value = ''
  if (!props.item) {
    setPending(null)
    confirming.value = null
    return
  }
  busy.value = 'remove-image'
  try {
    await menu.removeImage(props.item.id)
  }
  catch (error) {
    imageError.value = toFormErrors(error).message
  }
  finally {
    busy.value = null
    confirming.value = null
  }
}

const describe = (field: string, helper?: string) =>
  [errors.value.fields[field] && `${uid}-${field}-error`, helper].filter(Boolean).join(' ') || undefined
</script>

<template>
  <!-- In <body>, so moving the row up or down doesn't take the open dialog out of the page. -->
  <Teleport to="body">
    <dialog
      ref="dialog"
      class="item-dialog"
      :aria-labelledby="`${uid}-title`"
      @cancel.prevent="cancel"
    >
      <form class="flex min-h-0 flex-1 flex-col" novalidate @submit.prevent="save()">
        <header class="flex items-center gap-3 border-b border-rule py-1 pr-1 pl-5">
          <h2 :id="`${uid}-title`" class="min-w-0 flex-1 truncate text-item font-semibold">
            {{ isNew ? 'Ürün ekle' : 'Ürünü düzenle' }}
          </h2>
          <button type="button" class="btn-text size-11 justify-center px-0" aria-label="Kapat" @click="cancel">
            <MenuIcon name="close" />
          </button>
        </header>

        <div class="min-h-0 flex-1 overflow-y-auto">
          <div class="bg-carbon">
            <img
              v-if="imageUrl"
              :src="imageUrl"
              :alt="`${name || 'Ürün'} görseli`"
              class="h-52 w-full object-cover md:h-60"
            >
            <button
              v-else
              type="button"
              class="flex h-40 w-full flex-col items-center justify-center gap-1.5 text-graphite-2 hover:text-ink disabled:opacity-60 [&>svg]:size-8"
              :disabled="busy !== null"
              @click="fileInput?.click()"
            >
              <MenuIcon name="image" />
              <span class="font-semibold">{{ busy === 'image' ? 'Görsel yükleniyor…' : 'Görsel ekle' }}</span>
              <span class="text-small">İsteğe bağlı</span>
            </button>
          </div>
          <div v-if="imageUrl" class="flex flex-wrap items-center gap-x-5 border-b border-rule px-5">
            <template v-if="confirming === 'remove-image'">
              <span class="font-semibold">Görsel kaldırılsın mı?</span>
              <button type="button" class="btn-text text-redpen" :disabled="busy !== null" @click="removeImage">
                {{ busy === 'remove-image' ? 'Kaldırılıyor…' : 'Kaldır' }}
              </button>
              <button ref="confirmCancel" type="button" class="btn-text" :disabled="busy !== null" @click="confirming = null">
                Vazgeç
              </button>
            </template>
            <template v-else>
              <button type="button" class="btn-text gap-2" :disabled="busy !== null" @click="fileInput?.click()">
                <MenuIcon name="image" />{{ busy === 'image' ? 'Görsel yükleniyor…' : 'Görseli değiştir' }}
              </button>
              <button type="button" class="btn-text text-redpen" :disabled="busy !== null" @click="ask('remove-image')">
                Görseli kaldır
              </button>
            </template>
          </div>
          <input
            ref="fileInput"
            type="file"
            accept="image/*"
            class="sr-only"
            tabindex="-1"
            aria-hidden="true"
            @change="pickImage"
          >
          <FieldError v-if="imageError" :id="`${uid}-image-error`" class="px-5" :message="imageError" />

          <div class="px-5 py-5">
            <div v-if="item?.uncertain" class="mb-5 flex flex-wrap items-center gap-x-4 gap-y-3">
              <p class="measure flex-1 basis-56 text-small">
                <span class="tag-check mr-1.5">Kontrol et</span>
                Bu ürün emin olunmadan okundu. Doğruysa onaylayın, yanlışsa düzeltip kaydedin.
              </p>
              <button type="button" class="btn-secondary" :disabled="busy !== null" @click="confirmCorrect">
                {{ busy === 'confirm' ? 'Onaylanıyor…' : 'Doğru' }}
              </button>
            </div>

            <FormBanner v-if="errors.message" class="mb-5" :message="errors.message" />

            <div class="grid gap-5 md:grid-cols-2">
              <div class="md:col-span-2">
                <label :for="`${uid}-name`" class="label">Ürün adı</label>
                <input
                  :id="`${uid}-name`"
                  ref="nameInput"
                  v-model="name"
                  type="text"
                  class="input"
                  autocomplete="off"
                  :aria-invalid="!!errors.fields.name || undefined"
                  :aria-describedby="describe('name')"
                >
                <FieldError v-if="errors.fields.name" :id="`${uid}-name-error`" :message="errors.fields.name" />
              </div>

              <div class="md:col-span-2">
                <label :for="`${uid}-description`" class="label">Açıklama <span class="font-normal text-graphite-2">(isteğe bağlı)</span></label>
                <textarea
                  :id="`${uid}-description`"
                  v-model="description"
                  rows="2"
                  class="input h-auto min-h-12 py-3"
                  :aria-invalid="!!errors.fields.description || undefined"
                  :aria-describedby="describe('description')"
                />
                <FieldError v-if="errors.fields.description" :id="`${uid}-description-error`" :message="errors.fields.description" />
              </div>

              <div>
                <label :for="`${uid}-price`" class="label">Fiyat</label>
                <div class="max-w-48">
                  <MenuPriceInput
                    :id="`${uid}-price`"
                    ref="priceInput"
                    v-model="price"
                    :invalid="!!errors.fields.price"
                    :describedby="describe('price', `${uid}-price-help`)"
                    :marked="!!item?.uncertain && !price.trim()"
                  />
                </div>
                <FieldError v-if="errors.fields.price" :id="`${uid}-price-error`" :message="errors.fields.price" />
                <p :id="`${uid}-price-help`" class="mt-1.5 text-small text-graphite-2">
                  Fiyat yoksa boş bırakın.
                </p>
              </div>

              <div v-if="!isNew && categories && categories.length > 1">
                <label :for="`${uid}-category`" class="label">Kategori</label>
                <select
                  :id="`${uid}-category`"
                  v-model="categoryId"
                  class="input"
                  :aria-invalid="!!errors.fields.category_id || undefined"
                  :aria-describedby="describe('category_id', `${uid}-category-help`)"
                >
                  <option v-for="c in categories ?? []" :key="c.id" :value="c.id">
                    {{ c.name }}
                  </option>
                </select>
                <FieldError v-if="errors.fields.category_id" :id="`${uid}-category_id-error`" :message="errors.fields.category_id" />
                <p :id="`${uid}-category-help`" class="mt-1.5 text-small text-graphite-2">
                  Başka kategoriye taşınan ürün oranın sonuna eklenir.
                </p>
              </div>

              <fieldset class="md:col-span-2 border-t border-rule pt-5">
                <legend class="float-left w-full text-item font-semibold">
                  İçerik, alerjen ve kalori
                </legend>
                <p class="measure clear-left mt-1 text-small text-graphite-2">
                  Yönetmelik gereği menüde gösterilir. Boş bıraktığınız alan menüde görünmez.
                </p>

                <div v-if="item?.info_draft" class="mt-4 flex flex-wrap items-center gap-x-4 gap-y-3">
                  <p class="measure flex-1 basis-56 text-small">
                    <span class="tag-check mr-1.5">Tahmin</span>
                    Bu bilgiler yapay zekâyla tahmin edildi. Tarifinize göre düzeltin; onaylayana kadar menüde görünmez.
                  </p>
                  <button type="button" class="btn-secondary" :disabled="busy !== null" @click="confirmInfo">
                    {{ busy === 'confirm-info' ? 'Onaylanıyor…' : 'Doğru' }}
                  </button>
                </div>

                <div class="mt-4">
                  <label :for="`${uid}-ingredients`" class="label">İçindekiler</label>
                  <textarea
                    :id="`${uid}-ingredients`"
                    v-model="ingredients"
                    rows="2"
                    class="input h-auto min-h-12 py-3"
                    placeholder="Kırmızı mercimek, soğan, havuç, tereyağı"
                    :aria-invalid="!!errors.fields.ingredients || undefined"
                    :aria-describedby="describe('ingredients')"
                  />
                  <FieldError v-if="errors.fields.ingredients" :id="`${uid}-ingredients-error`" :message="errors.fields.ingredients" />
                </div>

                <fieldset class="mt-5">
                  <legend class="label">
                    Alerjenler
                  </legend>
                  <label class="flex min-h-11 items-center gap-3 font-semibold">
                    <input v-model="noAllergens" type="checkbox" class="size-5 accent-ink">
                    Alerjen içermez
                  </label>
                  <div class="mt-1 grid gap-x-4 sm:grid-cols-2">
                    <label v-for="a in ALLERGENS" :key="a.key" class="flex min-h-11 items-center gap-3">
                      <input v-model="allergens" type="checkbox" :value="a.key" class="size-5 shrink-0 accent-ink">
                      {{ a.label }}
                    </label>
                  </div>
                  <FieldError v-if="errors.fields.allergens" :id="`${uid}-allergens-error`" :message="errors.fields.allergens" />
                </fieldset>

                <div class="mt-5">
                  <label :for="`${uid}-calories`" class="label">Kalori <span class="font-normal text-graphite-2">(porsiyon, kcal)</span></label>
                  <input
                    :id="`${uid}-calories`"
                    ref="caloriesInput"
                    v-model="calories"
                    type="text"
                    inputmode="numeric"
                    class="input max-w-32 tabular-nums"
                    autocomplete="off"
                    :aria-invalid="!!errors.fields.calories || undefined"
                    :aria-describedby="describe('calories')"
                  >
                  <FieldError v-if="errors.fields.calories" :id="`${uid}-calories-error`" :message="errors.fields.calories" />
                </div>
              </fieldset>
            </div>
            <div v-if="!isNew" class="mt-6 flex flex-wrap items-center gap-x-5 border-t border-rule pt-1">
              <template v-if="confirming === 'delete'">
                <span class="font-semibold">Bu ürün silinsin mi?</span>
                <button type="button" class="btn-text text-redpen" :disabled="busy !== null" @click="remove">
                  {{ busy === 'delete' ? 'Siliniyor…' : 'Sil' }}
                </button>
                <button ref="confirmCancel" type="button" class="btn-text" :disabled="busy !== null" @click="confirming = null">
                  Vazgeç
                </button>
              </template>
              <template v-else>
                <button ref="upButton" type="button" class="btn-text gap-1.5" :disabled="index === 0 || busy !== null" @click="move(-1)">
                  <MenuIcon name="up" />Yukarı taşı
                </button>
                <button ref="downButton" type="button" class="btn-text gap-1.5" :disabled="index === (count ?? 1) - 1 || busy !== null" @click="move(1)">
                  <MenuIcon name="down" />Aşağı taşı
                </button>
                <button type="button" class="btn-text ml-auto text-redpen" :disabled="busy !== null" @click="ask('delete')">
                  Ürünü sil
                </button>
              </template>
            </div>
          </div>
        </div>

        <footer class="flex items-center gap-4 border-t border-rule px-5 py-3">
          <button type="submit" class="btn-primary flex-1 md:flex-none" :disabled="busy !== null">
            <template v-if="isNew">
              {{ busy === 'save' ? 'Ekleniyor…' : 'Ekle' }}
            </template>
            <template v-else>
              {{ busy === 'save' ? 'Kaydediliyor…' : 'Kaydet' }}
            </template>
          </button>
          <button v-if="isNew" type="button" class="btn-secondary" :disabled="busy !== null" @click="save(true)">
            {{ busy === 'save-again' ? 'Ekleniyor…' : 'Ekle ve yeni' }}
          </button>
          <button type="button" class="btn-text px-2" @click="cancel">
            Vazgeç
          </button>
        </footer>
        <p class="sr-only" aria-live="polite">
          {{ announced }}
        </p>
      </form>
    </dialog>
  </Teleport>
</template>

<style>
.item-dialog {
  margin: 0;
  width: 100%;
  max-width: 100%;
  height: 100dvh;
  max-height: 100dvh;
  padding: 0;
  border: 0;
  background: var(--color-paper);
  color: var(--color-graphite);
}
.item-dialog[open] {
  display: flex;
  flex-direction: column;
}
.item-dialog::backdrop {
  background: rgb(38 41 46 / 0.55);
}
@media (min-width: 768px) {
  .item-dialog {
    margin: auto;
    width: min(42rem, calc(100% - 3rem));
    height: auto;
    max-height: calc(100dvh - 4rem);
    border-radius: var(--radius-sheet);
    box-shadow: 0 12px 40px rgb(38 41 46 / 0.25);
  }
}
/* The list behind the open dialog doesn't scroll. */
html:has(.item-dialog[open]) {
  overflow: hidden;
}
</style>
