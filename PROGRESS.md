# İlerleme notları

Kullanım ve dosya rehberi `README.md` içindedir. Bu dosya projenin nerede olduğunu ve sırada ne
olduğunu tutar. Her çalışma oturumunun sonunda güncellenir.

Bu not 2026-11-03'te sonradan yazıldı. Geliştirme tek bir commit'te (`8c6b76b`) toplandığı ve o
oturumun kaydı bu makinede olmadığı için geçmiş adımlar ve alınan kararlar burada yok. Aşağıdakiler
yalnızca koddan ve test çıktısından doğrulanmış bilgilerdir.

Depoda iki motor var. Aşağıda önce `vanilla/` (asıl yön), sonra eski motor `port/` anlatılıyor.

## vanilla/: C kaynağından birebir port (2026-11-08)

`linuxdoom-1.10` kaynağının satır satır MATLAB çevirisi: 55 C dosyası için 55 klasör, 535 `.m`
dosyası. Ayrıntılar `vanilla/README.md`, çeviri kuralları `vanilla/CONVENTIONS.md` içinde.
5 Kasım'da yazıldı, 8 Kasım'da `5eac475` ile commit edildi. O oturumun kaydı bu makinede yok.

Testler referans programı `matlab-doom` klasörünün yanındaki `matlab-doom-ref` klasöründe arar. Bu klasör depoda yoktur.
2026-11-08'de testlerin hepsi geçti:

| Test | Sonuç |
|---|---|
| `vd_demotest` | demo1, demo2 ve demo3 için 5026, 3836 ve 2134 tic C ile aynı, saniyede 550-840 tic |
| `vd_rendertest` | demo1'de 10 kare, 0 piksel fark. Kare başına 2,9 ms, en yavaşı 315 ms |
| `vd_hudtest` | Durum çubuğu, `hudkeys` (379 kare) ve `deathkeys` (1579 kare) aynı |
| `vd_gametests` | 23 senaryo aynı: menü, kayıt ve yükleme, bölüm sonu, finale, Freedoom E2M8/E3M8/E4M1/E2M9 |
| `vd_soundtrace` | Üç demoda 732, 441 ve 276 ses aynı. Argümanla çalışır: `vd_soundtrace('C:\yol\matlab-doom-ref\trace\sound')` |
| `vd_soundtest`, `vd_musictest`, `vd_windowtest` | Geçti. Ekrana çizim medyan 4,8 ms |

Bazı senaryolarda birkaç pikselde fark var. Bunlar, C'nin ayırmadığı bellekten okuduğu piksellerdir ve
test bunları bilerek kabul ediyor (bkz. `vanilla/README.md`).

Doğrulanmayanlar: gerçek klavye ve fareyle oynamak, sesi kulakla dinlemek, Doom 2 yolları, tam sürümün
sonraki bölümleri, DOS 1.9 ile karşılaştırma. Ağ kodu çevrilmedi.

Sıradaki adımlar:

1. Elle oynamak: `play_vanilla -warp 1 1`. Tuşları, fareyi ve sesi denemek.
2. Kare süresini gerçek oyunda ölçmek. Testteki 2,9 ms ortalama, ama en yavaş kare 315 ms.
3. Doom 2 ve tam sürüm bölümlerini referansa karşı test etmek (`doomu.wad` referans klasöründe var).
4. `port/`'u dondurup dondurmamaya karar vermek.

## port/: eski motor, durum (2026-11-03, MATLAB R2026b)

- Doom biçimindeki WAD haritaları saf MATLAB ile oynanıyor: BSP görüntü, silahlar, canavarlar, kapı,
  asansör, zemin, ışınlanma ve bölüm geçişi var.
- Varsayılan veri Freedoom 0.13.0 (36 harita).
- Dört test takımı da geçiyor: `wd_selftest`, `wd_doortest`, `wd_combattest`, `wd_maptest`.
- Görüntü: E1M1'de kare başına 7,5 ms.
- En yavaş oyun mantığı: E4M7'de tic başına yaklaşık 14 ms (bütün canavarlar uyanıkken).
- Çizgi özellikleri: 2929 çizginin 2584'ü işleniyor (%88).
- Çıkışa yol bulunan haritalar: 36 haritanın 36'sı (iyimser denetim, bkz. Açık konular).

