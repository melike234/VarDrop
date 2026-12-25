# VarDrop — Prompt Driven Development (PDD) Merkezi

Bu klasör, **VarDrop** mobil uygulamasının **Prompt Driven Development (PDD)** yaklaşımıyla geliştirilmesi için hazırlanan tüm gereksinim, mimari, güvenlik ve modül prompt dokümanlarını hiyerarşik bir düzende barındırır.

## PDD Çalışma Prensibi

1. **Önce Doküman, Sonra Kod:** Hiçbir modül veya ekran, ilgili PDD dokümanları yazılmadan geliştirilmez.
2. **Tekrarlanabilirlik:** `00-master-prompt.md` + `01-core/*` + ilgili `02-modules/<modul>/*` dosyaları herhangi bir yapay zekâ modeline verildiğinde aynı mimari, veri modeli ve iş kurallarıyla tutarlı çıktı üretecek netlikte hazırlanır.
3. **Çift Yönlü Senkronizasyon:** Geliştirme sırasında mimari veya iş kuralı değiştiğinde önce ilgili PDD dokümanı güncellenir ve `03-changelog-prompts/` altında kayıt altına alınır.
4. **İzlenebilir Commit Disiplini:** Her PDD dokümanı ve her modül uygulaması ayrı, açıklayıcı commit'lerle takip edilir.

---

## Klasör Hiyerarşisi

```text
pdd/
├── README.md                          # Bu indeks dosyası
├── 00-master-prompt.md                # Ana orkestrasyon promptu
│
├── 01-core/                           # Çekirdek proje anayasası (tüm modüller buna uyar)
│   ├── 01-project-overview.md         # Proje vizyonu, hedef kitle, kapsam
│   ├── 02-architecture-rules.md       # Klasör yapısı, state management, kod standartları
│   ├── 03-database-schema.md          # 16+ Firestore koleksiyonu, alanlar, ilişkiler
│   ├── 04-auth-and-roles.md           # 4 rol, CRUD yetki matrisi, Firestore Security Rules
│   └── 05-ui-ux-design-system.md      # Tasarım dili, renk/tipografi, loading/error/empty kuralları
│
├── 02-modules/                        # Her modül kendi içinde 5 standart dosyadan oluşur:
│   │                                  #   core.md   -> modül amacı, veri modelleri, koleksiyonlar
│   │                                  #   roles.md  -> rol bazlı erişim ve işlem kuralları
│   │                                  #   logic.md  -> iş kuralları, validasyon, hata yönetimi
│   │                                  #   screens.md-> ekranlar, widget'lar, navigasyon, state'ler
│   │                                  #   prompt.md -> AI'a verilen nihai uygulama promptu
│   ├── 01-auth-and-onboarding/
│   ├── 02-wardrobe-management/
│   ├── 03-outfit-studio-and-planner/
│   ├── 04-discover-and-breakdown/
│   ├── 05-style-assistant/
│   ├── 06-stylist-and-moderation/
│   └── 07-admin-and-analytics/
│
└── 03-changelog-prompts/              # Revizyon, hata düzeltme ve iyileştirme prompt kayıtları
    ├── 001-whering-design-system.md   # İlk Whering tasarım referansı & 4 ek özellik
    ├── 002-pastel-rose-creme-design.md # Pastel Rose & Creme tasarım + P-x.y/AC-x.y izlenebilirlik
    └── 003-hm-editorial-and-studio-assets.md # H&M Editoryal tema, 62 stüdyo görseli, TR locale & UX düzeltmeleri
```

---

## Dokümantasyon Durumu

| Aşama | Dosya / Modül | Prompt Kimlikleri | Durum |
|---|---|---|---|
| Giriş | `00-master-prompt.md` | — | ✅ Tamamlandı |
| Core 1 | `01-core/01-project-overview.md` | — | ✅ Tamamlandı |
| Core 2 | `01-core/02-architecture-rules.md` | — | ✅ Tamamlandı |
| Core 3 | `01-core/03-database-schema.md` | — | ✅ Tamamlandı |
| Core 4 | `01-core/04-auth-and-roles.md` | — | ✅ Tamamlandı |
| Core 5 | `01-core/05-ui-ux-design-system.md` | `P-0.1` – `P-0.4` | ✅ Tamamlandı (H&M Editoryal) |
| Modül 1 | `02-modules/01-auth-and-onboarding/` | `P-1.1` – `P-1.3` | ✅ Tamamlandı |
| Modül 2 | `02-modules/02-wardrobe-management/` | `P-2.1` – `P-2.3` | ✅ Tamamlandı |
| Modül 3 | `02-modules/03-outfit-studio-and-planner/` | `P-3.1` – `P-3.3` | ✅ Tamamlandı |
| Modül 4 | `02-modules/04-discover-and-breakdown/` | `P-4.1` – `P-4.3` | ✅ Tamamlandı |
| Modül 5 | `02-modules/05-style-assistant/` | `P-5.1` – `P-5.2` | ✅ Tamamlandı |
| Modül 6 | `02-modules/06-stylist-and-moderation/` | `P-6.1` – `P-6.2` | ✅ Tamamlandı |
| Modül 7 | `02-modules/07-admin-and-analytics/` | `P-7.1` – `P-7.3` | ✅ Tamamlandı |
