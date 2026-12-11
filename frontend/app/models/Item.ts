import { Model } from 'pinia-orm'

export default class Item extends Model {
  static override entity = 'items'

  static override fields() {
    return {
      id: this.number(null),
      category_id: this.number(null),
      name: this.string(''),
      description: this.string(null),
      price: this.number(null),
      image_url: this.string(null),
      uncertain: this.boolean(false),
      sort_order: this.number(0),
      ingredients: this.string(null),
      allergens: this.attr(null),
      calories: this.number(null),
      info_draft: this.boolean(false),
    }
  }

  declare id: number
  declare category_id: number
  declare name: string
  declare description: string | null
  declare price: number | null
  declare image_url: string | null
  declare uncertain: boolean
  declare sort_order: number
  declare ingredients: string | null
  /** null: girilmemiş, []: alerjen yok */
  declare allergens: string[] | null
  declare calories: number | null
  /** Yapay zekâ taslağı: sahip onaylayana kadar menüde görünmez. */
  declare info_draft: boolean
}
