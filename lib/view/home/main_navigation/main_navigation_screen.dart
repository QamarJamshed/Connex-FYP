import 'dart:async';
import 'package:connex/services/user/user_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:connex/view/home/chats_screen.dart';
import 'package:connex/view/contacts/contacts_screen.dart';
import 'package:connex/view/setting/settings_screen.dart';
import 'package:connex/view/home/navigations/bottom_nav_bar.dart';

import 'package:connex/view_models/navigations/navigations_view_model.dart';

import 'package:connex/view/contacts/add_contact_sheet_wrapper.dart';
import 'package:connex/repositories/contact/contacts_repository.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NavigationViewModel>().attachController(_pageController);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navVM = context.watch<NavigationViewModel>();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(140),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _buildDynamicAppBar(navVM.currentIndex),
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: navVM.onPageChanged,
        children: const [ChatsScreen(), ContactsScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: BottomNavBar(pageController: _pageController),
    );
  }

  Widget _buildDynamicAppBar(int index) {
    switch (index) {
      case 0:
        return const _HomeAppBar(key: ValueKey('home'));
      case 1:
        return const _ContactsAppBar(key: ValueKey('contacts'));
      case 2:
        return const _SettingsAppBar(key: ValueKey('settings'));
      default:
        return const SizedBox.shrink();
    }
  }
}

/* ----------------- APP BARS & SHARED WIDGETS ----------------- */

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 72,
      titleSpacing: 16,
      title: Text(
        'Connex',
        style: theme.textTheme.bodyLarge?.copyWith(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: theme.primaryColor,
        ),
      ),
      actions: [
        _AddButton(
          onTap: () => context.read<NavigationViewModel>().goToContacts(),
        ),
      ],
      bottom: const _SearchBar(hint: 'Search chats...'),
    );
  }
}

class _ContactsAppBar extends StatelessWidget {
  const _ContactsAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 72,
      titleSpacing: 16,
      title: Text(
        'Contacts',
        style: theme.textTheme.bodyLarge?.copyWith(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: theme.primaryColor,
        ),
      ),
      actions: [
        _AddButton(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              barrierColor: Colors.black54,
              builder: (_) => AddContactSheetWrapper(
                repository: context.read<ContactsRepository>(),
                userService: context.read<UserService>(),
              ),
            );
          },
        ),
      ],
      bottom: const _SearchBar(hint: 'Search contacts...'),
    );
  }
}

class _SettingsAppBar extends StatelessWidget {
  const _SettingsAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 72,
      titleSpacing: 16,
      title: Text(
        'Settings',
        style: theme.textTheme.bodyLarge?.copyWith(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: theme.primaryColor,
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

/* ---------------- SEARCH BAR WITH DEBOUNCE ---------------- */

class _SearchBar extends StatefulWidget implements PreferredSizeWidget {
  final String hint;
  const _SearchBar({required this.hint});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  Timer? _debounce;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<NavigationViewModel>().updateSearch(value);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      child: TextField(
        onChanged: _onChanged,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(40),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
