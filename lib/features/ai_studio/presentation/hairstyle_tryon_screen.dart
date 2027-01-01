import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/mock_data/salon_mock_data.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class HairstyleTryOnScreen extends ConsumerStatefulWidget {
  const HairstyleTryOnScreen({super.key});

  @override
  ConsumerState<HairstyleTryOnScreen> createState() => _HairstyleTryOnScreenState();
}

class _HairstyleTryOnScreenState extends ConsumerState<HairstyleTryOnScreen> {
  static const _styles = [
    'Short Hair',
    'Long Hair',
    'Layered Hair',
    'Bob Haircut',
    'Modern Styles',
    'Classic Styles',
  ];

  String _selectedStyle = 'Layered Hair';
  String? _selfiePath;
  bool _generating = false;
  AiSavedLook? _preview;

  Future<void> _pickSelfie(ImageSource src) async {
    final x = await ImagePicker().pickImage(source: src, imageQuality: 88);
    if (x != null) setState(() => _selfiePath = x.path);
  }

  Future<void> _generate() async {
    setState(() => _generating = true);
    final res = await ref.read(aiRepositoryProvider).generateHairstylePreview(
          styleCategory: _selectedStyle,
          localSelfiePath: _selfiePath,
        );
    if (mounted) {
      setState(() {
        _preview = res;
        _generating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final beforeWidget = _selfiePath != null
        ? Image.file(File(_selfiePath!), fit: BoxFit.cover)
        : SalonNetworkImage(url: SalonMockData.defaultCustomer.avatarUrl, fit: BoxFit.cover);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('AI Hairstyle Try-On')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              if (_preview != null) ...[
                BeforeAfterComparisonSlider(
                  before: beforeWidget,
                  after: SalonNetworkImage(url: _preview!.afterImageUrl, fit: BoxFit.cover),
                  afterLabel: _preview!.styleLabel.toUpperCase(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ref.read(savedLooksProvider.notifier).saveLook(_preview!);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Saved to Favourite Looks!')),
                          );
                        },
                        icon: const Icon(Icons.favorite_outline_rounded),
                        label: const Text('Save Look'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LuxuryGoldButton(
                        label: 'Book This Look',
                        icon: Icons.calendar_today_rounded,
                        onPressed: () =>
                            context.go('/booking?serviceId=${_preview!.suggestedServiceId}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ] else ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(height: 240, child: beforeWidget),
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickSelfie(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Take Selfie'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickSelfie(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Upload Photo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Choose Hairstyle Category', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _styles.map((style) {
                  final active = _selectedStyle == style;
                  return ChoiceChip(
                    label: Text(style),
                    selected: active,
                    selectedColor: AppColors.primaryPurple,
                    labelStyle: TextStyle(color: active ? Colors.white : null),
                    onSelected: (_) => setState(() => _selectedStyle = style),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const GlassPanel(
                padding: EdgeInsets.all(12),
                borderRadius: 14,
                child: Text(
                  'Demo Preview Service: Uses local mock hairstyle visuals until a real generative AI image API is connected.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 18),
              LuxuryGoldButton(
                label: 'Generate Hairstyle Preview',
                icon: Icons.auto_awesome_rounded,
                loading: _generating,
                onPressed: _generate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
