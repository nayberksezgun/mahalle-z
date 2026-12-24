# Bölge planı: Sessiz Vadi (bölge 7, başlangıç bölgesi)

Bu dosya oyunun parçası değil, çalışma notu. Yeni bölge yapmadan önce aynı başlıklarla doldurulur.

## 24 Aralık 2026: yeni çizim (v0.2.231)
- Çamlı dağ vadisi. Plan `uretim-araclari/vadi_harita.py`, modeller `vadi_model.py`. Güney yakası (kamplar, enkaz, gölet, köprü) eski yerinde.
- Nehir şelaleden (120,14) iner, viyadüğün altından (114,50) geçer, köprüye (39,92.6) kıvrılıp batıdan çıkar. Deniz yok.
- Kasaba kuzeyde: meydan (54,63), belediye (54,56), hastane (33,43), itfaiye (91,57), otogar (67,81), Ana Cadde z≈72, kamyonet (10.6,73.6).
- Viyadük manzara, geçiş yok. Sabah sisi ve şelale köpüğü `kodlar/vadi.gd`. Aşağıdaki şehir koordinatları eski haritanındır.

## Kısa künye
- Boyut: 136 x 136 metre. Anahtar: `START_KEY = 6` (menüde "7. Sessiz Vadi").
- Oyuncu güneyden (72,129) doğar. Şehir kuzeybatıda (0-44 x, 0-32 z).
- Vadiyi doğudan batıya akan bir nehir ikiye böler. Nehrin güneyi orman yakası, kuzeyi şehir yakası.
- Süre: ilk oyun ~25-40 dk (öğretici, Elif görevi, kamp zinciri, köprü malzemesi).

## Hikâye bağlamı
- Atlas'ın ekibinin uçağı vadiye düştü (`e` enkazı). Oyuncu Atlas'ın kardeşi, onu arıyor; vadiye helikopterle bırakılır.
- Murat'ın kız kardeşi Elif kayıp. Elif bulunur, Hatice'nin kampı güven kazanır.
- Şehre geçmek için kırık köprüyü onarmak gerekiyor. Köprü malzemeyi toplamaya zorlar.

## ASCII harita (1 karakter = 4 m, sayılar metre)
```
    0123456789012345678901234567890123
  0 ###########......................^
  4 ###########......................^
  8 ###########......................^
 12 ###########......................^
 16 ###########......................^
 20 ###########......................^
 24 ###########......................^
 28 ###########......................^
 32 ^................................^
 36 ^................................^
 40 ^................................^
 44 ^................................^
 48 ~~~~~~~~~~~~~....................^
 52 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 56 ~~~~~~~~~K~~~~~~~~~~~~~~~~~~~~~~~~
 60 ^............~~~~~~~~~~~~~~~~~~~~~
 64 ^................................^
 68 ^................e...............^
 72 ^................................^
 76 ^................................^
 80 ^................................^
 84 ^...................U............^
 88 ^.......N........................^
 92 ^................................^
 96 ^...........................P....^
100 ^..............H.................^
104 ^................................^
108 ^................................^
112 ^................................^
116 ^..........................Y.....^
120 ^................................^
124 ^..............o.................^
128 ^.................B..............^
132 ^................................^
```
`#` şehir · `~` nehir · `^` kaya yamaçlar (doğu/batı kenar) · `K` kırık köprü (39,57) · `e` uçak enkazı (69,69) · `H` Hatice'nin kampı (60,102) · `N` Nöbetçi Kampı (34,90) · `U` Hurdacı Kampı (82,84) · `P` Haydut Pususu (112,96) · `Y` Hayatta Kalanlar (110,118) · `o` gölet (62,124) · `B` oyuncu doğuş noktası (72,129).

## Ana yol (kritik hat)
1. Başlangıç (B) -> enkaz (e) -> Murat gelir, Elif ipucu (~38 m kuzeye).
2. Hatice'nin kampı (H): Elif'i bul, Atlas bilgisi.
3. Kamp zinciri: Nöbetçi (N) -> Hurdacı (U) -> Pusu (P) / Yaralı Kazım -> Hayatta Kalanlar (Y).
4. Usta Remzi'den köprü listesini al, malzemeyi köprüye (K) bırak, onar.
5. Karşıya geç, şehre gir.
6. Şehirde eski belediye binasının telsiz odasında Atlas'ın 1. ses kaydını bul ("Ana Merkez bir adada"). Şehrin batı çıkışı Korkuteli'ye açılır (bkz. `HIKAYE-parseller.md`).

## Karşılaşmalar
| Yer | Tür | Not |
|---|---|---|
| Nöbetçi Kampı | barışçıl | Yalnızca vurulursa karşılık verir |
| Hurdacı Kampı | barışçıl | Takasçı |
| Haydut Pususu | düşman | 4 haydut, 2'si silahlı, sandıkta Alev Atar |
| Hayatta Kalanlar | barışçıl | Nuray + Usta Remzi |
| Nehir | tehlike | Suya girenler akıntıyla ölür (zombiler de) |
| Şehir | zombi | Köprünün karşısı |

## Tempo çizelgesi
- Dk 0-5: öğretici, enkaz, Murat.
- Dk 5-15: Elif, Hatice'nin kampı.
- Dk 15-35: kamp zinciri, malzeme toplama (en uzun kısım).
- Dk 35+: köprü, şehir, belediye telsiz odası (Atlas'ın 1. kaydı).

## Toplanabilir / sırlar
- Uçak enkazı: kumaş, bıçak, bozuk telefon.
- Pusudaki sandık: Alev Atar.
- Görev ödülleri köprü malzemesi verir (toplam 55 kalas, 30 kontrplak, 30 çivi, 40 taş, 20 çelik).
- Köprü toplam ihtiyacı: 100 kalas, 100 kontrplak, 50 çivi, 150 taş, 20 çelik.

## Teknik notlar
- Veri: `mapov.js` (bölge "6"): nehir `rv`, kamplar `c`, NPC'ler `u`. Nehir çizimi `river.js`.
- Düzenleyici: `harita.html` (Nehir çiz, kamp/NPC ekle). Hatice'nin kampı kodla kurulur, `region.js` aday listesinden seçilir.
- Kural: Hiçbir kamp ya da NPC nehrin şehir yakasında olmayacak.

---

## Yeni bölge planı boş şablonu (kopyala)
```
# Bölge planı: <ad> (bölge <no>)
## Kısa künye (boyut, anahtar, doğuş, tür, süre)
## Hikâye bağlamı
## ASCII harita (1 karakter = 4 m)
## Ana yol
## Karşılaşmalar (yer | tür | not)
## Tempo çizelgesi
## Toplanabilir / sırlar
## Teknik notlar (hangi dosya, hangi kural)
```
