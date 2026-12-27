# Changelog Prompt 001 — Modüler Gardırop Tasarım Sistemi ve 4 Ek Özellik

> **[TARİHSEL REVİZYON / SUPERSEDED]:** Bu dosya projenin ilk tasarım aşamasını belgeler. Güncel tema ve UX kuralları için `003-minimalist-editorial-and-studio-assets.md` ve `004-ux-simplification-and-dedicated-role-workspaces.md` geçerlidir.

- **Tarih:** 2026-12-18
- **Kapsam:** `docs/01-core/01-project-overview.md`, `02-architecture-rules.md`, `03-database-schema.md`, `05-ui-ux-design-system.md`, `DeveloperDocs.md`

## Değişiklik Özeti

1. **Görsel Tasarım Dili (Modüler Dijital Gardırop):**
   - Renk paleti merkezi `app_theme.dart` token'ları altında `#FFFFFF`, `#F5F5F5`, `#242424`, `#C8FF00` (Lime), `#A891EA` (Lavanta), `#00AEFF` (Mavi) ve `#5E548E` (İndigo) olarak güncellendi.
   - Tipografi `google_fonts` üzerinden `Manrope` (arayüz), `Fraunces` (editoryal serif) ve `Space Mono` (istatistik/maliyet) olarak belirlendi.
   - Alt navigasyon 5 ikonlu yapıya (`Keşfet · Takvim · Stil · Stüdyo · Dolabım`), Dolabım kıyafet ızgarası ise 2 sütunlu ferah kare kartlara ayarlandı.

2. **Onaylanan 4 Ek Özellik (Koleksiyon Sayısı 16'da Sabit):**
   - **Giyim Başına Maliyet (Cost-Per-Wear):** `wardrobe_items.price` (`number?`, opsiyonel) eklendi.
   - **Arşivlenenler:** `wardrobe_items.isArchived` (`bool`, varsayılan `false`) eklendi.
   - **Valiz / Seyahat Modu:** `saved_collections.collectionType` (`lookbook` | `packing_list`) eklendi.
   - **Haftalık Hızlı Plan Şeridi:** Takvim ekranının üstüne 7 günlük hızlı şerit ve bavul (valiz) kısayolu eklendi.

3. **Bilinçli Olarak Kapsam Dışı Bırakılanlar:**
   - Otomatik arka plan silme (AI Cutout), serbest döndür/büyüt kolaj canvas'ı ve Chrome eklentisi kapsam dışı bırakıldı.