## Açık konular

### 1. Haritaların baştan sona oynanışı çoğunlukla doğrulanmadı

`wd_maptest` her 36 haritada çıkışa bir yol buluyor ve bulamazsa test kalıyor. Ama bu denetim iyimser:
canavarları yok sayıyor ve kritik geçişleri tek tek sınıyor.

`port/tests/wd_playtest.m` oyuncuyu yalnızca gerçek oyun çağrılarıyla kare kare yürüten bir bot. İlk tam
çalıştırmada (harita başına 400 sn sınırı, canavarsız, oyuncu ölümsüz):

| Sonuç | Harita | Hangileri |
|---|---|---|
| Çıkışa yürüdü | 3 | E1M1, E1M8, E3M1 |
| Boss kuralı bitirdi, yürümedi | 2 | E2M8, E3M8 |
| Takıldı veya süresi doldu | 31 | Geri kalanı |

Bu 31 harita oyun hatası anlamına gelmiyor, nedenleri henüz incelenmedi. Görülen bot sorunları: aramanın
yavaş olması, bazı haritalarda hareketli sektörleri beklerken oyun saatinde binlerce saniye harcaması
(ör. E4M4), ve tek bir arama yönüyle kaçırılan hassas geçişler. E2M8 ve E3M8 ilk çalıştırmada yanlışlıkla
`exit` yazıyordu, düzeltildi ama düzeltmeden sonra tüm liste yeniden çalıştırılmadı.

Çözülen sekiz harita:

| Harita | Sorun neredeydi | Ayrıntı | Doğrulama |
|---|---|---|---|
| E3M2 | Motor, düzeltildi | Sektör 75 ile 74 arasında 33 birim, aradaki zemin daha alçak. `wd_move` yüksekliği merkez noktadan okuduğu için oyuncu çukura düşüp takılıyordu | Gerçek `wd_move` |
| E4M8 | Motor ve denetim | Sektör 273 ile 272 arasında 32 birim, aynı sorun. Ayrıca iki düğme aynı zemini 32'şer yükseltiyor, denetim bunları toplamıyordu | Gerçek `wd_move` ve `wd_specials` |
| E3M7 | Denetim | Merdivenin iki basamağı yalnızca köşede buluşuyor. Motor zaten geçiyordu | Gerçek `wd_move` |
| E4M3 | Denetim | Düğme, geçilemeyen bir çizginin arkasındaki oyukta. Motor zaten basabiliyordu | Gerçek `wd_specials` |
| E3M3 | Denetim | Anahtar kaidesini indiren düğme, oyuncunun sığmadığı ince bir kırmızı kapının arkasında. İlk basış kapıyı açar, ikincisi içinden düğmeye yetişir. Denetim tek kullanımlık çizgilerin silindiğini saymıyordu | Gerçek `wd_specials` |
| E3M4 | Denetim | Sarı anahtara giden merdivende 56 birimlik koşarak atlama var | Gerçek `wd_move`: 35 kare/saniyede koşarak 9'da 9, yürüyerek 9'da 0 |
| E2M6 | Motor | Kırmızı anahtar ve haritanın çoğu 124 birimlik bir hendeğin ötesinde, koşarak atlanıyor. Oyuncu Doom'dan yavaştı (500 yerine 583 birim/sn) ve düşüşe bir tic erken başlıyordu | Gerçek `wd_move`: koşarak 7'de 7, yürüyerek 7'de 0 |
| E1M7 | Denetim | Sarı anahtar baklava biçimli bir kaidede. Oyuncu kaideye çıkamıyor, ama alma kuralı eksenlere paralel bir kare (±36) olduğu için köşeden yetişiyor | Gerçek `wd_move` ve `wd_combat` |

