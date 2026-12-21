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
```

---

## Dokümantasyon Durumu

| Aşama | Dosya / Modül | Durum |
|---|---|---|
| Giriş | `00-master-prompt.md` | ✅ Başlatıldı |
| Core 1 | `01-core/01-project-overview.md` | ✅ Tamamlandı |
| Core 2 | `01-core/02-architecture-rules.md` | ✅ Tamamlandı |
| Core 3 | `01-core/03-database-schema.md` | ✅ Tamamlandı |
| Core 4 | `01-core/04-auth-and-roles.md` | ✅ Tamamlandı |
| Core 5 | `01-core/05-ui-ux-design-system.md` | ✅ Tamamlandı |
| Modül 1 | `02-modules/01-auth-and-onboarding/` | ✅ Tamamlandı (Faz 2) |
| Modül 2 | `02-modules/02-wardrobe-management/` | ✅ Tamamlandı (Faz 3) |
| Modül 3 | `02-modules/03-outfit-studio-and-planner/` | ✅ Tamamlandı (Faz 3) |
| Modül 4 | `02-modules/04-discover-and-breakdown/` | ✅ Tamamlandı (Faz 3) |
| Modül 5 | `02-modules/05-style-assistant/` | ✅ Tamamlandı (Faz 3) |
| Modül 6 | `02-modules/06-stylist-and-moderation/` | ✅ Tamamlandı (Faz 3) |
| Modül 7 | `02-modules/07-admin-and-analytics/` | ✅ PDD Tamamlandı (Faz 3) |
