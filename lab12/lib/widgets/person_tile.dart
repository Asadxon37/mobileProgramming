import 'package:material_ui/material_ui.dart';
import '../models/person.dart';
import 'person_avatar.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, this.onTap, this.trailing, this.extra});
  final Person person;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? extra; // e.g. the note on the favourites screen

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: PersonAvatar(url: person.thumbnail),
      title: Text(person.fullName),
      subtitle: Text(
        '${person.city}, ${person.country} · ${person.nat}'
        '${extra == null ? '' : '\n$extra'}',
      ),
      isThreeLine: extra != null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
