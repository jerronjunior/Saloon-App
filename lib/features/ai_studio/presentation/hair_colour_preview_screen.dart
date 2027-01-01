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

class HairColourPreviewScreen extends ConsumerStatefulWidget {
  const HairColourPreviewScreen({super.key});

  @override
  ConsumerState<HairColourPreviewScreen> createState() => _HairColourPreviewScreenState();
}

class _HairColourPreviewScreenState extends ConsumerState<HairColourPreviewScreen> {
  static const _presets = [
    (name: 'Black', color: Color(0xFF1D1A18)),
    (name: 'Brown', color: Color(0xFF6A452C)),
    (name: 'Blonde', color: Color(0xFFD9B675)),
    (name: 'Burgundy', color: Color(0xFF6D2337)),
    (name: 'Ash Grey', color: Color(0xFF8C8F94)),
    (name: 'Violet Tint', color: AppColors.electricViolet),
  ];

  String _colourName = 'Blonde';
  Color _colourValue = const Color(0xFFD9B675);
  final _customCtrl = TextEditingController();
  String? _selfiePath;
  bool _generating = false;
  AiSavedLook? _preview;

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() => _generating = true);
    final label = _customCtrl.text.trim().isNotEmpty ? _customCtrl.text.trim() : _colourName;
    final res = await ref.read(aiRepositoryProvider).generateHairColourPreview(
          colourName: label,
          colourValue: _colourValue,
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
      appBar: AppBar(title: const Text('AI Hair Colour Preview')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              if (_preview != null) ...[
                BeforeAfterComparisonSlider(
                  before: beforeWidget,
                  after: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      _colourValue.withValues(alpha: 0.24),
                      BlendMode.softLight,
                    ),
                    child: SalonNetworkImage(url: _preview!.afterImageUrl, fit: BoxFit.cover),
                  ),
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
                            const SnackBar(content: Text('Colour preview saved!')),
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
                  child: SizedBox(height: 220, child: beforeWidget),
                ),
                const SizedBox(height: 14),
              ],
              OutlinedButton.icon(
                onPressed: () async {
                  final x =
                      await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88);
                  if (x != null) setState(() => _selfiePath = x.path);
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose Selfie Photo'),
              ),
              const SizedBox(height: 20),
              Text('Select Hair Colour Shade', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _presets.map((p) {
                  final selected = _colourName == p.name;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _colourName = p.name;
                      _colourValue = p.color;
                    }),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: p.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected ? AppColors.cyanAccent : AppColors.border,
                              width: selected ? 3.5 : 1.5,
                            ),
                            boxShadow: selected ? AppColors.cyanGlowShadow : null,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          p.name,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? AppColors.cyanAccent : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _customCtrl,
                decoration: const InputDecoration(
                  labelText: 'Custom Colour Shade (optional)',
                  hintText: 'e.g. Caramel Balayage or Midnight Indigo',
                  prefixIcon: Icon(Icons.colorize_rounded),
                ),
              ),
              const SizedBox(height: 20),
              LuxuryGoldButton(
                label: 'Generate Colour Preview',
                icon: Icons.palette_outlined,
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
