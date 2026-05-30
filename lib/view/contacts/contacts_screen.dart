import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:connex/repositories/contact/contacts_repository.dart';
import 'package:connex/view_models/navigations/navigations_view_model.dart';
import 'package:connex/view_models/contacts/contacts_view_model.dart';
import 'package:connex/widgets/contact/contact_tile.dart';
import 'package:connex/widgets/contact/segmented_control.dart';
import 'package:connex/widgets/contact/nearby_mesh_info_card.dart';

import 'package:connex/models/contacts/contact_model.dart';
import '../chat/chat_screen.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ChangeNotifierProvider<ContactsViewModel>(
      create: (context) {
        final vm = ContactsViewModel(
          context.read<ContactsRepository>(),
          context.read<NavigationViewModel>(),
        );

        vm.navigation = _ContactsNavigator(context);
        return vm;
      },
      child: const _ContactsView(),
    );
  }
}

class _ContactsView extends StatelessWidget {
  const _ContactsView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ContactsViewModel>();

    return Column(
      children: [
        // Segmented control
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SegmentedControl(
            tabs: const ["Contacts", "Nearby"],
            selectedIndex: vm.selectedTab.index,
            onChanged: (i) =>
                vm.selectTab(i == 0 ? ContactsTab.online : ContactsTab.nearby),
          ),
        ),

        // Main content
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: vm.selectedTab == ContactsTab.online
                ? _buildOnline(vm)
                : _buildNearby(vm),
          ),
        ),
      ],
    );
  }

  Widget _buildOnline(ContactsViewModel vm) {
    final contacts = vm.filteredForActiveTab();

    if (contacts.isEmpty) {
      return const Center(child: Text('No online contacts found.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: contacts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final contact = contacts[i];
        return ContactTile(
          contact: contact,
          onTap: () => vm.onContactTapped(contact),
        );
      },
    );
  }

  Widget _buildNearby(ContactsViewModel vm) {
    final contacts = vm.filteredForActiveTab();

    if (!vm.isScanning && contacts.isEmpty) {
      return const Center(child: Text('No nearby contacts found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: (vm.isScanning ? 1 : 0) + contacts.length,
      itemBuilder: (_, i) {
        if (vm.isScanning && i == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: NearbyMeshInfoCard(),
          );
        }

        final contact = contacts[i - (vm.isScanning ? 1 : 0)];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ContactTile(
            contact: contact,
            onTap: () => vm.onContactTapped(contact),
          ),
        );
      },
    );
  }
}

class _ContactsNavigator implements ContactsNavigation {
  final BuildContext context;

  _ContactsNavigator(this.context);

  @override
  void openChat(ContactModel contact) async {
    // Fetch the conversation or create one
    // final conversation = ConversationModel(
    //   conversationId: contact.id, // deterministic ID can be updated later
    //   peerId: contact.id,
    //   title: contact.name,
    //   lastMessagePreview: '',
    //   lastMessageTime: DateTime.now(),
    //   unreadCount: 0,
    //   via: _mapTransport(contact.transport),
    //   // remove obsolete fields
    // );

    // Navigate to ChatScreen with peerId
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(peerId: contact.id)),
    );
  }
}
