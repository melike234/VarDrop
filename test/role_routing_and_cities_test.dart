// AC-0.9 & AC-6.3 (0. Çekirdek & 6. Modül · Kabul Kriterleri · P-0.5 / P-6.3) — 81 il Türkçe arama, 8 kategorili Stüdyo Kataloğu, çoklu fotoğraflı soru ve Dislike şikayet testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/core/constants/turkey_cities.dart';
import 'package:vardrop/features/moderation/models/content_report_model.dart';
import 'package:vardrop/features/moderation/models/stylist_studio_catalog.dart';
import 'package:vardrop/features/style_assistant/models/style_request_model.dart';

void main() {
  group('TurkeyCities (81 Provinces & Search Normalization)', () {
    test('contains all 81 Turkish provinces including Malatya', () {
      expect(TurkeyCities.all.length, 81);
      final malatya = TurkeyCities.all.where((c) => c.name == 'Malatya');
      expect(malatya.length, 1);
      expect(malatya.first.lat, closeTo(38.35, 0.1));
    });

    test('normalizes Turkish characters for case-insensitive city search', () {
      expect(TurkeyCities.normalizeForSearch('İstanbul'), 'istanbul');
      expect(TurkeyCities.normalizeForSearch('Şanlıurfa'), 'sanliurfa');
      expect(TurkeyCities.normalizeForSearch('MALATYA'), 'malatya');
    });
  });

  group('Stylist Studio & Visual Style Consultation', () {
    test('StylistStudioCatalog provides 8 non-empty categories', () {
      expect(StylistStudioCatalog.categories.length, 8);
      for (final cat in StylistStudioCatalog.categories) {
        expect(StylistStudioCatalog.byCategory(cat), isNotEmpty);
      }
    });

    test('StyleRequestModel supports multi-piece attachments and fallback', () {
      const multi = StyleRequestModel(
        id: 'r1',
        userId: 'u1',
        userName: 'Elif',
        occasionId: 'occ_office',
        question: 'Hangisi uyar?',
        attachedItems: [
          StyleAttachment(title: 'Blazer', imageUrl: 'assets/a.jpg'),
          StyleAttachment(title: 'Etek', imageUrl: 'assets/b.jpg'),
        ],
      );
      expect(multi.effectiveAttachedItems.length, 2);
      expect(multi.toCreateFirestoreMap()['attachedItems'], hasLength(2));

      const legacy = StyleRequestModel(
        id: 'r2',
        userId: 'u1',
        userName: 'Elif',
        occasionId: 'occ_daily',
        question: 'Nasıl kombinlerim?',
        itemImageUrl: 'assets/legacy.jpg',
      );
      expect(legacy.effectiveAttachedItems.length, 1);
      expect(legacy.effectiveAttachedItems.first.imageUrl, 'assets/legacy.jpg');
    });
  });

  group('ContentReportModel Dislike Reason', () {
    test('formats low_quality dislike reports in Turkish', () {
      const report = ContentReportModel(
        id: 'rep1',
        postId: 'p1',
        postTitle: 'Test Kombin',
        reporterId: 'u1',
        reason: 'low_quality',
      );
      expect(report.reasonLabel, 'Olumsuz Geri Bildirim (👎)');
    });
  });
}
