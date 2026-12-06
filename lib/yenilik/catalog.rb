module Yenilik
  module Catalog
    PROBLEMS = {
      hiz: "Uygulama yanit suresi cok yuksek",
      guvenilirlik: "Hatalar ve kesintiler cok sik",
      inceleme: "Kod inceleme kuyrugu darboğaz",
      maliyet: "Altyapi ve model maliyeti cok yuksek",
      bakim: "Kodun degistirilmesi ve bakimi zor",
      other: "Hicbiri / baska bir problem"
    }.freeze

    CONTRADICTIONS = {
      hiz: {
        bellek: "Hiz artarken bellek tuketimi artiyor",
        tutarlilik: "Hiz artarken veri tutarliligi riske giriyor",
        maliyet: "Hiz artarken altyapi maliyeti artiyor",
        gozlemlenebilirlik: "Hiz artarken izlenebilirlik azaliyor",
        other: "Hicbiri / baska bir negatif etki"
      },
      guvenilirlik: {
        hiz: "Ek kontroller yanit suresini uzatiyor",
        karmasiklik: "Dayaniklilik mekanizmalari karmasikligi artiriyor",
        maliyet: "Yedeklilik maliyeti artiriyor",
        teslim_hizi: "Daha cok dogrulama teslimi yavaslatiyor",
        other: "Hicbiri / baska bir negatif etki"
      },
      inceleme: {
        teslim_hizi: "Ayrintili inceleme teslimi yavaslatiyor",
        kalite: "Incelemeyi hizlandirmak kaliteyi dusuruyor",
        odak: "Bildirimler muhendis odagini bozuyor",
        bagimlilik: "Otomasyon dis araca bagimlilik yaratiyor",
        other: "Hicbiri / baska bir negatif etki"
      },
      maliyet: {
        performans: "Maliyet azalirken performans dusuyor",
        kapasite: "Maliyet azalirken kapasite daraliyor",
        guvenilirlik: "Maliyet azalirken yedeklilik azaliyor",
        gelistirici_zamani: "Tasarruf icin daha fazla muhendislik gerekiyor",
        other: "Hicbiri / baska bir negatif etki"
      },
      bakim: {
        teslim_hizi: "Soyutlama ilk teslimi yavaslatiyor",
        karmasiklik: "Genel cozum gereksiz karmasiklik yaratiyor",
        performans: "Katmanlar calisma maliyetini artiriyor",
        ogrenme: "Yeni mimari ogrenme yukunu artiriyor",
        other: "Hicbiri / baska bir negatif etki"
      },
      other: {
        other: "Problem siniflandirilmadi; insan analizi gerekli"
      }
    }.freeze

    SOLUTIONS = {
      bellek: { bolumleme: "Bolumleme", talep_uzerine: "Talep uzerine yukleme", onbellek_siniri: "Sinirli onbellek", gozlem: "Olc ve geri besle", other: "Hicbiri" },
      tutarlilik: { olay_gunlugu: "Olay gunlugu", idempotency: "Idempotent islemler", kademeli_dogrulama: "Kademeli dogrulama", telafi: "Telafi islemi", other: "Hicbiri" },
      maliyet: { kademeli_servis: "Kademeli servis", onbellekleme: "Onbellekleme", asenkron_kuyruk: "Asenkron kuyruk", olcek_kucultme: "Talebe gore olcekleme", other: "Hicbiri" },
      gozlemlenebilirlik: { ornekleme: "Uyarlanabilir ornekleme", asenkron_telemetri: "Asenkron telemetri", iz_korelasyonu: "Iz korelasyonu", butce: "Telemetri butcesi", other: "Hicbiri" },
      hiz: { paralellestirme: "Paralellestirme", onbellekleme: "Onbellekleme", erken_cikis: "Erken cikis", asenkron_kuyruk: "Asenkron kuyruk", other: "Hicbiri" },
      karmasiklik: { soyutlama: "Dar arayuzle soyutlama", modul: "Modullere ayirma", sablon: "Tekrarlanabilir sablon", kademeli_gecis: "Kademeli gecis", other: "Hicbiri" },
      teslim_hizi: { risk_tabanli: "Risk tabanli inceleme", kademeli_yayin: "Kademeli yayin", otomatik_sensör: "Otomatik kalite sensoru", ozellik_bayragi: "Ozellik bayragi", other: "Hicbiri" },
      kalite: { kademeli_dogrulama: "Kademeli dogrulama", risk_tabanli: "Risk tabanli inceleme", esli_ornekleme: "Insan + ajan orneklemesi", geri_alma: "Otomatik geri alma", other: "Hicbiri" },
      odak: { toplu_bildirim: "Bildirimleri toplula", oncelik_kuyrugu: "Oncelik kuyrugu", asenkron_inceleme: "Asenkron inceleme", wip_siniri: "WIP siniri", other: "Hicbiri" },
      bagimlilik: { adaptor: "Degistirilebilir adaptor", yerel_yedek: "Yerel yedek yol", devre_kesici: "Devre kesici", acik_sozlesme: "Acik veri sozlesmesi", other: "Hicbiri" },
      performans: { sicak_yol: "Sicak yolu ayir", profil: "Olcerek optimize et", onbellekleme: "Onbellekleme", bolumleme: "Bolumleme", other: "Hicbiri" },
      kapasite: { kuyruk: "Asenkron kuyruk", geri_basinç: "Geri basinc", yatay_olcek: "Yatay olcekleme", oncelik: "Onceliklendirme", other: "Hicbiri" },
      guvenilirlik: { devre_kesici: "Devre kesici", kontrollu_azalma: "Kontrollu islev azaltma", yedek_yol: "Yedek yol", kademeli_yayin: "Kademeli yayin", other: "Hicbiri" },
      gelistirici_zamani: { otomasyon: "Tekrari otomatiklestir", hazir_sablon: "Hazir sablon", ic_platform: "Ic platform", basitlestirme: "Kapsami basitlestir", other: "Hicbiri" },
      ogrenme: { asamali_sozlesme: "Asamali arayuz", calisan_ornek: "Calisan ornek", karar_kaydi: "Karar kaydi", esli_gecis: "Esli gecis", other: "Hicbiri" },
      other: { other: "Insan analizi gerekli" }
    }.freeze

    module_function

    def contradictions_for(problem)
      CONTRADICTIONS.fetch(problem)
    end

    def solutions_for(contradiction)
      SOLUTIONS.fetch(contradiction)
    end
  end
end
