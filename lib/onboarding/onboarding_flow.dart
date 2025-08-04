import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'onboarding_providers.dart';
import 'progress_bar.dart';
import 'steps/welcome_step.dart';
import 'steps/income_step.dart';
import 'steps/bills_step.dart';
import 'steps/categories_step.dart';
import 'steps/goals_step.dart';

class OnboardingFlow extends ConsumerWidget {
  const OnboardingFlow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(onboardingStepProvider);
    const steps = [
      WelcomeStep(),
      IncomeStep(),
      BillsStep(),
      CategoriesStep(),
      GoalsStep(),
    ];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            ProgressBar(step: step, total: steps.length),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: steps[step],
              ),
            ),
          ],
        ),
      ),
    );
  }
}