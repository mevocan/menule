import type { PublicCategory, PublicMenu } from '~/types/menu'

/**
 * The landing page's worked example: the paper menu in public/ornek/usta-kebap-menu.webp,
 * written out the way Menüle reads it. Product photos are from Wikimedia Commons (see DEMO_PHOTO_CREDITS).
 */
/** A phone photographing that menu on a restaurant table (generated image, 960x1201). */
export const DEMO_MENU_PHOTO = '/ornek/menu-cekim.jpg'

/** The exact paper menu the example menu was read from. The generated photo above garbles some prices, so this is what visitors compare against. */
export const DEMO_MENU_SCAN = '/ornek/usta-kebap-menu.webp'

export const DEMO_MENU: PublicMenu = (() => {
  let id = 0
  const item = (name: string, price: number, photo: string | null = null, description: string | null = null) =>
    ({ id: ++id, name, description, price, image_url: photo ? `/ornek/${photo}.jpg` : null })

  const categories: PublicCategory[] = [
    {
      id: 1,
      name: 'Izgaralar',
      items: [
        item('Adana Kebap', 540, 'adana-kebap'),
        item('Urfa Kebap', 540),
        item('Beyti Sarma', 640, 'beyti-sarma'),
        item('Ali Nazik', 700, 'ali-nazik'),
        item('Kuzu Şiş', 850, 'kuzu-sis'),
        item('Tavuk Şiş', 450, 'tavuk-sis'),
        item('Karışık Izgara', 1010),
      ],
    },
    {
      id: 2,
      name: 'Menüler',
      items: [
        item('Adana Menü', 620, 'adana-menu', 'Adana Kebap, pilav, salata, ayran'),
        item('Urfa Menü', 620, null, 'Urfa Kebap, pilav, salata, ayran'),
        item('Tavuk Şiş Menü', 530, null, 'Tavuk Şiş, pilav, salata, ayran'),
        item('Karışık Izgara Menü', 1090, null, 'Adana, Tavuk Şiş, pilav, salata, ayran'),
      ],
    },
    {
      id: 3,
      name: 'Pideler',
      items: [
        item('Lahmacun', 200, 'lahmacun'),
        item('Kuşbaşı Pide', 380, 'kusbasi-pide'),
        item('Kıymalı Pide', 330, 'kiymali-pide'),
        item('Kaşarlı Pide', 350, 'kasarli-pide'),
      ],
    },
    {
      id: 4,
      name: 'Tatlılar',
      items: [
        item('Künefe', 320, 'kunefe'),
        item('Sütlaç', 180, 'sutlac'),
      ],
    },
    {
      id: 5,
      name: 'İçecekler',
      items: [
        item('Ayran', 80, 'ayran'),
        item('Şalgam', 100),
        item('Kola / Fanta', 120),
        item('Su', 35),
      ],
    },
  ]
  return { name: 'Usta Kebap', slug: '', theme: null, logo_url: null, categories }
})()

/** CC BY-SA asks for author and licence next to the photos. */
export const DEMO_PHOTO_CREDITS = [
  { item: 'Adana Kebap', author: 'Garrett Ziegler', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Adana_Kebap.jpg' },
  { item: 'Adana Menü', author: 'Umair Abbasi', license: 'CC BY-SA 2.0', url: 'https://commons.wikimedia.org/wiki/File:Mado_-_Turkish_Adana_Kebab_(34215502226).jpg' },
  { item: 'Beyti Sarma', author: 'E4024', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Beyti_plate.jpg' },
  { item: 'Ali Nazik', author: 'Mence', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Ali-nazik-2.jpg' },
  { item: 'Kuzu Şiş', author: 'E4024', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Kuzu_%C5%9Fi%C5%9F_(%C5%9Ei%C5%9F_kebap).jpg' },
  { item: 'Tavuk Şiş', author: 'Garrett Ziegler', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Tavuk_%C5%9Ei%C5%9F.jpg' },
  { item: 'Lahmacun', author: 'Garrett Ziegler', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Ac%C4%B1l%C4%B1_Lahmacun.jpg' },
  { item: 'Kuşbaşı Pide', author: 'E4024', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Pide_with_cheese_and_veal.jpg' },
  { item: 'Kıymalı Pide', author: 'E4024', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Turkish_pide_with_ground_beef.jpg' },
  { item: 'Kaşarlı Pide', author: 'E4024', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Kasarli_pide.jpg' },
  { item: 'Künefe', author: 'Basak', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:K%C3%BCnefe_20230904.jpg' },
  { item: 'Sütlaç', author: 'E4024', license: 'CC BY-SA 4.0', url: 'https://commons.wikimedia.org/wiki/File:Turkish_s%C3%BCtla%C3%A7_-_1.jpg' },
  { item: 'Ayran', author: 'bnhsu', license: 'CC BY-SA 2.0', url: 'https://commons.wikimedia.org/wiki/File:Some_ayran_in_copper_cups.jpg' },
]
