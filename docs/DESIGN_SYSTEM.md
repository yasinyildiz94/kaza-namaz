# Kaza Defteri — Tasarım Sistemi

## Prensipler
1. **Açık tema only** — manevi defter hissi, yüksek okunabilirlik
2. **Opak yüzeyler** — blur/material kullanılmaz (kontrast sorunu)
3. **WCAG AA** — metin/arka plan kontrastı minimum 4.5:1

## Renkler

| Token | Kullanım |
|-------|----------|
| `Tema.metin` | Başlıklar, ana metin |
| `Tema.metinIkincil` | Bölüm etiketleri |
| `Tema.metinSoluk` | Dipnot, yardımcı metin |
| `Tema.yuzey` | Kart arka planı |
| `Tema.girisArkaPlan` | Input alanları |
| `Tema.vurgu` | Birincil aksiyon (yeşil) |
| `Tema.gul` | Ekleme/uyarı aksiyonu |

## Bileşenler
- `temaKart()` — standart kart container
- `TemaMetinAlani` — metin girişi
- `TemaAnaButon` — CTA buton
- `TemaStepperSatiri` — miktar seçici
- `TemaIslemSatiri` — liste aksiyonu

## Yapılmaması gerekenler
- `.ultraThinMaterial` kartlarda
- `Form` sheet içinde (sistem dark form)
- `.foregroundStyle(.secondary)` başlıklarda
- Sistem renklerine güvenmek
