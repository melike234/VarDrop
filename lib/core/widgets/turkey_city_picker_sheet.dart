// [ARAMALI ŞEHİR SEÇİCİ] — 81 il içinde Türkçe karakter toleranslı arama yapan alt pencere.
import 'package:flutter/material.dart';
import 'package:vardrop/core/constants/turkey_cities.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// 81 Türkiye ili içinde anlık arama yaparak şehir seçtiren ortak Bottom Sheet.
class TurkeyCityPickerSheet extends StatefulWidget {
  const TurkeyCityPickerSheet({
    super.key,
    required this.selectedCity,
  });

  final TurkeyCity selectedCity;

  static Future<TurkeyCity?> show(
    BuildContext context, {
    required TurkeyCity selectedCity,
  }) {
    return showModalBottomSheet<TurkeyCity>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => TurkeyCityPickerSheet(selectedCity: selectedCity),
    );
  }

  @override
  State<TurkeyCityPickerSheet> createState() => _TurkeyCityPickerSheetState();
}

class _TurkeyCityPickerSheetState extends State<TurkeyCityPickerSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normQuery = TurkeyCities.normalizeForSearch(_query);
    final filtered = normQuery.isEmpty
        ? TurkeyCities.all
        : TurkeyCities.all
            .where(
              (c) => TurkeyCities.normalizeForSearch(c.name)
                  .contains(normQuery),
            )
            .toList();
    final maxHeight = MediaQuery.of(context).size.height * 0.78;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderHairline,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Şehir Seç (81 İl)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Şehir ara (örn. Malatya, İzmir...)',
                        prefixIcon: const Icon(Icons.search_rounded, size: 19),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded, size: 17),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: filtered.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Eşleşen şehir bulunamadı.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.inkSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 16),
                        itemBuilder: (context, index) {
                          final city = filtered[index];
                          final isSelected =
                              city.name == widget.selectedCity.name;
                          return ListTile(
                            dense: true,
                            title: Text(
                              city.name,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 19,
                                    color: AppColors.inkPrimary,
                                  )
                                : null,
                            onTap: () => Navigator.of(context).pop(city),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
