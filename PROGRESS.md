# İlerleme notları

Kullanım ve dosya rehberi `README.md` içindedir. Bu dosya projenin nerede olduğunu ve sırada ne
olduğunu tutar. Her çalışma oturumunun sonunda güncellenir.

Bu not 2026-11-03'te sonradan yazıldı. Geliştirme tek bir commit'te (`8c6b76b`) toplandığı ve o
oturumun kaydı bu makinede olmadığı için geçmiş adımlar ve alınan kararlar burada yok. Aşağıdakiler
yalnızca koddan ve test çıktısından doğrulanmış bilgilerdir.

## Şu anki durum (2026-11-03, MATLAB R2026b)

- Doom biçimindeki WAD haritaları saf MATLAB ile oynanıyor: BSP görüntü, silahlar, canavarlar, kapı,
  asansör, zemin, ışınlanma ve bölüm geçişi var.
- Varsayılan veri Freedoom 0.13.0 (36 harita).
- Dört test takımı da geçiyor: `wd_selftest`, `wd_doortest`, `wd_combattest`, `wd_maptest`.
- Görüntü: E1M1'de kare başına 7,5 ms.
- En yavaş oyun mantığı: E4M7'de tic başına yaklaşık 14 ms (bütün canavarlar uyanıkken).
- Çizgi özellikleri: 2929 çizginin 2584'ü işleniyor (%88).
- Çıkışa yol bulunan haritalar: 36 haritanın 35'i.

## Açık konular

### 1. E2M6'da çıkışa giden yol bulunamıyor (nedeni henüz bilinmiyor)

`wd_maptest`, çıkışın 36 haritanın 35'inde erişilebilir olduğunu raporluyor. Takılan harita listesi
testte sabit: liste iyileşse de kötüleşse de test kalır ve bilinçli güncellenmesi gerekir.

E2M6'nın bitirilemediği kanıtlanmış değil. Denetim 393 sektörün 115'ine ulaşıyor ve hiç anahtar alamıyor.
Şimdiye kadar bakılanlar:

- Ulaşılan alandaki düğmeler (ör. 212, 297, 618) yalnızca kapalı odaları açıyor veya uzaktaki sektörleri
  hareket ettiriyor. Çıkış yolu açmıyorlar.
- 96 birime kadar geçişler tarandı. Yakın adayların hepsi kapalı kapılar veya alçak geçitler.
- Üç anahtarın da yolu ulaşılamayan düğmelere bağlı: mavi için 1041 (sektör 188), sarı için 1297
  (sektör 231), kırmızı için 870 (sektör 154).
- Oyuncunun kullanabileceği teleportların hepsi ulaşılamayan sektörlerde.
- Henüz bakılmadı: başlangıç odasındaki -56'lık çukur (sektör 373, 381), canavarların çalıştırdığı
  çizgiler (ör. 88) ve haritanın başka bir motorda nasıl oynandığı.

Çözülen yedi harita:

| Harita | Sorun neredeydi | Ayrıntı | Doğrulama |
|---|---|---|---|
| E3M2 | Motor, düzeltildi | Sektör 75 ile 74 arasında 33 birim, aradaki zemin daha alçak. `wd_move` yüksekliği merkez noktadan okuduğu için oyuncu çukura düşüp takılıyordu | Gerçek `wd_move` |
| E4M8 | Motor ve denetim | Sektör 273 ile 272 arasında 32 birim, aynı sorun. Ayrıca iki düğme aynı zemini 32'şer yükseltiyor, denetim bunları toplamıyordu | Gerçek `wd_move` ve `wd_specials` |
| E3M7 | Denetim | Merdivenin iki basamağı yalnızca köşede buluşuyor. Motor zaten geçiyordu | Gerçek `wd_move` |
| E4M3 | Denetim | Düğme, geçilemeyen bir çizginin arkasındaki oyukta. Motor zaten basabiliyordu | Gerçek `wd_specials` |
| E3M3 | Denetim | Anahtar kaidesini indiren düğme, oyuncunun sığmadığı ince bir kırmızı kapının arkasında. İlk basış kapıyı açar, ikincisi içinden düğmeye yetişir. Denetim tek kullanımlık çizgilerin silindiğini saymıyordu | Gerçek `wd_specials` |
| E3M4 | Denetim | Sarı anahtara giden merdivende 56 birimlik koşarak atlama var | Gerçek `wd_move`: 35 kare/saniyede koşarak 9'da 9, yürüyerek 9'da 0 |
| E1M7 | Denetim | Sarı anahtar baklava biçimli bir kaidede. Oyuncu kaideye çıkamıyor, ama alma kuralı eksenlere paralel bir kare (±36) olduğu için köşeden yetişiyor | Gerçek `wd_move` ve `wd_combat` |

