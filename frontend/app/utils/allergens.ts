/**
 * Türk Gıda Kodeksi'ndeki 14 alerjen. Anahtarlar backend'deki Item::ALLERGENS ile aynı sırada.
 * `short`: menüde ürün altında görünen kısa ad.
 */
export const ALLERGENS = [
  { key: 'gluten', label: 'Glüten içeren tahıllar', short: 'Glüten' },
  { key: 'kabuklu', label: 'Kabuklular (karides, yengeç)', short: 'Kabuklu' },
  { key: 'yumurta', label: 'Yumurta', short: 'Yumurta' },
  { key: 'balik', label: 'Balık', short: 'Balık' },
  { key: 'yer_fistigi', label: 'Yer fıstığı', short: 'Yer fıstığı' },
  { key: 'soya', label: 'Soya', short: 'Soya' },
  { key: 'sut', label: 'Süt ve süt ürünleri', short: 'Süt' },
  { key: 'sert_kabuklu', label: 'Sert kabuklu meyveler (ceviz, fındık, badem…)', short: 'Kuruyemiş' },
  { key: 'kereviz', label: 'Kereviz', short: 'Kereviz' },
  { key: 'hardal', label: 'Hardal', short: 'Hardal' },
  { key: 'susam', label: 'Susam', short: 'Susam' },
  { key: 'sulfit', label: 'Kükürt dioksit ve sülfitler', short: 'Sülfit' },
  { key: 'aci_bakla', label: 'Acı bakla (lupin)', short: 'Acı bakla' },
  { key: 'yumusakca', label: 'Yumuşakçalar (midye, kalamar)', short: 'Yumuşakça' },
] as const

export type AllergenKey = typeof ALLERGENS[number]['key']

const SHORT: Record<string, string> = Object.fromEntries(ALLERGENS.map(a => [a.key, a.short]))

export function allergenNames(keys: readonly string[] | null | undefined): string[] {
  return (keys ?? []).map(k => SHORT[k]).filter((n): n is string => !!n)
}

/** Ürünün müşteriye gösterilecek bilgisi var mı? */
export function hasMenuInfo(item: { ingredients?: string | null, allergens?: readonly string[] | null, calories?: number | null }): boolean {
  return !!item.ingredients || item.allergens != null || item.calories != null
}
