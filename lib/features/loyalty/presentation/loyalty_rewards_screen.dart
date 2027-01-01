import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../shared/providers/app_providers.dart';

class LoyaltyRewardsScreen extends ConsumerWidget {
  const LoyaltyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loyalty = ref.watch(loyaltyProvider);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Loyalty & Rewards')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              // Fintech-Grade Violet-to-Blue Glowing Membership Card
              Perspective3DCard(
                gradient: AppColors.primaryGradient,
                elevatedGlow: true,
                borderRadius: 24,
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.workspace_premium_rounded,
                            color: AppColors.cyanAccent, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          user.membershipTier.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '${loyalty.points} pts',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge
                          ?.copyWith(color: Colors.white, fontSize: 40),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Earn 10 points for every Rs. 1,000 spent at Lumière Atelier.',
                      style: TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: (loyalty.points / 500).clamp(0.0, 1.0),
                        minHeight: 7,
                        color: AppColors.cyanAccent,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(500 - loyalty.points).clamp(0, 500)} pts to Obsidian Platinum Tier',
                      style: const TextStyle(
                          color: AppColors.cyanAccent, fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text('Available Rewards', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              ...loyalty.rewards.map((reward) {
                final canRedeem = loyalty.points >= reward.pointsCost;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Perspective3DCard(
                    enableTilt: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StatusBadge(label: reward.badge, color: AppColors.cyanAccent),
                              const SizedBox(height: 8),
                              Text(reward.title, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 3),
                              Text(reward.description,
                                  style: Theme.of(context).textTheme.bodyMedium),
                              const SizedBox(height: 6),
                              Text(
                                '${reward.pointsCost} points',
                                style: const TextStyle(
                                  color: AppColors.electricViolet,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          onPressed: canRedeem
                              ? () async {
                                  try {
                                    await ref.read(loyaltyProvider.notifier).redeem(reward);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Redeemed "${reward.title}" successfully!'),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(content: Text(e.toString())));
                                    }
                                  }
                                }
                              : null,
                          child: const Text('Redeem'),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),

              Text('Points History', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              ...loyalty.history.map(
                (ev) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Perspective3DCard(
                    enableTilt: false,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ev.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text(
                                DateFormat('dd MMM yyyy').format(ev.date),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${ev.deltaPoints > 0 ? '+' : ''}${ev.deltaPoints} pts',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ev.deltaPoints > 0 ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