Motor düzeltmesi: basamak artık ayaktan ölçülüyor, gövde değdiği en yüksek zeminde duruyor, düşüş
yerçekimiyle hızlanıyor. Bu geçişlerin testi var, ama haritaların baştan sona oynanışı test edilmedi.

Elenen olasılık: uzaktan vurulan çizgileri her zaman çalışır saymak hiçbir haritayı tek başına çözmedi.

### 2. İşlenmeyen çizgi özellikleri

| Özellik | Çizgi | Harita |
|---|---|---|
| 48 | 327 | 20 |
| 13 | 7 | 3 |
| 12 | 6 | 2 |
| 35 | 3 | 2 |
| 138 | 1 | 1 |
| 141 | 1 | 1 |

`README.md` nadir çizgiler olarak 9, 30, 96 ve 141'i sayıyor. Test ise Freedoom haritalarında yukarıdaki
listeyi veriyor, 9, 30 ve 96 bu listede yok. README'deki liste doğrulanmalı.

### 3. Henüz olmayan özellikler

- Ses ve müzik
- Hareketli duvar dokuları ve ışık efektleri
- Canavarların birbirine dönmesi ve parçalanarak ölme
- Görünmezlik, harita ve ışık güçlendirmelerinin etkisi

## Sıradaki adımlar

1. Yeni hareketi elle oynayarak denemek: kenardan düşme, asansör, basamaklar. Önce `oyna E3M2`.
2. E2M6: yukarıda "henüz bakılmadı" diye yazılanlar.
3. Kare hızı: E3M4 atlaması `wd_move` kare hızına bağlı. 35 kare/saniyede koşarak 9'da 9 geçiyor, 25'te
   9'da 6. Oyun yavaş çalışırsa atlama zorlaşır. Hareketi sabit 35 Hz adımlarla çalıştırmak bunu çözer.
4. Koşu hızı: oyuncu saniyede 500 birim gidiyor, Doom'da yaklaşık 583 (bu sayı hatırladığım değer,
   kaynaktan doğrulanmadı). Koşarak atlama gereken yerlerde fark önemli olabilir.
5. Özellik 48 (hareketli duvar): en yaygın eksik, 20 haritada görünüyor.

## Depo notları

- `.claude-flow/` ve `.swarm/` araçların ürettiği klasörlerdir ve `.gitignore` içinde değiller.
  Commit ederken `git add .` kullanmayın.

## Günlük

- **2026-11-03:** `PROGRESS.md` oluşturuldu, dört test takımı çalıştırıldı, açık konular yazıldı. Kod
  değişmedi.
- **2026-11-03:** Takılan haritalar incelendi, 8'den 6'ya indi. `wd_move` düzeltildi (E3M2), `wd_maptest`
  denetimine gerçek düğme erişimi ve 33 birimlik geçiş eklendi, takılan harita listesi teste bağlandı.
  Dört test takımı geçiyor. Hareket elle oynanarak denenmedi.
- **2026-11-03:** E3M7 ve E4M8 çözüldü, takılan harita sayısı 4'e indi. Denetime köşe geçişi, birikmeli
  zemin yükselişi ve çizgi ortası taraması eklendi. E4M8 testi `wd_move`'daki asansör kuralında yeni bir
  hata yakaladı (oyuncu kenardayken çukura iniyordu), düzeltildi. Dört test takımı geçiyor. Hâlâ elle
  oynanarak denenmedi.
- **2026-11-03:** E1M7 çözüldü, takılan harita sayısı 3'e indi. Denetimin `canTouch` kuralı oyunun gerçek
  alma kuralıyla değiştirildi. Motor kodu değişmedi. Dört test takımı geçiyor. Hâlâ elle oynanarak denenmedi.
- **2026-11-03:** E3M3 ve E3M4 çözüldü, yalnızca E2M6 kaldı. Denetime tek kullanımlık çizgilerin silinmesi ve
  56 birime kadar düşüşlü geçiş eklendi. Motor kodu değişmedi. E2M6 incelendi, neden bulunamadı. Dört test
  takımı geçiyor. Hâlâ elle oynanarak denenmedi, hiçbir harita baştan sona otomatik de oynatılmadı.
- **2026-11-03:** MATLAB Online'da `wd_loadwad` "Index exceeds array bounds" verdi: dosya açıldı ama içinden 4
  bayt bile okunamadı, büyük ihtimalle Drive'daki WAD boş veya eksik (doğrulanmadı). Çok küçük dosya için açık bir
  hata mesajı eklendi. Oyun MATLAB Online'da henüz çalıştırılıp denenmedi.