Motor düzeltmesi: basamak artık ayaktan ölçülüyor, gövde değdiği en yüksek zeminde duruyor, düşüş
Doom'daki gibi hızlanıyor (tic başına 0, 2, 3, 4...), yürüme ve koşu hızları Doom'un değerleri (292 ve 583
birim/sn; 583 kaynaklardan, 292 ondan türetildi). Bu geçişlerin testi var, ama haritaların baştan sona oynanışı test edilmedi.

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

0. canitrundoom.org "ilk bölüm tamamlandı" işareti: E1M1'i hilesiz oynayıp `demovideo` ile videoya çevirmek ve
   zvolchak/can-it-run-doom#318'e yorum olarak yazmak (ayrıntı: günlükteki son madde).
1. Sesi kulakla kontrol etmek: `play_port E1M1`. Test yalnızca çalmanın başladığını ölçüyor, sesi duyamıyor.
2. `wd_playtest`: takılan haritaları incelemek, önce botun sınırlarını gidermek (E3M6, E4M6 ve E1M2 gibi
   hızlı takılanlardan başlayarak), sonra kalan oyun hatalarını ayırmak.
3. Yeni hareketi elle denemek: kenardan düşme, asansör, basamaklar, koşu hızı. `play_port E2M6`.
4. Doom'da hızlanma var, bizde hız anında tam değerine çıkıyor. Atlama öncesi kısa koşu mesafeleri Doom'da
   daha zor olabilir, bizde bu fark ölçülmedi.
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
- **2026-11-03:** E2M6 çözüldü, gerçek motor hatasıydı: hız ve düşüş Doom'a göre eksikti. `wd_selftest`'in
  duvar kontrolü de değişti: eski hali ortak çizgisiz sektöre geçişi hata sayıyordu, yenisi geçilemez çizgileri ve
  24 birimden yüksek basamakları doğrudan sınıyor (çarpışması kapatılmış kopyada 10. adımda yakaladı). Kare
  hızı ölçümü: E2M6 hendeği 15-60 kare/sn arası 17'de 17. Dört test takımı geçiyor. Elle oynanarak denenmedi.
- **2026-11-03:** Ses ve müzik eklendi. Efektler ve MIDI müzik WAD'dan okunuyor, MATLAB'in Java'sı ile çalıyor
  (toolbox gerekmiyor); Java sesi yoksa oyun sessiz çalışır. Oyun ses isteklerini `W.sfx` kuyruğuna yazıyor, ana
  döngü boşaltıyor. Ses başlatma medyan 0,27 ms, nadiren 236 ms'ye kadar sıçrıyor. MATLAB Online'da denenmedi. Sesler
  kulakla dinlenmedi. Ayrıca `wd_playtest` eklendi.
- **2026-11-08:** `vanilla/` (5 Kasım'da yazılmış, commit edilmemişti) `port/vanilla` dalına commit edildi
  (`5eac475`). `.claude-flow/` ve `.swarm/` `.gitignore`'a eklendi. vanilla testlerinin hepsi geçti, sonuçlar
  yukarıda. Bu notun port/ bölümü 3 Kasım'dan beri güncellenmedi: `b068e98` (menüler, zorluk seviyeleri,
  automap, kayıtlar, infighting, harita animasyonu) ve `a2460b6` (bot düzeltmesi) burada anlatılmıyor.
- **2026-12-02:** Depo GitHub'da herkese açık. Bütün `.m` dosyalarına ve referans araçlarına GPL v2 başlığı
  eklendi (yalnızca yorum), `port/` ve `raycaster/` da GPL v2 oldu, README'ye marka notu kondu. README'deki
  "port/ C kaynağından türemedi" cümlesi doğrulanmadığı için kaldırıldı.
- **2026-12-02:** Belgelerdeki ve `vd_refrun`'daki kişisel yollar kaldırıldı. `.bat` dosyaları MATLAB'ı önce
  PATH'te, sonra `Program Files` içinde arıyor.
