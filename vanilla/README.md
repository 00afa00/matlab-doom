# Doom, kaynak kodundan MATLAB'a çeviri

Bu klasör, id Software'in 1997'de açtığı Doom C kaynağının (`linuxdoom-1.10`) satır satır saf MATLAB
çevirisidir. Toolbox ve MEX gerekmez. Ses ve müzik MATLAB'ın içindeki Java ile çalar. Üst klasördeki
`port/` ayrı, daha eski ve benzetme bir motordur, buradaki kodla ilgisi yoktur.

## Çalıştırma

```matlab
cd C:\Users\afaru\matlab-doom\vanilla
doom                                   % başlık ekranından başlar
doom('C:\yol\DOOM.WAD')                % kendi WAD dosyanla
doom('-warp', '1', '3', '-skill', '4') % Doom'un kendi parametreleri
```

Windows'ta üst klasördeki `oyna_orijinal.bat` da aynı işi yapar.

`doom` önce `..\..\matlab-doom-ref\wad\doom1.wad` dosyasına bakar, yoksa Freedoom'u açar. Tam oyun için
kendi `DOOM.WAD` dosyan gerekir. Kayıtlar ve ayarlar üst klasördeki `saves/` içine yazılır.

Tuşlar Doom'un kendi tuşlarıdır: oklar yürüme ve dönme, Ctrl ateş, Space kapı ve düğme, Shift koşma,
Alt yan yürüme, 1-7 silah, Tab harita, Esc menü. Pencereye tıklamak fareyi tutar. Esc, Windows tuşu veya
Alt+Tab fareyi geri verir. Başka bir pencere odağı başka yolla alırsa imleç pencerede kalabilir, Esc'e bas.

## Doğrulama

Doğruluk ölçütü C kodunun kendisidir. `tools/reftrace/build.sh`, C kaynağını penceresiz derler. Bu program
her oyun adımının durumunu ve her karenin piksel özetini yazar, dosyadan tuş da okuyabilir. Testler aynı
girdiyi MATLAB'a verip her adımı ve her kareyi karşılaştırır. Bu araç yalnızca geliştirme içindir, oyun
için gerekmez.

| Test | Karşılaştırdığı |
|---|---|
| `tests/vd_demotest` | Demolarda her oyun adımının durumu |
| `tests/vd_rendertest` | Demo karelerinde 3B görüntünün pikselleri |
| `tests/vd_hudtest` | Durum çubuğu, mesajlar, automap, hileler |
| `tests/vd_gametests` | Tüm oyun: menü, kayıt, bölüm sonu, oyun sonu, kare kare |
| `tests/vd_soundtrace` | Çalınan seslerin sırası |
| `tests/vd_musictest` | MUS müziklerinin MIDI'ye çevrilmesi |
| `tests/vd_windowtest` | Pencere ve tuş eşlemesi |

Testler referans programı `C:\Users\afaru\matlab-doom-ref` klasöründe arar. Bu klasör depoda değildir,
çünkü içinde indirilen kaynaklar ve WAD dosyaları vardır.

## Bilinen farklar ve doğrulanmayanlar

- **Tanımsız C davranışı:** Birkaç pikselde C, ayırmadığı bellekten okur. Bir sprite sütunu lump'ının
  sonunu aşar, düşük ayrıntıda da ilklenmemiş kırpma dizisi okunur. Bu değerler bellek durumuna bağlıdır.
  MATLAB sıfır okur. Testler yalnızca tam bu pikselleri kabul eder, diğer her fark testi düşürür.
- **Referans 1.10'dur:** Orijinal DOS sürümü 1.9 ile ayrıca karşılaştırılmadı.
- **Bellek taşmaları:** C'nin taşan dizileri, sayaçları (`MAXSPECIALCROSS`, `MAXINTERCEPTS`) bellek bozarak
  etkiler. Burada dizi büyüktür, bozulma taklit edilmez. Bu taşmayı kullanan kayıtlar farklı oynayabilir.
- **Ağ:** Çok oyunculu ağ kodu çevrilmedi.
- **Kayıt dosyaları:** İçeriği C ile aynı davranır, ama dosya biçimi farklıdır. C sürümünün kayıtları açılmaz.
- **Doğrulanmayanlar:** Doom 2 yolları, tam sürümün sonraki bölümleri, gerçek klavye ve fare, duyarak ses.

## Klasörler

Her C dosyasının aynı adda bir klasörü vardır: `p_map/`, `r_segs/` gibi. Her işlev C'deki adını taşır.
Çeviri kuralları `CONVENTIONS.md` içindedir. C'deki tüm genel değişkenler `DoomState.m` içindedir.
`tools/` tabloları C kaynağından üretir, `data/` üretilen tablolardır.

## Lisans

GNU GPL sürüm 2, üst klasördeki `COPYING` dosyasına bakın. Kaynak kod: id Software, 1993-1997.
