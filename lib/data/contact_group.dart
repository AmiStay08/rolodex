import 'package:flutter/cupertino.dart';

final contactGroupsModel = ContactGroupsModel();

class ContactGroupsModel {
  final ValueNotifier<List<ContactGroup>> listsNotifier =
      ValueNotifier<List<ContactGroup>>([
    ContactGroup(id: 0, label: 'Family', contacts: [
      Contact(name: 'Alice'),
      Contact(name: 'Bob'),
    ]),
    ContactGroup(id: 1, label: 'Friends', contacts: [
      Contact(name: 'Charlie'),
      Contact(name: 'Dana'),
    ]),
  ]);
}

class ContactGroup {
  final int id;
  final String label;
  final List<Contact> contacts;

  const ContactGroup({
    required this.id,
    required this.label,
    required this.contacts,
  });

  @override
  String toString() => 'ContactGroup(id: $id, label: $label)';
}

class Contact {
  final String name;

  const Contact({required this.name});
}

void main() {
  runApp(const RolodexApp());
}

class RolodexApp extends StatelessWidget {
  const RolodexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Rolodex',
      theme: CupertinoThemeData(
        barBackgroundColor: CupertinoDynamicColor.withBrightness(
          color: Color(0xFFF9F9F9),
          darkColor: Color(0xFF1D1D1D),
        ),
      ),
      home: CupertinoPageScaffold(child: Center(child: Text('Hello Rolodex!'))),
    );
  }
}

class ContactGroupsPage extends StatelessWidget {
  const ContactGroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _ContactGroupsView(
      onListSelected: (list) => Navigator.of(context).push(
        CupertinoPageRoute<void>(
          title: list.label,
          builder: (context) => ContactListsPage(listId: list.id),
        ),
      ),
    );
  }
}

class ContactListsPage extends StatelessWidget {
  final int listId;

  const ContactListsPage({super.key, required this.listId});

  @override
  Widget build(BuildContext context) {
    final ContactGroup contactGroup = contactGroupsModel.listsNotifier.value.firstWhere(
      (group) => group.id == listId,
      orElse: () => ContactGroup(id: listId, label: 'Unknown', contacts: []),
    );

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(contactGroup.label),
      ),
      child: SafeArea(
        child: ListView.builder(
          itemCount: contactGroup.contacts.length,
          itemBuilder: (context, index) {
            final contact = contactGroup.contacts[index];
            return CupertinoListTile(
              title: Text(contact.name),
            );
          },
        ),
      ),
    );
  }
}

class _ContactGroupsView extends StatelessWidget {
  const _ContactGroupsView({
    required this.onListSelected,
  });

  final ValueChanged<ContactGroup> onListSelected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ContactGroup>>(
      valueListenable: contactGroupsModel.listsNotifier,
      builder: (context, contactLists, child) {
        const groupIcon = Icon(
          CupertinoIcons.group,
          weight: 900,
          size: 32,
        );

        const pairIcon = Icon(
          CupertinoIcons.person_2,
          weight: 900,
          size: 24,
        );

        return CupertinoListSection.insetGrouped(
          header: const Text('iPhone'),
          children: [
            for (final ContactGroup contactList in contactLists)
              CupertinoListTile(
                leading: contactList.id == 0 ? groupIcon : pairIcon,
                title: Text(contactList.label),
                trailing: _buildTrailing(contactList.contacts, context),
                onTap: () => onListSelected(contactList),
              ),
          ],
        );
      },
    );
  }
  
  Widget _buildTrailing(List<Contact> contacts, BuildContext context) {
  final TextStyle style = CupertinoTheme.of(
    context,
  ).textTheme.textStyle.copyWith(color: CupertinoColors.systemGrey);

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(contacts.length.toString(), style: style),
      const Icon(
        CupertinoIcons.forward,
        color: CupertinoColors.systemGrey3,
        size: 18,
      ),
    ],
  );
}

}
