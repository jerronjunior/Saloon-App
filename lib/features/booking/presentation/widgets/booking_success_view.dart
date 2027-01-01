import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/luxury_3d_widgets.dart';
import '../../../../data/models/salon_models.dart';

class BookingSuccessView extends StatefulWidget {
  final AppointmentRecord booking;
  final VoidCallback onBookAnother;

  const BookingSuccessView({
    super.key,
    required this.booking,
    required this.onBookAnother,
  });

  @override
  State<BookingSuccessView> createState() => _BookingSuccessViewState();
}

class _BookingSuccessViewState extends State<BookingSuccessView> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3))..play();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');

    return Scaffold(
      body: DarkLuxuryCanvas(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.5),
                          boxShadow: AppColors.primaryGlowShadow,
                        ),
                        child: const Icon(Icons.check_rounded, color: Colors.white, size: 48),
                      ),
                    ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: 22),
                    Text(
                      'Booking Confirmed!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Booking ID: ${widget.booking.bookingCode}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.cyanAccent,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GlassPanel(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          _row('Service', widget.booking.serviceName),
                          _row('Beautician', widget.booking.beauticianName),
                          _row('Date', DateFormat('EEE, dd MMM yyyy').format(widget.booking.date)),
                          _row('Time', widget.booking.timeLabel),
                          _row('Payment', widget.booking.paymentMethod),
                          _row('Total', 'Rs. ${fmt.format(widget.booking.price)}'),
                        ],
                      ),
                    ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.08),
                    const SizedBox(height: 24),
                    LuxuryGoldButton(
                      label: 'View Appointment Details',
                      icon: Icons.receipt_long_rounded,
                      onPressed: () {
                        final id = widget.booking.id;
                        widget.onBookAnother();
                        context.push('/appointments/$id');
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        widget.onBookAnother();
                        context.go('/home');
                      },
                      child: const Text('Return to Home'),
                    ),
                  ],
                ),
              ),
            ),
            ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primaryPurple,
                AppColors.electricViolet,
                AppColors.royalBlue,
                AppColors.cyanAccent,
                AppColors.success,
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
