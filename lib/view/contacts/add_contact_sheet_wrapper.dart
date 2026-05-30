import 'package:connex/services/user/user_service.dart';
import 'package:flutter/material.dart';
import 'add_contact_sheet.dart';
import '/repositories/contact/contacts_repository.dart';

class AddContactSheetWrapper extends StatelessWidget {
  final ContactsRepository repository;
  final UserService userService;
  const AddContactSheetWrapper({
    super.key,
    required this.repository,
    required this.userService,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: media.viewInsets.bottom,
        left: 16,
        right: 16,
        top: media.size.height * 0.12,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: Material(
          elevation: 12,
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: AddContactSheet(
            repository: repository,
            userService: userService,
          ),
        ),
      ),
    );
  }
}
