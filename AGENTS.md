# Agent Kuralları

- Ruby 3.4 ve yalnız standart kütüphane ile Minitest kullan.
- `method_missing`, monkey patch, `rand` tabanlı sahte karar veya serbest metin chatbot kullanma.
- API anahtarını yalnız `ENV.fetch("GEMINI_API_KEY")` ile al; dosyaya, teste ve loga yazma.
- Karar modeli yalnız önceden tanımlı seçeneklerden seçim yapmalı ve olasılık dağılımı döndürmeli.
- Tüm seçenek kümelerinde `other` bulunmalı; belirsiz/uygunsuz sonuçta fail-closed davran.
- Ağ çağrılarını testlerde fake istemciyle değiştir; testler internetsiz çalışmalı.
- Değişiklikten önce ve sonra `ruby -Itest test/all_test.rb` çalıştır.
- Bilinmeyen JSON alanlarında sessiz `nil` yerine `fetch` kullan.
