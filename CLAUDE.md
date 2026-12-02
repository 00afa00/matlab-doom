# matlab-doom — Claude notu

Saf MATLAB'da Doom. İki motor: `vanilla/` (linuxdoom-1.10'un satır satır çevirisi — asıl yön) ve `port/` (sıfırdan yazılmış eski motor).

## Önce oku
- `PROGRESS.md` — nerede kalındı, sırada ne var. Oturum sonunda güncellenir.
- `vanilla/CONVENTIONS.md` — çeviri kuralları; `vanilla/` içinde kod yazmadan önce oku.
- `README.md` — kullanım ve kontroller.

## Doğrulama
- `vanilla/` değişikliği C ile tic/kare bazında aynı kalmalı: `vd_demotest`, `vd_rendertest`, `vd_hudtest`, `vd_gametests`, `vd_soundtrace` (sonuç tablosu `PROGRESS.md`'de).
- Testler referans programı `matlab-doom` klasörünün yanındaki `matlab-doom-ref` klasöründe arar (depoda değil).
- `port/` testleri: `port/tests/wd_*.m`.
- MATLAB'ı komut satırından çalıştır: `matlab -batch "cd vanilla; vd_demotest"`.

## Kurallar
- `vanilla/` C kaynağına sadık kalır; "iyileştirme" yapma, C davranışından sapma = hata.
- Toolbox ve MEX kullanma.
- Açıklamalar Türkçe, sade.

## Uygun skill'ler
- Bu projede tasarım/web skill'leri gerekmez.
- C ile fark çıkan bir hata → `trace` (kök neden), düzeltmeden önce farkı test ile yakala (`tdd` mantığı).
- İş bitti demeden önce → `verify` (ilgili `vd_*` testleri geçmeli).
