import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connex/view_models/setup_profile/setup_profile_view_model.dart';
import 'package:connex/widgets/profile/qr_code_sheet.dart';

/// UI-only screen:
/// - Renders profile setup
/// - Forwards user interactions to ViewModel
/// - Reacts to ViewModel state changes (navigation, errors)
///
class SetupProfileScreen extends StatelessWidget {
  const SetupProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Consumer<SetupProfileViewModel>(
          builder: (context, vm, _) {
            /// Navigation reaction (state-driven)
            if (vm.nextRoute != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                Navigator.pushReplacementNamed(context, vm.nextRoute!);
              });
            }

            /// Error feedback (UI responsibility)
            if (vm.errorMessage != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(vm.errorMessage!)));
                vm.clearError();
              });
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 20,
                    ),
                    child: IntrinsicHeight(child: _ProfileContent()),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Extracted UI for better rebuild control
class _ProfileContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<SetupProfileViewModel>();

    return Column(
      children: [
        const SizedBox(height: 18),

        /// Title
        Center(
          child: Column(
            children: [
              Text(
                'Setup Profile',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Create your Connex identity',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        /// Profile card
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 18),

                /// Avatar
                Center(
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: vm.avatarLetter.isEmpty
                        ? theme.colorScheme.primary.withValues(alpha: 0.12)
                        : theme.colorScheme.primary,
                    child: vm.avatarLetter.isEmpty
                        ? Icon(
                            Icons.person,
                            size: 36,
                            color: theme.colorScheme.primary,
                          )
                        : Text(
                            vm.avatarLetter,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 18),

                /// Display name input
                Text('Display Name', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),

                TextField(
                  controller: vm.nameController,
                  textAlign: vm.displayName.isEmpty
                      ? TextAlign.center
                      : TextAlign.start,
                  decoration: InputDecoration(
                    hintText: 'Enter your name',
                    filled: true,
                    fillColor: theme.cardColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: theme.colorScheme.primary,
                        width: 1.6,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// Unique ID
                Text('Your Unique ID', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.dividerColor.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Text(
                          vm.uniqueId,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: vm.copyUniqueId,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.copy_rounded,
                          color: theme.colorScheme.onPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Center(
                  child: Text(
                    'Share this ID with others to start messaging',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color?.withValues(
                        alpha: 0.7,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                /// QR Code
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) =>
                            QrCodeSheet(id: vm.uniqueId, name: vm.displayName),
                      );
                    },
                    icon: const Icon(Icons.qr_code_rounded, size: 18),
                    label: const Text('Show QR Code'),
                  ),
                ),
              ],
            ),
          ),
        ),

        const Spacer(),

        /// Continue button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: vm.isLoading ? null : vm.onContinuePressed,
            child: vm.isLoading
                ? const CircularProgressIndicator(strokeWidth: 2)
                : const Text('Continue to Connex'),
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }
}
