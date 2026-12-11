<!--
  The landing page: what Menüle does and how, shown with real screenshots of the app
  (frontend/public/screenshots, same files the README uses).
-->
<script setup lang="ts">
const siteOrigin = useSiteOrigin()

useHead({ title: 'Menüle · Kâğıt menünüzden QR menü' })
useSeoMeta({
  description: 'Kâğıt menünüzün fotoğrafını çekin; ürünler ve fiyatlar okunur, siz kontrol edip yayınlarsınız. Müşterileriniz QR kodu okutunca menünüz telefonlarında açılır.',
  ogTitle: 'Menüle · Kâğıt menünüzden QR menü',
  ogDescription: 'Fotoğraf çekin, kontrol edin, tema seçin, QR kodu basın.',
  ogType: 'website',
  ogImage: `${siteOrigin}/screenshots/02-menu-duzenleme.png`,
})

const steps = [
  {
    title: 'Menünüzün fotoğrafını çekin',
    text: 'Telefonla çekin ya da galeriden seçin, tek seferde en fazla 5 fotoğraf. Fotoğrafınız yoksa menüyü kategorilerle elle de yazabilirsiniz.',
    img: '/screenshots/01-bos-panel.png',
    alt: 'Boş menü ekranı: solda “Fotoğraftan oku”, sağda “Elle ekle” seçenekleri.',
    w: 2560,
    h: 1640,
  },
  {
    title: 'Sarı işaretlileri kontrol edin',
    text: 'Ürünler ve fiyatlar kategorileriyle düzenleme ekranına yazılır. Okunamayan fiyatlar ve emin olunamayan ürünler fosforlu kalemle işaretlenir; düzeltip onaylarsınız.',
    img: '/screenshots/02-menu-duzenleme.png',
    alt: 'Düzenleme ekranı: Çorbalar kategorisi, “İşkembe Çorbası” sarıyla işaretli ve fiyatı yok.',
    w: 2560,
    h: 1640,
  },
  {
    title: 'Temanızı seçin',
    text: 'Menünüz bütün temalarda yan yana önizlenir. Fotoğraflı menüler için Vitrin ve Ocak, sade listeler için Çini, Pano ve Akşam. Seçtiğiniz tema hemen kaydedilir.',
    img: '/screenshots/03-temalar.jpg',
    alt: 'Aynı menünün Çini, Pano, Akşam, Vitrin ve Ocak temalarında telefon önizlemeleri.',
    w: 2680,
    h: 1380,
  },
  {
    title: 'QR kodu basın',
    text: 'Dört stil arasından seçin, ortaya logonuzu koyun. PNG veya SVG olarak indirip masalara, menüye ya da vitrine basın.',
    img: '/screenshots/04-qr.png',
    alt: 'QR kodu bölümü: dört stil seçeneği, PNG ve SVG indirme düğmeleri.',
    w: 1440,
    h: 886,
  },
]

const features = [
  { title: 'Fotoğraftan okuma', text: 'Ürün adı, açıklama, fiyat ve kategori. Porsiyon farkları ayrı satır olarak yazılır. Adres, telefon gibi menü dışı yazılar atlanır.' },
  { title: 'Uydurma yok', text: 'Okunamayan fiyat boş bırakılır, emin olunamayan ürün işaretlenir. Hiçbir şey kendiliğinden yayına çıkmaz.' },
  { title: 'Elle menü', text: 'Fotoğraf şart değil. Kategori ve ürünleri kendiniz yazın; okunan ürünlerle aynı ekranda durur.' },
  { title: 'Düzenleme', text: 'Ürünleri yukarı aşağı taşıyın, başka kategoriye aktarın, fiyatları güncelleyin, ürün fotoğrafı ekleyin.' },
  { title: 'Alerjen ve kalori', text: '14 alerjen, içindekiler ve porsiyon kalorisi her ürünün altında. Eksikleri yapay zekâ tahmin eder, siz onaylarsınız.' },
  { title: 'Logo', text: 'Logonuz menünün başında ve isterseniz QR kodun ortasında görünür.' },
  { title: 'Hemen yayında', text: 'Menüde yaptığınız her değişiklik müşterinin telefonuna anında yansır.' },
  { title: 'Adres değişmez', text: 'Yayınladıktan sonra menü adresiniz sabit kalır. Fiyat değişse de QR kodu yeniden bastırmanız gerekmez.' },
  { title: 'Uygulama gerekmez', text: 'Müşteriniz telefon kamerasıyla okutur, menü tarayıcıda açılır. İndirme, üyelik yok.' },
]

