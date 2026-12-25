// [HOŞ GELDİN (ONBOARDING) EKRANI] — İlk girişte şehir ve temel tercihleri alır.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/turkey_cities.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/turkey_city_picker_sheet.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// Ekran 3B — İlk Stil Profili (Şehir koordinatı + en fazla 3 stil etiketi).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  TurkeyCity _selectedCity = TurkeyCities.defaultCity;
  final List<String> _selectedTags = ['MİNİMALİST'];

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else if (_selectedTags.length < 3) {
        _selectedTags.add(tag);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('En fazla 3 stil etiketi seçebilirsiniz.'),
          ),
        );
      }
    });
  }

  Future<void> _complete() async {
    if (_selectedTags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen en az 1 stil etiketi seçin.')),
      );
      return;
    }

    await context.read<AuthProvider>().completeOnboarding(
          cityName: _selectedCity.name,
          cityLat: _selectedCity.lat,
          cityLon: _selectedCity.lon,
          styleTags: List<String>.from(_selectedTags),
        );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.brandLavenderSoft,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stil profilini tamamla',
                      style: AppTheme.displaySerif(fontSize: 28),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Hava durumuna göre doğru kombin önerileri için şehrini ve 3 tarz etiketini seç.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '1. Yaşadığın Şehir (Hava Durumu İçin)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final picked = await TurkeyCityPickerSheet.show(
                    context,
                    selectedCity: _selectedCity,
                  );
                  if (picked != null && mounted) {
                    setState(() => _selectedCity = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                    suffixIcon: Icon(Icons.search_rounded, size: 19),
                  ),
                  child: Text(
                    _selectedCity.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '2. Stil Etiketlerin',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${_selectedTags.length}/3 seçili',
                    style: AppTheme.telemetryMono(
                      fontSize: 12,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: TurkeyCities.onboardingStyleTags.map((tag) {
                  final selected = _selectedTags.contains(tag);
                  return ChoiceChip(
                    label: Text(tag),
                    selected: selected,
                    onSelected: (_) => _toggleTag(tag),
                    showCheckmark: false,
                    selectedColor: AppColors.inkPrimary,
                    backgroundColor: AppColors.surfaceTile,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? AppColors.background
                          : AppColors.inkPrimary,
                    ),
                    shape: const StadiumBorder(side: BorderSide.none),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: auth.isLoading ? null : _complete,
                child: auth.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.inkPrimary,
                        ),
                      )
                    : const Text('Dolabıma Başla'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
