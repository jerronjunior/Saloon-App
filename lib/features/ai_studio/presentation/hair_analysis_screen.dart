import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class HairAnalysisScreen extends ConsumerStatefulWidget {
  const HairAnalysisScreen({super.key});

  @override
  ConsumerState<HairAnalysisScreen> createState() => _HairAnalysisScreenState();
}

class _HairAnalysisScreenState extends ConsumerState<HairAnalysisScreen> {
  String? _imagePath;
  bool _analyzing = false;
  HairAnalysisReport? _report;

  Future<void> _analyze() async {
    setState(() => _analyzing = true);
    final res = await ref
        .read(aiRepositoryProvider)
        .analyzeHairImage(localHairImagePath: _imagePath);
    if (mounted) {
      setState(() {
        _report = res;
        _analyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('AI Hair Analysis')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: _imagePath != null
                    ? Image.file(
                        File(_imagePath!),
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : const SalonNetworkImage(
                        url:
                            'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=900&q=80',
                        height: 220,
                        width: double.infinity,
                      ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final x = await ImagePicker()
                            .pickImage(source: ImageSource.camera, imageQuality: 88);
                        if (x != null) setState(() => _imagePath = x.path);
                      },
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final x = await ImagePicker()
                            .pickImage(source: ImageSource.gallery, imageQuality: 88);
                        if (x != null) setState(() => _imagePath = x.path);
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LuxuryGoldButton(
                label: _analyzing ? 'Analyzing Hair...' : 'Run Cosmetic Hair Analysis',
                icon: Icons.biotech_outlined,
                loading: _analyzing,
                onPressed: _analyze,
              ),
              if (_report != null) ...[
                const SizedBox(height: 22),
                GlassPanel(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Cosmetic Profile',
                              style: Theme.of(context).textTheme.headlineMedium),
                          const Spacer(),
                          const StatusBadge(label: 'DEMO ANALYSIS', color: AppColors.cyanAccent),
                        ],
                      ),
                      const Divider(height: 22),
                      _trait('Hair Length', _report!.hairLength),
                      _trait('Hair Texture', _report!.hairTexture),
                      _trait('Hair Colour', _report!.hairColour),
                      _trait('Visible Moisture', _report!.moistureLevel),
                      _trait('Style Silhouette', _report!.styleSummary),
                      const SizedBox(height: 14),
                      const Text('Cosmetic Recommendations',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ..._report!.recommendations.map(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ',
                                  style: TextStyle(
                                      color: AppColors.cyanAccent, fontWeight: FontWeight.w700)),
                              Expanded(
                                  child: Text(tip, style: Theme.of(context).textTheme.bodyMedium)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.elevatedSurface.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _report!.demoDisclaimer,
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 380.ms).slideY(begin: 0.08),
                const SizedBox(height: 16),
                LuxuryGoldButton(
                  label: 'Book Recommended Keratin Ritual',
                  icon: Icons.calendar_month_rounded,
                  onPressed: () =>
                      context.go('/booking?serviceId=${_report!.suggestedServiceId}'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _trait(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          Flexible(
            child: Text(v,
                textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
