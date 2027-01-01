import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/animations/luxury_animations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/luxury_3d_widgets.dart';
import '../../../../data/mock_data/salon_mock_data.dart';
import '../../../../data/models/salon_models.dart';
import '../../application/booking_controller.dart';

class AiVerificationStepView extends StatefulWidget {
  final BookingDraftState draft;
  final VoidCallback onUploadAnother;
  final VoidCallback onContinue;

  const AiVerificationStepView({
    super.key,
    required this.draft,
    required this.onUploadAnother,
    required this.onContinue,
  });

  @override
  State<AiVerificationStepView> createState() => _AiVerificationStepViewState();
}

class _AiVerificationStepViewState extends State<AiVerificationStepView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanCtrl;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.draft.verificationResult;
    final scanning = widget.draft.isVerifying;

    Color accent = AppColors.cyanAccent;
    IconData resultIcon = Icons.auto_awesome_rounded;
    if (result != null) {
      switch (result.status) {
        case AiVerificationStatus.approved:
          accent = AppColors.success;
          resultIcon = Icons.verified_rounded;
          break;
        case AiVerificationStatus.rejected:
          accent = AppColors.error;
          resultIcon = Icons.error_outline_rounded;
          break;
        case AiVerificationStatus.reviewRequired:
          accent = AppColors.warning;
          resultIcon = Icons.pending_actions_rounded;
          break;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 290,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.draft.localImagePath != null)
                  Image.file(File(widget.draft.localImagePath!), fit: BoxFit.cover)
                else
                  SalonNetworkImage(url: SalonMockData.defaultCustomer.avatarUrl),
                if (scanning)
                  AnimatedBuilder(
                    animation: _scanCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: AiScannerOverlayPainter(
                        progress: _scanCtrl.value,
                        accentColor: AppColors.cyanAccent,
                      ),
                    ),
                  ),
                if (result != null)
                  Positioned(
                    left: 14,
                    bottom: 14,
                    child: GlassPanel(
                      borderRadius: 999,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      tint: AppColors.deepBackground.withValues(alpha: 0.78),
                      child: Row(
                        children: [
                          Icon(resultIcon, color: accent, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            '${result.headline} · ${(result.confidence * 100).toInt()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        if (scanning) ...[
          GlassPanel(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.cyanAccent,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'AI is checking your image...',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Running clarity & human presence check via Mock AI Verification Service.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                    color: AppColors.primaryPurple,
                    backgroundColor: AppColors.elevatedSurface,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms),
        ] else if (result != null) ...[
          GlassPanel(
            padding: const EdgeInsets.all(18),
            borderColor: accent.withValues(alpha: 0.55),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(resultIcon, color: accent, size: 26),
                    const SizedBox(width: 10),
                    Expanded(
                      child:
                          Text(result.headline, style: Theme.of(context).textTheme.headlineMedium),
                    ),
                    const StatusBadge(label: 'DEMO AI', color: AppColors.cyanAccent),
                  ],
                ),
                const SizedBox(height: 10),
                Text(result.message, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 10),
                Text(
                  'Note: Local mock verification repository active. Ready to connect to a real Vision AI backend API.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08),
          const SizedBox(height: 20),

          if (result.status == AiVerificationStatus.approved)
            LuxuryGoldButton(
              label: 'Continue to Booking Summary',
              icon: Icons.arrow_forward_rounded,
              onPressed: widget.onContinue,
            )
          else if (result.status == AiVerificationStatus.reviewRequired) ...[
            LuxuryGoldButton(
              label: 'Request Manual Review & Continue',
              icon: Icons.pending_actions_rounded,
              onPressed: widget.onContinue,
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: widget.onUploadAnother,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Upload Another Photo'),
            ),
          ] else
            LuxuryGoldButton(
              label: 'Upload Another Photo',
              icon: Icons.camera_alt_outlined,
              onPressed: widget.onUploadAnother,
            ),
        ],
      ],
    );
  }
}
