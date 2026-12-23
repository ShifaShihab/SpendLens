import 'package:flutter_contacts/flutter_contacts.dart';


class FriendContact {
  final String name;
  final String phone;

  FriendContact({required this.name, required this.phone});
}

Future<FriendContact?> pickFriendFromContacts() async {
  // Requests permission cleanly; opens system contact list
  if (!await FlutterContacts.requestPermission(readonly: true)) {
    return null;
  }

  final contact = await FlutterContacts.openExternalPick();
  if (contact == null) return null;

  final fullContact = await FlutterContacts.getContact(
    contact.id,
    withProperties: true,
  );
  if (fullContact == null) return null;

  final phone = fullContact.phones.isNotEmpty
      ? fullContact.phones.first.number
      : '';

  return FriendContact(
    name: fullContact.displayName,
    phone: phone,
  );
}
