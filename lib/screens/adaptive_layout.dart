import 'package:flutter/cupertino.dart';

final ContactGroupsModel contactGroupsModel = ContactGroupsModel();

const largeScreenMinWidth = 600;

class ContactGroupsModel {
  final ValueNotifier<List<ContactList>> listsNotifier = ValueNotifier(<ContactList>[]);

  ContactList findContactList(int listId) {
    return listsNotifier.value.firstWhere(
      (list) => list.id == listId,
      orElse: () => ContactList(
        id: listId,
        title: 'Unknown',
        label: 'Unknown',
        contacts: [],
      ),
    );
  }
}

class ContactList {
  final int id;
  final String title;
  final String label;
  final List<Contact> contacts;

  ContactList({
    required this.id,
    required this.title,
    required this.label,
    required this.contacts,
  });

  Map<String, List<Contact>> get alphabetizedContacts {
    final grouped = <String, List<Contact>>{};

    for (final contact in contacts) {
      final initial = contact.name.isNotEmpty
          ? contact.name[0].toUpperCase()
          : '#';
      grouped.putIfAbsent(initial, () => []).add(contact);
    }

    for (final entry in grouped.values) {
      entry.sort((a, b) => a.name.compareTo(b.name));
    }

    final sortedKeys = grouped.keys.toList()..sort();
    return Map.fromEntries(sortedKeys.map((key) => MapEntry(key, grouped[key]!)));
  }
}

class Contact {
  final int id;
  final String name;

  Contact({
    required this.id,
    required this.name,
  });
}

class AdaptiveLayout extends StatefulWidget {
  const AdaptiveLayout({super.key});

  @override
  State<AdaptiveLayout> createState() => _AdaptiveLayoutState();
}

class _AdaptiveLayoutState extends State<AdaptiveLayout> {
  int selectedListId = 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > largeScreenMinWidth;

        if (isLargeScreen) {
          return _buildLargeScreenLayout();
        } else {
          return ContactListView(listId: selectedListId);
        }
      },
    );
  }

  void _onContactListSelected(int listId) {
    setState(() {
      selectedListId = listId;
    });
  }

  Widget _buildLargeScreenLayout() {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.extraLightBackgroundGray,
      child: SafeArea(
        child: Row(
          children: [
            SizedBox(
              width: 320,
              child: ContactGroupsSidebar(
                selectedListId: selectedListId,
                onListSelected: _onContactListSelected,
              ),
            ),
            Container(width: 1, color: CupertinoColors.separator),
            Expanded(child: ContactListView(listId: selectedListId, automaticallyImplyLeading: false)),
          ],
        ),
      ),
    );
  }
}

class ContactGroupsSidebar extends StatelessWidget {
  const ContactGroupsSidebar({
    super.key,
    required this.selectedListId,
    required this.onListSelected,
  });

  final int selectedListId;
  final ValueChanged<int> onListSelected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ContactList>>(
      valueListenable: contactGroupsModel.listsNotifier,
      builder: (context, contactGroups, child) {
        return Container(
          color: CupertinoColors.extraLightBackgroundGray,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: contactGroups.length,
            separatorBuilder: (context, index) => Container(height: 1, color: CupertinoColors.separator),
            itemBuilder: (context, index) {
              final contactList = contactGroups[index];
              final selected = contactList.id == selectedListId;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onListSelected(contactList.id),
                child: Container(
                  color: selected ? CupertinoColors.systemGrey5 : const Color(0x00000000),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  child: Text(
                    contactList.title,
                    style: TextStyle(
                      color: selected ? CupertinoColors.activeBlue : CupertinoColors.label,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class ContactListView extends StatelessWidget {
  const ContactListView({
    required this.listId,
    this.automaticallyImplyLeading = true,
    super.key,
  });

  final int listId;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: ValueListenableBuilder<List<ContactList>>(
        valueListenable: contactGroupsModel.listsNotifier,
        builder: (context, contactGroups, child) {
          final contactList = contactGroupsModel.findContactList(listId);

          final contacts = contactList.alphabetizedContacts;

          return CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar.search(
                largeTitle: Text(contactList.title),
                automaticallyImplyLeading: automaticallyImplyLeading,
                searchField: const CupertinoSearchTextField(
                  suffixIcon: Icon(CupertinoIcons.mic_fill),
                  suffixMode: OverlayVisibilityMode.always,
                ),
              ),
              SliverList.list(
                children: [
                  const SizedBox(height: 20),
                  ...contacts.keys.map(
                    (initial) => ContactListSection(
                      lastInitial: initial,
                      contacts: contacts[initial]!,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class ContactListSection extends StatelessWidget {
  const ContactListSection({
    required this.lastInitial,
    required this.contacts,
    super.key,
  });

  final String lastInitial;
  final List<Contact> contacts;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(lastInitial),
        ...contacts.map((contact) => Text(contact.name)),
      ],
    );
  }
}