/** Toplu tüketim yerleri için uyum tarihleri (Tarım ve Orman Bakanlığı kılavuzu, rev. 10.03.2026). */
const deadlines = [
  { who: 'Ulusal zincirler', what: 'İçerik, alerjen ve kalori', when: '1 Temmuz 2026' },
  { who: 'Aynı ilde 3 ve daha fazla şubesi olanlar', what: 'İçerik, alerjen ve kalori', when: '31 Aralık 2026' },
  { who: 'Diğer bütün restoran ve kafeler', what: 'İçerik ve alerjen', when: '31 Aralık 2026' },
  { who: 'Diğer bütün restoran ve kafeler', what: 'Kalori (enerji)', when: '31 Aralık 2027' },
]

const faqs = [
  {
    q: 'Ücretli mi?',
    a: 'Hayır. Menü oluşturmak, yayınlamak ve QR kodu indirmek ücretsiz. Fotoğraftan okuma ayda 10 fotoğrafla sınırlı; elle düzenlemenin sınırı yok.',
  },
  {
    q: 'Okuma her zaman doğru mu?',
    a: 'Her zaman değil. Bulanık ya da el yazısı menülerde hata olabilir. Bu yüzden emin olunamayan ürünler sarıyla işaretlenir ve yayınlamadan önce menünün tamamını görürsünüz.',
  },
  {
    q: 'Fotoğraf okutunca mevcut menüm silinir mi?',
    a: 'Hayır. Okunan ürünler menünüzün sonuna eklenir. Menünüzün ikinci sayfasını ayrıca okutabilirsiniz.',
  },
  {
    q: 'Fiyatlar değişince ne yapacağım?',
    a: 'Panelden fiyatı değiştirin. Müşteriler aynı QR kodu okuttuğunda yeni fiyatı görür.',
  },
  {
    q: 'Menüde alerjen ve kalori yazmak zorunlu mu?',
    a: 'Evet. Türk Gıda Kodeksi ve Bakanlığın toplu tüketim yerleri kılavuzuna göre restoran ve kafeler ürünlerin içeriğini, 14 alerjeni ve kalorisini müşteriye göstermeli. Bilgi menüde, panoda ya da karekodla (QR) verilebilir. Tarihler yukarıdaki tabloda.',
  },
  {
    q: 'Yapay zekânın tahmini doğru mu?',
    a: 'Bir başlangıçtır, kesin bilgi değildir. Tarifin en yaygın hâline göre tahmin eder; sizin tarifiniz farklı olabilir. Bu yüzden tahminler siz onaylayana kadar menüde görünmez. Menüdeki bilginin sorumluluğu işletmededir.',
  },
  {
    q: 'Sipariş veya ödeme alabilir miyim?',
    a: 'Hayır. Menüle yalnızca menünüzü gösterir; sipariş, sepet ve ödeme yoktur.',
  },
]
</script>

