# MATLAB DOOM

İki motor var. `vanilla/` Doom'un C kaynağından satır satır çevrilen birebir porttur, açıklaması
`vanilla/README.md` içinde, `oyna_orijinal.bat` ile açılır. Bu dosyanın geri kalanı ilk motor olan
`port/` içindir, `oyna.bat` ile açılır.

`vanilla/` ve `COPYING` GNU GPL sürüm 2 lisanslıdır.

Doom biçimindeki WAD dosyalarını saf MATLAB ile oynatan bir motor. Toolbox gerekmez.
Varsayılan oyun verisi Freedoom 0.13.0'dır, lisansı `wad/FREEDOOM-COPYING.txt` içindedir.

## Çalıştırma

```matlab
cd C:\Users\afaru\matlab-doom\port
doomwad                              % başlık ekranı ve menü
doomwad('E2M2')                      % menüsüz, orta zorlukta bir harita
doomwad('', 'C:\yol\DOOM.WAD')       % kendi WAD dosyan, menüyle
```

Windows'ta `oyna.bat` çift tıklanarak da açılır. `oyna E2M2` doğrudan o haritayı başlatır.

| Tuş | İşlev |
|---|---|
| W/S veya Yukarı/Aşağı | ileri, geri |
| A/D | yan yürüme |
| Sol/Sağ veya Q/E | dönme |
| Fare | dönme: pencereye bir kez tıkla, Esc veya Alt fareyi geri verir |
| Shift | koşma |
| Ctrl, F veya sol fare tuşu | ateş |
| 1-7 | silah seçimi |
| Space | kapı, düğme, bölüm sonu ve ölünce devam |
| Tab veya H | harita ekranı |
| + / - | haritayı yakınlaştır, uzaklaştır |
| M | müziği aç, kapat |
| Esc | menü ve duraklatma |

Menüden yeni oyun, zorluk seçimi, kaydetme, yükleme ve çıkış yapılır. Kayıtlar `saves/`
klasörüne yazılır ve yalnızca yapıldıkları WAD dosyasıyla açılır.

## Klasörler

```
matlab-doom/
  wad/          oyun verisi
  vanilla/      C kaynağından çevrilen birebir port
  port/         ilk motor
    tests/      testler
  saves/        kayıtlı oyunlar, ilk kayıtta oluşur
  raycaster/    ilk denememiz olan bağımsız küçük oyun (doom.m)
```

## Kod nerede

| Dosya | Görev |
|---|---|
| `doomwad.m` | Pencere, klavye, fare, ana döngü, menü işlemleri, bölüm geçişi |
| `wd_info.m` | Tüm oyun kuralları tablo halinde: canavar, silah, eşya, harita çizgileri |
| `wd_loadwad.m` | WAD okuyucu: harita, doku, sprite, palet |
| `wd_loadpics.m`, `wd_decodepatch.m` | Menü ve bölüm sonu görselleri, resim çözme |
| `wd_anim.m` | Kendiliğinden değişenler: hareketli dokular, sektör ışıkları, kayan duvarlar |
| `wd_menu.m` | Menü sayfaları, tuşları ve çizimi |
| `wd_intermission.m` | Bölüm sonu sonuçları ve sıradaki bölüm ekranı |
| `wd_automap.m` | Harita ekranı |
| `wd_savegame.m` | Kaydetme ve yükleme |
| `wd_blit.m`, `wd_text.m` | Ekrana resim ve yazı çizme |
| `wd_render.m` | 3B görüntü |
| `wd_hud.m` | Silah görüntüsü ve durum çubuğu |
| `wd_move.m` | Oyuncu hareketi ve çarpışma |
| `wd_specials.m` | Haritanın yaptıkları: kapı, asansör, zemin, ışınlanma, çıkış |
| `wd_combat.m` | Silahlar, eşya toplama, mermiler, canavarlar, hasar |
| `wd_sound.m`, `wd_soundlumps.m` | Ses efektleri ve müzik |
| `wd_nextmap.m` | Sıradaki harita |
| `wd_newworld.m`, `wd_newmover.m` | Bölüm durumu ve hareketli sektör tanımı |
| `wd_sector.m`, `wd_linegeom.m`, `wd_crossed.m`, `wd_teledest.m` | Küçük yardımcılar |

Yeni bir kural eklemek için önce `wd_info.m` dosyasına bakın. Çoğu değişiklik orada bir
satırdır. Örneğin bir çizginin ne yaptığı tek satırla tanımlanır.

## Testler

```matlab
cd C:\Users\afaru\matlab-doom\port\tests
wd_selftest      % harita yükleme, görüntü, duvardan geçmeme
wd_doortest      % kapı, asansör, anahtar, düğme
wd_combattest    % silah, eşya, canavar, hasar
wd_maptest       % çıkış, zemin, ışınlanma, hasar veren zemin, bölüm bitirilebilirliği
wd_soundtest     % ses verisi, oyunun istediği sesler, çalmayı başlatma
wd_gametest      % animasyon, ışık, canavar kavgası, zorluk, menü, harita, kayıt, tuşlarla tüm akış
wd_playtest      % bot haritaları baştan oynar: yavaştır, harita başına dakikalar sürer
```

## Henüz olmayanlar

- Efektlerde sağ-sol ayrımı (ses mesafeyle kısılır, ama yönü yok)
- Parçalanarak ölme
- Görünmezlik ve ışık güçlendirmelerinin etkisi
- Durum çubuğundaki yüzün bakınması, acı çekmesi ve sırıtması
- Ekran erime geçişi, bölüm hikâye yazıları, oyun sonu ekranı
- Hile kodları, demo kaydı, çok oyunculu oyun
- Doom 2 silahı ve canavarları
- Nadir çizgiler: 9, 30, 96 ve 141
