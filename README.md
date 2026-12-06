# YZM379 — Yazılım Mühendisliği için Yenilik Algoritması

[![CI](https://github.com/mrtynk/yzm379-yenilik-algoritmasi/actions/workflows/ci.yml/badge.svg)](https://github.com/mrtynk/yzm379-yenilik-algoritmasi/actions/workflows/ci.yml)

Ruby 3.4 ile yazılmış terminal uygulaması; insan seçimini gerçek bir System 1 karar modeli olan Google `gemini-decision-1` olasılıklarıyla karşılaştırır ve TRIZ çelişki yaklaşımıyla oyunlaştırılmış karne üretir.

## Kurulum ve çalıştırma

Gereksinimler: Ruby 3.4 ve Google AI Studio'dan bir Gemini API anahtarı. Anahtar repoya yazılmaz.

```sh
export GEMINI_API_KEY="..."
ruby yenilik.rb
```

Windows PowerShell:

```powershell
$env:GEMINI_API_KEY="..."
ruby yenilik.rb
```

Testler ağ kullanmaz ve fake HTTP yanıtıyla çalışır:

```sh
ruby -Itest test/all_test.rb
```

## Dört adımlı akış

1. Kullanıcı yazılım mühendisliği niyetini serbestçe yazar.
2. Kullanıcı sabit problem kümesinden seçim yaparken Decisions API aynı kümeden olasılık dağılımı üretir; model sonucu henüz gösterilmez.
3. Kullanıcı negatif etkiyi ve TRIZ çözüm desenini seçer; model de aynı kapalı seçeneklerden bağımsız seçim yapar.
4. Karne; modelin ilk iki olasılığını, kullanıcının seçimini, ceza puanını ve gerçek API gecikmesini karşılaştırır.

Her kümede `other` bulunur. Kullanıcı veya model `other` seçerse sistem bunu kesin cevap gibi otomatikleştirmez; insan analizi uyarısı ve ek ceza ile **fail-closed** davranır. Program birden fazla senaryoyu arka arkaya çalıştırabilir.

## Fortune 500 + TypeSafe Jev: doğrulanmış kullanım senaryosu

### Şirket ve kanıt

**Workday**, Fortune'un 3 Haziran 2026 verisinde **Fortune 500 sıra 430** şirketidir. Fortune profili 2026 mali yılı için 9,552 milyar dolar gelir bildirir.

Workday'in 13 Ekim 2026 tarihli resmî duyurusuna göre yeni Workday Home/Sana deneyimi **TypeSafe AI Jev tarafından desteklenmektedir**. Jev; kullanıcının görevi ve bağlamına göre form, takvim, onay kartı, görselleştirme gibi doğru etkileşim yüzeyini gerçek zamanda seçerek gereksiz tıklamaları azaltır. Örneğin maaş sorusunda tutar/tarih, toplantıda canlı takvim, izin isteğinde uygun tarih seçici gösterilir.

### Hangi problemi çözüyor, neden generative LLM değil?

Problem, kullanıcının onlarca sabit ekran ve ajan arasında gezinmek zorunda kalmasıdır. Buradaki iş uzun metin üretmek değil; mevcut bağlamdan sınırlı bir arayüz/eylem kümesi içinden hızla doğru olanı seçmektir. Workday kaynağı Jev'in dinamik arayüzü gerçek zamanlı kurduğunu doğrular. Google'ın Decisions API teknik açıklaması da bu model sınıfının token token metin üretmek yerine kapalı seçenekleri tek geçişte puanlayıp olasılık döndürdüğünü ve 150–250 ms uçtan uca hedeflediğini açıklar. Bu nedenle **Jev'in LLM yerine seçilme gerekçesi hakkındaki teknik yorumumuz**, kapalı ve düşük gecikmeli UI yönlendirmesinin generative metne ihtiyaç duymamasıdır; Workday'in iç satın alma kararını bildiğimizi iddia etmiyoruz.

Kaynaklar:

- [Fortune — Workday profili ve Fortune 500 sırası](https://fortune.com/company/workday/)
- [Workday resmî duyurusu — Sana/Workday Home, Jev kullanımı](https://en-sg.newsroom.workday.com/2026-10-13-Sana-Is-the-New-Workday-Home-A-Dynamic-Agentic-Experience-Built-to-Finish-the-Work-Not-Just-Answer-Questions)
- [Google DeepMind — Gemini Decisions API ve System 1 çalışma biçimi](https://blog.google/innovation-and-ai/technology/developers-tools/gemini-decisions-api/)
- [Google Codelab — kapalı seçenekler, olasılıklar ve API örnekleri](https://codelabs.developers.google.com/getting-started-with-gemini-decisions-api)

## Örnek karne

```text
┌────────────────── YENILIK KARNESI ──────────────────┐
Problem  Model  82.0% inceleme              | 2.  11.0% bakim              | Sen: inceleme         | -0
         Canli Decision API suresi: 184.7 ms
Celiski  Model  73.0% kalite                | 2.  19.0% teslim_hizi        | Sen: teslim_hizi      | -2
         Canli Decision API suresi: 171.2 ms
Cozum    Model  80.0% kademeli_dogrulama    | 2.  15.0% risk_tabanli       | Sen: risk_tabanli     | -2
         Canli Decision API suresi: 168.8 ms
Puan: 96/100 | Rozet: TRIZ Mimari
Toplam 3 karar suresi: 524.7 ms
└───────────────────────────────────────────────────────┘
```

Bu blok biçim örneğidir; yüzdeler ve süreler canlı çalıştırmada API'den gelir. Generative LLM için gösterilen 5–11 saniye ders referansıdır, bu uygulamanın yaptığı eşzamanlı LLM ölçümü değildir.

## Doğrulanmış canlı Decision API koşusu

6 Aralık 2026 tarihinde Google `gemini-decision-1` ile gerçek bir uçtan uca koşu tamamlandı. API anahtarı çıktıya veya Git geçmişine yazılmadı.

- Niyet: “AI ile çok fazla kod üretiyoruz ve kod inceleme kuyruğu yetişmiyor.”
- Kullanıcı seçimleri: `inceleme` → `kalite` → `kademeli_dogrulama`
- Modelin ilk seçimleri: `%98,1 inceleme` → `%64,7 kalite` → `%50,4 risk_tabanli`
- Ölçülen API süreleri: `603,0 ms`, `629,4 ms`, `3.747,5 ms`
- Üç kararın toplam gerçek süresi: `4.980,0 ms`
- Sonuç: `98/100`, **TRIZ Mimarı**

Üçüncü isteğin 3,7 saniyeye çıkması gizlenmemiştir: 150–250 ms, sağlayıcının hedef/typical uçtan uca açıklamasıdır; ücretsiz katman, ağ ve soğuk bağlantı koşullarında bu koşuda daha yüksek gecikme ölçülmüştür.

## Mimari ve güvenlik

- `lib/yenilik/gemini_decision_client.rb`: Net::HTTP + JSON; anahtar yalnız `ENV.fetch` ile alınır.
- `lib/yenilik/catalog.rb`: problem, çelişki ve çözüm matrisi.
- `lib/yenilik/scorecard.rb`: sıralama tabanlı ceza ve rozet hesabı.
- `test/`: ağsız Minitest sensörleri.
- `AGENTS.md` ve `CLAUDE.md`: agent kuralları ve sembolik bağ.

API başarısızsa uygulama sahte/random karar üretmez; hata verip kapanır. Bu davranış, karar modeli yerine uydurma sonuç sunulmasını engeller.

## Yapamadıklarım / sınırlar

- Workday'in Jev için ölçtüğü gerçek üretim gecikmesi ve maliyeti açıklanmamıştır; uydurulmadı.
- Workday'in Jev'i seçtiği iç değerlendirme veya satın alma tutanağı halka açık değildir. “Neden LLM değil?” bölümü, doğrulanmış ürün davranışı ve resmî karar-modeli teknik özelliklerinden yapılan açık bir mühendislik çıkarımıdır.
- Örnek karne canlı API kanıtı değildir; gerçek sonuç için kullanıcı kendi anahtarıyla `ruby yenilik.rb` çalıştırmalıdır.