<template>
  <div>
    <header class="border-b border-rule">
      <div class="mx-auto flex h-16 max-w-6xl items-center gap-4 px-4 md:px-8">
        <NuxtLink to="/" class="font-condensed text-wordmark">
          Menüle
        </NuxtLink>
        <nav aria-label="Sayfa" class="ml-6 hidden gap-6 md:flex">
          <a href="#ornek" class="font-semibold text-graphite-2 hover:text-graphite">Örnek</a>
          <a href="#nasil" class="font-semibold text-graphite-2 hover:text-graphite">Nasıl çalışır</a>
          <a href="#yonetmelik" class="font-semibold text-graphite-2 hover:text-graphite">Yönetmelik</a>
          <a href="#sss" class="font-semibold text-graphite-2 hover:text-graphite">Sorular</a>
        </nav>
        <NuxtLink to="/giris" class="btn-text ml-auto">
          Giriş yap
        </NuxtLink>
        <NuxtLink to="/kayit" class="btn-primary hidden h-10 sm:inline-flex">
          Ücretsiz başla
        </NuxtLink>
      </div>
    </header>

    <main>
      <!-- Hero -->
      <section class="mx-auto max-w-6xl px-4 pt-12 pb-16 md:px-8 lg:grid lg:grid-cols-[minmax(0,5fr)_minmax(0,7fr)] lg:items-center lg:gap-12 lg:pt-20 lg:pb-24">
        <div>
          <h1 class="font-condensed text-h1 md:text-display">
            Kâğıt menünüzün fotoğrafını çekin. <span class="marker">QR menünüz</span> hazır.
          </h1>
          <p class="measure mt-5 text-graphite-2 md:text-[1.0625rem] md:leading-7">
            Menüle fotoğraftaki ürünleri ve fiyatları okur, emin olamadıklarını sarıyla işaretler.
            Siz kontrol edip yayınlarsınız; müşterileriniz QR kodu okutunca menünüz telefonlarında açılır.
          </p>
          <div class="mt-8 flex flex-wrap items-center gap-3">
            <NuxtLink to="/kayit" class="btn-primary">
              Ücretsiz başla
            </NuxtLink>
            <a href="#nasil" class="btn-secondary">Nasıl çalışır?</a>
          </div>
          <p class="mt-4 text-small text-graphite-2">
            Kredi kartı istemez. Müşterileriniz uygulama indirmez.
          </p>
        </div>
        <div class="mt-12 lg:mt-0">
          <div class="relative">
            <img
              src="/screenshots/02-menu-duzenleme.png"
              width="2560"
              height="1640"
              alt="Menüle düzenleme ekranı: kategoriler, fiyatlar ve sarıyla işaretlenmiş kontrol edilecek ürün."
              class="w-full rounded-sheet border border-rule shadow-pop"
              fetchpriority="high"
            >
            <img
              src="/screenshots/menu-vitrin.jpg"
              width="780"
              height="1688"
              alt="Aynı menü müşterinin telefonunda, Vitrin temasıyla."
              class="absolute -bottom-8 -left-4 hidden w-[28%] rounded-[14px] border-4 border-graphite shadow-pop sm:block lg:-left-10"
            >
          </div>
        </div>
      </section>

      <!-- Worked example: paper menu photo, then the menu made from it -->
      <HomeDemoMenu />

      <!-- How it works -->
      <section id="nasil" aria-labelledby="nasil-title" class="scroll-mt-4 bg-carbon py-16 lg:py-24">
        <div class="mx-auto max-w-6xl px-4 md:px-8">
          <h2 id="nasil-title" class="font-condensed text-h1">
            Nasıl çalışır?
          </h2>
          <p class="measure mt-2 text-graphite-2">
            Dört adım. Okumayı Menüle yapar; size kontrol etmek kalır.
          </p>

          <ol class="mt-12 space-y-16 lg:space-y-24">
            <li
              v-for="(step, i) in steps"
              :key="step.title"
              class="lg:grid lg:items-center lg:gap-12"
              :class="i % 2 === 1 ? 'lg:grid-cols-[minmax(0,7fr)_minmax(0,4fr)]' : 'lg:grid-cols-[minmax(0,4fr)_minmax(0,7fr)]'"
            >
              <div :class="i % 2 === 1 && 'lg:order-2'">
                <span class="font-condensed text-h1 text-ink tabular-nums">{{ i + 1 }}</span>
                <h3 class="mt-1 font-condensed text-h2">
                  {{ step.title }}
                </h3>
                <p class="measure mt-2 text-graphite-2">
                  {{ step.text }}
                </p>
              </div>
              <img
                :src="step.img"
                :width="step.w"
                :height="step.h"
                :alt="step.alt"
                loading="lazy"
                class="mt-6 w-full rounded-sheet border border-rule bg-paper lg:mt-0"
                :class="i % 2 === 1 && 'lg:order-1'"
              >
            </li>
          </ol>
        </div>
      </section>

      <!-- Features -->
      <section aria-labelledby="ozellik-title" class="border-t border-rule py-16 lg:py-24">
        <div class="mx-auto max-w-6xl px-4 md:px-8">
          <h2 id="ozellik-title" class="font-condensed text-h1">
            Neler yapabilirsiniz?
          </h2>
          <dl class="mt-10 grid gap-x-12 md:grid-cols-2">
            <div v-for="f in features" :key="f.title" class="border-t border-rule py-5">
              <dt class="text-item font-semibold">
                {{ f.title }}
              </dt>
              <dd class="measure mt-1 text-graphite-2">
                {{ f.text }}
              </dd>
            </div>
          </dl>
        </div>
      </section>

      <!-- Regulation -->
      <section id="yonetmelik" aria-labelledby="yonetmelik-title" class="scroll-mt-4 bg-carbon py-16 lg:py-24">
        <div class="mx-auto grid max-w-6xl gap-10 px-4 md:px-8 lg:grid-cols-[minmax(0,5fr)_minmax(0,7fr)] lg:gap-16">
          <div>
            <h2 id="yonetmelik-title" class="font-condensed text-h1">
              Yeni yönetmeliğe hazır
            </h2>
            <p class="measure mt-3 text-graphite-2">
              Restoran ve kafeler artık her ürünün içeriğini, alerjenlerini ve kalorisini müşteriye göstermek zorunda.
              Bilgi karekodla (QR) da verilebilir: Menüle'de her ürünün altında görünür.
            </p>
            <ul class="measure mt-6 space-y-3">
              <li class="border-l-[3px] border-ink pl-3">
                <span class="font-semibold">14 alerjen</span>
                <span class="text-graphite-2"> glüten, süt, yumurta, kuruyemiş, susam ve diğerleri, işaretleyerek</span>
              </li>
              <li class="border-l-[3px] border-ink pl-3">
                <span class="font-semibold">İçindekiler ve kalori</span>
                <span class="text-graphite-2"> porsiyon başına kcal, ürünün altında</span>
              </li>
              <li class="border-l-[3px] border-ink pl-3">
                <span class="font-semibold">Yapay zekâ taslağı</span>
                <span class="text-graphite-2"> eksikler tek tuşla tahmin edilir; siz onaylayana kadar menüde görünmez</span>
              </li>
            </ul>
          </div>

          <div>
            <table class="w-full border-collapse text-left">
              <caption class="mb-3 text-left text-item font-semibold">
                Uyum tarihleri
              </caption>
              <thead>
                <tr class="border-b border-graphite text-small text-graphite-2">
                  <th scope="col" class="py-2 pr-4 font-semibold">
                    İşletme
                  </th>
                  <th scope="col" class="py-2 pr-4 font-semibold">
                    Bilgi
                  </th>
                  <th scope="col" class="py-2 font-semibold whitespace-nowrap">
                    Son tarih
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="d in deadlines" :key="d.who + d.what" class="border-b border-rule align-top">
                  <td class="py-3 pr-4">
                    {{ d.who }}
                  </td>
                  <td class="py-3 pr-4 text-graphite-2">
                    {{ d.what }}
                  </td>
                  <td class="py-3 font-semibold whitespace-nowrap tabular-nums">
                    {{ d.when }}
                  </td>
                </tr>
              </tbody>
            </table>
            <p class="measure mt-4 text-small text-graphite-2">
              Kaynak: Türk Gıda Kodeksi Gıda Etiketleme ve Tüketicileri Bilgilendirme Yönetmeliği ve Tarım ve Orman Bakanlığı
              toplu tüketim yerleri kılavuzu (revizyon 10.03.2026). Bilgilendirme amaçlıdır, hukuki danışmanlık değildir;
              güncel hâlini Bakanlıktan ya da odanızdan kontrol edin.
            </p>
          </div>
        </div>
      </section>

      <!-- Phone -->
      <section aria-labelledby="telefon-title" class="py-16 lg:py-24">
        <div class="mx-auto grid max-w-6xl items-center gap-10 px-4 md:grid-cols-[minmax(0,7fr)_minmax(0,4fr)] md:px-8">
          <div>
            <h2 id="telefon-title" class="font-condensed text-h1">
              Tezgâhın başından yönetin
            </h2>
            <p class="measure mt-3 text-graphite-2">
              Panel telefonda da tam çalışır. Fotoğrafı telefonun kamerasıyla çekin, fiyatı müşteri beklerken değiştirin.
              Bilgisayara ihtiyacınız yok.
            </p>
          </div>
          <img
            src="/screenshots/05-panel-telefon.png"
            width="780"
            height="1688"
            alt="Menüle paneli telefonda: menü adresi, fotoğraf yükleme ve kontrol edilecek ürünler."
            loading="lazy"
            class="mx-auto w-[64%] max-w-[300px] rounded-[18px] border-[5px] border-graphite md:w-full"
          >
        </div>
      </section>

      <!-- FAQ -->
      <section id="sss" aria-labelledby="sss-title" class="scroll-mt-4 border-t border-rule py-16 lg:py-24">
        <div class="mx-auto max-w-3xl px-4 md:px-8">
          <h2 id="sss-title" class="font-condensed text-h1">
            Sık sorulanlar
          </h2>
          <div class="mt-8 border-b border-rule">
            <details v-for="f in faqs" :key="f.q" class="group border-t border-rule">
              <summary class="flex min-h-14 cursor-pointer list-none items-center justify-between gap-4 py-3 text-item font-semibold [&::-webkit-details-marker]:hidden">
                {{ f.q }}
                <span aria-hidden="true" class="text-h2 font-normal text-ink transition-transform group-open:rotate-45">+</span>
              </summary>
              <p class="measure pb-5 text-graphite-2">
                {{ f.a }}
              </p>
            </details>
          </div>
        </div>
      </section>

      <!-- Closing call -->
      <section class="bg-ink py-16 text-paper lg:py-20">
        <div class="mx-auto max-w-6xl px-4 md:px-8">
          <h2 class="font-condensed text-h1 md:text-display">
            Kâğıt menünüz yeter.
          </h2>
          <p class="measure mt-3 text-ink-wash">
            Hesabınızı açın, menünüzün fotoğrafını yükleyin, bugün masalara QR kodu koyun.
          </p>
          <NuxtLink
            to="/kayit"
            class="mt-8 inline-flex h-12 items-center rounded-control bg-paper px-5 text-button text-ink hover:bg-ink-wash"
          >
            Ücretsiz başla
          </NuxtLink>
        </div>
      </section>
    </main>

    <footer class="border-t border-rule">
      <div class="mx-auto flex max-w-6xl flex-wrap items-center gap-x-6 gap-y-2 px-4 py-8 text-small text-graphite-2 md:px-8">
        <span class="font-condensed text-wordmark text-graphite">Menüle</span>
        <span>Restoranlar için QR menü</span>
        <span class="md:ml-auto">© 2026 Menüle</span>
      </div>
    </footer>
  </div>
</template>
