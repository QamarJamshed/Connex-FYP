import 'package:connex/models/enums/add_contact_result.dart';
import 'package:connex/services/user/user_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/view_models/contacts/add_contacts_view_model.dart';
import '/repositories/contact/contacts_repository.dart';
import 'add_contact_manual_view.dart';
import 'add_contact_qr_view.dart';

enum AddContactMode { manual, qr }

class AddContactSheet extends StatefulWidget {
  final ContactsRepository repository;
  final UserService userService;
  const AddContactSheet({
    super.key,
    required this.repository,
    required this.userService,
  });

  @override
  State<AddContactSheet> createState() => _AddContactSheetState();
}

class _AddContactSheetState extends State<AddContactSheet> {
  AddContactMode _mode = AddContactMode.manual;
  bool _showSuccess = false;
  bool _handledSuccess = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          AddContactViewModel(widget.repository, widget.userService),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<AddContactViewModel>(
            builder: (_, vm, __) {
              return StreamBuilder<AddContactResult>(
                stream: vm.results,
                builder: (context, snapshot) {
                  if (snapshot.data == AddContactResult.success &&
                      !_handledSuccess) {
                    _handledSuccess = true;

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      // Show success message
                      // final name = vm.lastAddedContact?.name ?? 'Unknown';

                      // Show Snackbar
                      // ScaffoldMessenger.of(context).showSnackBar(
                      //   SnackBar(
                      //     content: Text('Contact "$name" added successfully'),
                      //     duration: const Duration(seconds: 3),
                      //     action: SnackBarAction(
                      //       label: 'UNDO',
                      //       onPressed: vm.undoLastAdd,
                      //     ),
                      //   ),
                      // );
                      Future.delayed(const Duration(milliseconds: 00), () {
                        if (context.mounted) {
                          Navigator.of(
                            context,
                          ).pop(vm.uidController.text.trim());
                        }
                      });
                      // Reset success state after 3 seconds to ensure smooth transition
                      Future.delayed(const Duration(seconds: 3), () {
                        if (context.mounted) {
                          setState(() {
                            _showSuccess = false;
                          });
                        }
                      });

                      // Close the sheet after a brief delay to let Snackbar show
                    });
                  }

                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _showSuccess
                        ? const _SuccessView(key: ValueKey('success'))
                        : _FormView(
                            key: const ValueKey('form'),
                            mode: _mode,
                            onModeChanged: (m) => setState(() => _mode = m),
                            vm: vm,
                          ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

/* ---------------- FORM VIEW ---------------- */

class _FormView extends StatelessWidget {
  final AddContactMode mode;
  final ValueChanged<AddContactMode> onModeChanged;
  final AddContactViewModel vm;

  const _FormView({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.vm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Header(onClose: () => Navigator.pop(context)),
        const SizedBox(height: 16),

        _ModeSwitcher(mode: mode, onChanged: onModeChanged),

        const SizedBox(height: 16),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: mode == AddContactMode.manual
              ? const AddContactManualView(key: ValueKey('manual'))
              : const AddContactQRView(key: ValueKey('qr')),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: (!vm.canSubmit || vm.loading)
                ? null
                : (mode == AddContactMode.manual
                      ? vm.addManualContact
                      : vm.addQrContact),
            icon: vm.loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.person_add),
            label: const Text('Add Contact'),
          ),
        ),
      ],
    );
  }
}

/* ---------------- SUCCESS VIEW ---------------- */

class _SuccessView extends StatelessWidget {
  const _SuccessView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              size: 40,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Contact Added',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------------- HEADER & TABS ---------------- */

class _Header extends StatelessWidget {
  final VoidCallback onClose;
  const _Header({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.person_add),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Contact',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 4),
              Text(
                'Add a new contact by scanning their QR code or entering their UID.',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        IconButton(icon: const Icon(Icons.close), onPressed: onClose),
      ],
    );
  }
}

class _ModeSwitcher extends StatelessWidget {
  final AddContactMode mode;
  final ValueChanged<AddContactMode> onChanged;

  const _ModeSwitcher({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _Tab(
            selected: mode == AddContactMode.manual,
            icon: Icons.text_fields,
            label: 'Manual',
            onTap: () => onChanged(AddContactMode.manual),
          ),
          _Tab(
            selected: mode == AddContactMode.qr,
            icon: Icons.qr_code_scanner,
            label: 'Scan QR',
            onTap: () => onChanged(AddContactMode.qr),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Tab({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : theme.iconTheme.color,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : null,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
