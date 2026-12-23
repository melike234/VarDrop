// [KOMBİN TAKVİMİ EKRANI] — 7 günlük hızlı şerit ve aylık kombin planlayıcı.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/outfits/models/outfit_schedule_model.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 9 — Whering Play Store Screen 8 & Web Takvim referanslı
/// Haftalık Hızlı Plan Şeridi + Açılır Aylık Kombin Takvimi + Valiz Kısayolu.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _showMonthlyGrid = false;

  static const List<String> _trDays = [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  static const List<String> _trMonths = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  List<DateTime> _currentWeekDays(DateTime anchor) {
    final startOfWeek =
        DateTime(anchor.year, anchor.month, anchor.day).subtract(
      Duration(days: anchor.weekday - 1),
    );
    return List.generate(7, (i) => startOfWeek.add(Duration(days: i)));
  }

  void _openPlanSheet(OutfitProvider outfitProv) {
    if (outfitProv.outfits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce Stüdyo sekmesinden en az 1 kombin kaydetmelisin.'),
        ),
      );
      context.go('/studio');
      return;
    }

    final noteCtrl = TextEditingController();
    var chosenOutfit = outfitProv.outfits.first;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${DateFormat('dd.MM.yyyy').format(_selectedDate)} İçin Kombin Seç',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: outfitProv.outfits.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (ctx, idx) {
                    final o = outfitProv.outfits[idx];
                    final sel = chosenOutfit.id == o.id;
                    return GestureDetector(
                      onTap: () => setModalState(() => chosenOutfit = o),
                      child: Container(
                        width: 104,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTile,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: sel
                                ? AppColors.inkPrimary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: SizedBox(
                                width: double.infinity,
                                child: AppNetworkImage(
                                  imageUrl: o.coverImageUrl ?? '',
                                  borderRadius: 10,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              o.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  hintText: 'Günlük not (örn. Sunum günü, opsiyonel)',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.actionIndigo,
                        foregroundColor: AppColors.background,
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        context.push('/collections');
                      },
                      child: const Text('Klasöre Ekle'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await outfitProv.scheduleOutfitForDate(
                          outfit: chosenOutfit,
                          date: _selectedDate,
                          note: noteCtrl.text,
                        );
                      },
                      child: const Text('Takvime Ekle'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final outfitProv = context.watch<OutfitProvider>();
    final catalog = context.watch<CatalogProvider>();
    final weather = outfitProv.weather;
    final weekDays = _currentWeekDays(_selectedDate);
    final daySchedules = outfitProv.schedulesForDate(_selectedDate);
    final monthLabel =
        '${_trMonths[_selectedDate.month - 1]} ${_selectedDate.year}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.embedded
          ? null
          : AppBar(
              centerTitle: false,
              title: Row(
                children: [
                  Icon(weather.iconData, size: 19, color: AppColors.inkPrimary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${weather.temperatureC.round()}°C · ${_selectedDate.day} ${_trMonths[_selectedDate.month - 1]}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Valiz & Seyahat Listeleri',
                  onPressed: () => context.push('/collections'),
                  icon: const Icon(Icons.luggage_outlined),
                ),
                IconButton(
                  tooltip: _showMonthlyGrid ? 'Haftalık Görünüm' : 'Aylık Takvim',
                  onPressed: () =>
                      setState(() => _showMonthlyGrid = !_showMonthlyGrid),
                  icon: Icon(
                    _showMonthlyGrid
                        ? Icons.view_week_outlined
                        : Icons.calendar_month_rounded,
                  ),
                ),
              ],
            ),
      body: SafeArea(
        top: !widget.embedded,
        child: Column(
          children: [
            // 7 Günlük Hızlı Plan Şeridi (Whering Play Store Screen 8)
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: weekDays.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final d = weekDays[idx];
                  final isSelected =
                      OutfitProvider.dateKeyOf(d) ==
                          OutfitProvider.dateKeyOf(_selectedDate);
                  final scheduled = outfitProv.schedulesForDate(d);
                  final occLabel = scheduled.isNotEmpty &&
                          scheduled.first.occasionId != null
                      ? (catalog
                              .occasionById(scheduled.first.occasionId!)
                              ?.name ??
                          '')
                      : '';

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = d),
                    child: Container(
                      width: 54,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandLime
                            : AppColors.surfaceTile,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _trDays[d.weekday - 1],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.inkPrimary
                                  : AppColors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${d.day}',
                            style: AppTheme.telemetryMono(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (occLabel.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Text(
                                occLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          else if (scheduled.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 3),
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.inkPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_showMonthlyGrid) _buildMonthlyCalendar(outfitProv, monthLabel),
            const Divider(),
            Expanded(
              child: daySchedules.isEmpty
                  ? AppEmptyView(
                      icon: Icons.event_available_outlined,
                      title: 'Bu gün için kombin planlanmadı',
                      subtitle:
                          'Kayıtlı veya favori kombinlerinden birini seçerek ne giyeceğini şimdiden planla.',
                      actionLabel: 'Kombin Planla',
                      onAction: () => _openPlanSheet(outfitProv),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: daySchedules.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, idx) =>
                          _buildScheduleCard(daySchedules[idx], outfitProv),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: daySchedules.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openPlanSheet(outfitProv),
              backgroundColor: AppColors.brandLime,
              foregroundColor: AppColors.inkPrimary,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Plan Ekle',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
    );
  }

  Widget _buildMonthlyCalendar(OutfitProvider outfitProv, String monthLabel) {
    final firstOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final daysInMonth =
        DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(() {
                  _selectedDate = DateTime(
                    _selectedDate.year,
                    _selectedDate.month - 1,
                    1,
                  );
                }),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(monthLabel, style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                onPressed: () => setState(() {
                  _selectedDate = DateTime(
                    _selectedDate.year,
                    _selectedDate.month + 1,
                    1,
                  );
                }),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leadingBlanks + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, idx) {
              if (idx < leadingBlanks) return const SizedBox.shrink();
              final dayNum = idx - leadingBlanks + 1;
              final d =
                  DateTime(_selectedDate.year, _selectedDate.month, dayNum);
              final isSelected =
                  OutfitProvider.dateKeyOf(d) ==
                      OutfitProvider.dateKeyOf(_selectedDate);
              final hasPlan = outfitProv.schedulesForDate(d).isNotEmpty;

              return GestureDetector(
                onTap: () => setState(() => _selectedDate = d),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.brandLime
                        : (hasPlan
                            ? AppColors.brandLavenderSoft
                            : Colors.transparent),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$dayNum',
                    style: AppTheme.telemetryMono(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(
    OutfitScheduleModel schedule,
    OutfitProvider outfitProv,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceTile,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: AppNetworkImage(
              imageUrl: schedule.coverImageUrl ?? '',
              borderRadius: 14,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schedule.outfitName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (schedule.note?.isNotEmpty == true) ...[
                  const SizedBox(height: 3),
                  Text(
                    schedule.note!,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
                const SizedBox(height: 10),
                if (schedule.isWorn)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Giyildi ✓',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(130, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () async {
                        final wardrobeProv = context.read<WardrobeProvider>();
                        final ok =
                            await outfitProv.markScheduleWorn(schedule);
                        if (!mounted || !ok) return;
                        await wardrobeProv.loadItems();
                      },
                      child: const Text(
                        'Giyildi İşaretle',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Planı Kaldır',
            onPressed: () => outfitProv.deleteSchedule(schedule.id),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
