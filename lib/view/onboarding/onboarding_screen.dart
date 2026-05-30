import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connex/view_models/onboarding/onboarding_viewmodel.dart';
import 'package:connex/widgets/onboarding/onboarding_card.dart';

/// Entry screen for onboarding flow.
/// This widget is responsible ONLY for rendering UI
/// and reacting to ViewModel state.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Consumer<OnboardingViewModel>(
          builder: (context, vm, _) {
            /// Handle navigation reactively
            if (vm.shouldNavigateToSetup) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                Navigator.pushReplacementNamed(context, vm.nextRoute!);
              });
            }

            /// Show loading overlay if needed (non-visual UX improvement)
            if (vm.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  /// App logo
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: theme.colorScheme.surface,
                    child: Image.asset(
                      'assets/icons/splash_screen_logo.png',
                      width: 64,
                      height: 64,
                      fit: BoxFit.contain,
                      color: theme.colorScheme.primary,
                      colorBlendMode: BlendMode.srcIn,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// App title
                  Text(
                    "Connex",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// Subtitle
                  Text(
                    "Offline Messaging Platform",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color?.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  /// Onboarding pages
                  Expanded(
                    child: PageView.builder(
                      controller: vm.pageController,
                      itemCount: vm.onboardingData.length,
                      onPageChanged: vm.setPage,
                      itemBuilder: (_, index) {
                        final item = vm.onboardingData[index];
                        return OnboardingCard(
                          iconPath: item.icon,
                          title: item.title,
                          description: item.description,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Page indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      vm.onboardingData.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: vm.currentPage == index ? 16 : 8,
                        decoration: BoxDecoration(
                          color: vm.currentPage == index
                              ? theme.colorScheme.primary
                              : theme.disabledColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Navigation buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: vm.canGoBack ? vm.goBack : null,
                        child: const Text("Back"),
                      ),
                      ElevatedButton(
                        onPressed: vm.onNextPressed,
                        child: Text(vm.isLastPage ? "Get Started" : "Next"),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
