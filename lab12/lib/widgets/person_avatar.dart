import 'package:material_ui/material_ui.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.url, this.size = 48});
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Icon(Icons.person, size: size * 0.6),
          ),
        ),
      ),
    );
  }
}
