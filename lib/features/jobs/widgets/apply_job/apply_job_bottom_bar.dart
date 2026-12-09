import 'package:flutter/material.dart';

import 'apply_job_colors.dart';

class ApplyJobBottomBar extends StatelessWidget {
  final int currentStep;
  final bool verificationActive;
  final bool isLoading;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onStartVerification;

  const ApplyJobBottomBar({
    super.key,
    required this.currentStep,
    required this.verificationActive,
    required this.isLoading,
    required this.onBack,
    required this.onNext,
    required this.onStartVerification,
  });

  @override
  Widget build(BuildContext context) {
    final isReviewStep = currentStep == 4;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: applyDarkBrown),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Kembali',
                style: TextStyle(color: applyDarkBrown),
              ),
            ),
          ),
          if (!verificationActive) ...[
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton(
                onPressed: isReviewStep ? onStartVerification : onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: applyGold,
                  disabledBackgroundColor: const Color(0xFFE8E4DF),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  isReviewStep ? 'Kirim Lamaran' : 'Lanjut',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