- **2026-12-05:** canitrundoom.org projeyi listeledi. "İlk bölüm tamamlandı" işareti için E1M1'in videoda
  bitirilmesi isteniyor. `vanilla/demovideo.m` eklendi: `-record` ile kaydedilen demoyu pencere ve saat olmadan
  oynatıp her tic'i bir kare olarak MP4'e yazıyor (35 kare/sn, ses yok). Bunun için `I_FinishUpdate`'e kare yakalama
  kancası eklendi; oyun mantığı değişmedi. Sınandı: DEMO1 videosu (5066 kare, 101 sn'de), sahte saatle kaydedilen
  400 tic'lik demo oynatmada aynı konum, can ve mermiyle bitti. `vd_demotest`, `vd_windowtest`, `vd_hudtest`
  geçti. `tests/keys/exit_e1m1.txt` hileyle (duvardan geçme) yapıldığı için video için kullanılmadı. E1M1'i
  baştan sona oynayan gerçek bir kayıt henüz yok: elle oynanması gerekiyor.
- **2026-12-05:** `demovideo` artık sesi de yazıyor. Yeni `d.snd_capture` modunda oyunun karıştırıcısı cihaz olmadan
  çalışıyor ve her kare için 315 örnek veriyor; karıştırma `I_MixSound`'a taşındı, hoparlör yolu da onu kullanıyor.
  Müzik çağrıları kare numarasıyla kaydediliyor, Java'nın yazılım synth'i (`openStream`) bunları çevrimdışı çalıyor.
  ffmpeg varsa ses MP4'e gömülüyor, yoksa yanına WAV yazılıyor. Bu makinede ffmpeg yok, gömme denenmedi. DEMO1:
  144,7 sn WAV, müzik kare 0'da başlıyor, ilk 1500 karenin 1363'ünde efekt var. Sesler kulakla dinlenmedi.
  `vd_soundtest`, `vd_musictest`, `vd_soundtrace`, `vd_demotest`, `vd_windowtest` geçti.
- **2026-12-05:** ffmpeg 9.1 kuruldu (winget, Gyan.FFmpeg). `demovideo` ffmpeg'i PATH'te bulamazsa kayıt defterindeki
  kullanıcı PATH'ine de bakıyor (kurulumdan önce açılmış MATLAB için). DEMO1 sesli MP4: H.264 640x480 35 kare/sn ve
  AAC 44100 Hz, ikisi de 144,7 sn, 18,7 MB (480, 25 ayarı; ses dahil saniyede yaklaşık 0,13 MB).
- **2026-12-05:** Başlatıcılar İngilizce adlandırıldı: `oyna_orijinal.bat` → `play_vanilla.bat`, `oyna.bat` → `play_port.bat`;
  içlerindeki Türkçe açıklama ve hata mesajı da İngilizce oldu. README'ler ve `doom_commandline.m` güncellendi.
- **2026-12-05:** Video bulanıktı ve görüntü küçüktü. `demovideo` artık kareleri ffmpeg'e (x264, `-tune animation`)
  boru ile veriyor; pikseller önce tam katlarla keskin büyütülüyor (1280x1000), sonra 4:3'e iniyor. Videoda görünüm
  tam boyut (`ScreenBlocks` 10, oyunu değiştirmez), sağ üstte Doom yazı tipiyle "MATLAB R2026B" (`Label`). Seçenekler
  Ad=Değer oldu: `Height`, `Crf`, `ScreenBlocks`, `Label`, `Wad`. DEMO1: varsayılan 1280x960 138 MB, `Height=480, Crf=30`
  11,4 MB; kareler gözle kontrol edildi.
- **2026-12-05:** PR #4 (`demovideo`, ses, başlatıcı adları) `main`'e birleşti (`540cda9`). Birleşmiş dallar
  (`port/vanilla`, `feature/menu-automap-saves`, `fix/map-reachability`) yerelde ve GitHub'da silindi, depoda yalnızca
  `main` var. canitrundoom videosu hâlâ yok. Yapılacaklar: E1M1'i hilesiz oynayıp kaydetmek
  (`play_vanilla -warp 1 1 -record run`, bitince q), `demovideo('..\saves\run.lmp', Height=480, Crf=30)`, videoyu
  YouTube'a ya da doğrudan issue #318'deki yoruma yüklemek (GitHub ücretsiz hesapta video sınırı 10 MB).
