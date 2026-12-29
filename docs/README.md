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
docs/
├── README.md                          # Bu indeks dosyası
├── 00-master-prompt.md                # Ana orkestrasyon promptu
├── traceability.md                    # Prompt (P-x.y) -> Kod -> Test (AC-x.y) izlenebilirlik matrisi
│
├── 01-core/                           # Çekirdek proje anayasası (tüm modüller buna uyar)
│   ├── 01-project-overview.md         # Proje vizyonu, hedef kitle, kapsam
│   ├── 02-architecture-rules.md       # Klasör yapısı, state management, kod standartları
│   ├── 03-database-schema.md          # 16+ Firestore koleksiyonu, alanlar, ilişkiler
│   ├── 04-auth-and-roles.md           # 4 rol, CRUD yetki matrisi, Firestore Security Rules
│   ├── 05-ui-ux-design-system.md      # Tasarım dili, renk/tipografi, loading/error/empty kuralları
│   ├── 06-functional-requirements.md  # Fonksiyonel (FR-01..FR-24) ve fonksiyonel olmayan (NFR-01..07) gereksinimler
│   └── 07-test-plan.md                # Otomatik test envanteri (31 test), güvenlik ve 5 aşamalı QA planı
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
    ├── 001-modular-wardrobe-design-system.md # İlk modüler gardırop tasarım sistemi & 4 ek özellik
    ├── 002-pastel-rose-creme-design.md # Pastel Rose & Creme tasarım + P-x.y/AC-x.y izlenebilirlik
    ├── 003-minimalist-editorial-and-studio-assets.md # Minimalist Editoryal tema, 62 stüdyo görseli, TR locale & UX düzeltmeleri
    └── 004-ux-simplification-and-dedicated-role-workspaces.md # Flat-lay kolajlar, 81 il, oto hava, özel rol panelleri & 34 Keşfet görseli
```

---

## Dokümantasyon Durumu

| Aşama | Dosya / Modül | Prompt Kimlikleri | Durum |
|---|---|---|---|
| Giriş | `00-master-prompt.md` | — | ✅ Tamamlandı |
| İzlenebilirlik | `traceability.md` | `P-0.1` – `P-7.4` | ✅ Tamamlandı (29 Prompt → Kod → 31 Test) |
| Core 1 | `01-core/01-project-overview.md` | — | ✅ Tamamlandı |
| Core 2 | `01-core/02-architecture-rules.md` | — | ✅ Tamamlandı |
| Core 3 | `01-core/03-database-schema.md` | — | ✅ Tamamlandı |
| Core 4 | `01-core/04-auth-and-roles.md` | — | ✅ Tamamlandı |
| Core 5 | `01-core/05-ui-ux-design-system.md` | `P-0.1` – `P-0.5` | ✅ Tamamlandı (Minimalist Editoryal + Sade UX) |
| Core 6 | `01-core/06-functional-requirements.md` | `FR-01` – `FR-24`, `NFR-01` – `NFR-07` | ✅ Tamamlandı |
| Core 7 | `01-core/07-test-plan.md` | `AC-0.1` – `AC-7.4`, `SEC-01` – `SEC-08` | ✅ Tamamlandı (31/31 otomatik test + QA + çapraz AI testi) |
| Modül 1 | `02-modules/01-auth-and-onboarding/` | `P-1.1` – `P-1.3` | ✅ Tamamlandı (81 il aramalı seçici) |
| Modül 2 | `02-modules/02-wardrobe-management/` | `P-2.1` – `P-2.4` | ✅ Tamamlandı (çoklu filtre, arşiv, galeri) |
| Modül 3 | `02-modules/03-outfit-studio-and-planner/` | `P-3.1` – `P-3.4` | ✅ Tamamlandı (flat-lay, oto konum/hava) |
| Modül 4 | `02-modules/04-discover-and-breakdown/` | `P-4.1` – `P-4.4` | ✅ Tamamlandı (40 kombin, Beğendiklerim, 👎) |
| Modül 5 | `02-modules/05-style-assistant/` | `P-5.1` – `P-5.3` | ✅ Tamamlandı (çoklu kombinleme, açılır kartlar) |
| Modül 6 | `02-modules/06-stylist-and-moderation/` | `P-6.1` – `P-6.3` | ✅ Tamamlandı (özel Stilist & Moderatör panelleri) |
| Modül 7 | `02-modules/07-admin-and-analytics/` | `P-7.1` – `P-7.4` | ✅ Tamamlandı (özel Yönetici & Editoryal Profil) |
