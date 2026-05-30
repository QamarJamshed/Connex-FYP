import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/view_models/contacts/add_contacts_view_model.dart';

class AddContactManualView extends StatelessWidget {
  const AddContactManualView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AddContactViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: vm.uidController,
          decoration: InputDecoration(
            labelText: 'Contact UID',
            hintText: 'CX-XXXXXXXX',
            suffixIcon: IconButton(
              icon: const Icon(Icons.paste),
              onPressed: () async {
                try {
                  await vm.pasteUid();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to read from clipboard'),
                      ),
                    );
                  }
                }
              },
            ),
            helperText: 'Format: CX- followed by 8 characters',
          ),
          onChanged: vm.updateUid,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: vm.nameController,
          decoration: const InputDecoration(labelText: 'Display Name'),
          onChanged: vm.updateName,
        ),
      ],
    );
  }
}
