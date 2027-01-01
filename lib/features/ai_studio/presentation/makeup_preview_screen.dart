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

class MakeupPreviewScreen extends ConsumerStatefulWidget {
  const MakeupPreviewScreen({super.key});

  @override
  ConsumerState<MakeupPreviewScreen> createState() => _MakeupPreviewScreenState();
}

class _MakeupPreviewScreenState extends ConsumerState<MakeupPreviewScreen> {
  static const _styles = [
    'Natural Makeup',
    'Party Makeup',
    'Bridal Makeup',
    'Evening Makeup',
  ];

  String _selected = 'Bridal Makeup';
  String? _selfiePath;
  bool _loading = false;
  AiSavedLook? _preview;

  Future<void> _generate() async {
    setState(() => _loading = true);
    final res = await ref.read(aiRepositoryProvider).generateMakeupPreview(
          makeupCategory: _selected,
          localSelfiePath: _selfiePath,
        );
    if (mounted) {
      setState(() {
        _preview = res;
        _loading = false;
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
      appBar: AppBar(title: const Text('AI Makeup Preview')),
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
                            const SnackBar(content: Text('Makeup look saved!')),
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
                  child: SizedBox(height: 230, child: beforeWidget),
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
                label: const Text('Upload Selfie'),
              ),
              const SizedBox(height: 20),
              Text('Select Makeup Style', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _styles.map((s) {
                  final active = _selected == s;
                  return ChoiceChip(
                    label: Text(s),
                    selected: active,
                    selectedColor: AppColors.primaryPurple,
                    labelStyle: TextStyle(color: active ? Colors.white : null),
                    onSelected: (_) => setState(() => _selected = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              LuxuryGoldButton(
                label: 'Preview Makeup Look',
                icon: Icons.face_retouching_natural_rounded,
                loading: _loading,
                onPressed: _generate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
