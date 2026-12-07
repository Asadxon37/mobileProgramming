import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/favourite_button.dart';

class PersonDetailsScreen extends StatefulWidget {
  const PersonDetailsScreen({super.key, required this.person});
  final Person person;

  @override
  State<PersonDetailsScreen> createState() => _PersonDetailsScreenState();
}

class _PersonDetailsScreenState extends State<PersonDetailsScreen> {
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<FavouritesCubit>().noteFor(widget.person.uuid).then((value) {
      if (mounted && value != null) _note.text = value;
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    return Scaffold(
      appBar: AppBar(title: Text(p.fullName), actions: [FavouriteButton(person: p)]),
      body: ListView(
        children: [
          Image.network(
            p.picture,
            height: 240,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox(height: 240, child: Icon(Icons.person, size: 96)),
          ),
          ListTile(leading: const Icon(Icons.email), title: Text(p.email)),
          ListTile(leading: const Icon(Icons.phone), title: Text(p.phone)),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text('${p.city}, ${p.country}'),
            subtitle: Text('Postcode ${p.postcode} · ${p.nat}'),
          ),
          ListTile(
            leading: const Icon(Icons.cake),
            title: Text('${_date(p.birthday)} (age ${p.age})'),
          ),
          ListTile(
            leading: const Icon(Icons.place),
            title: Text('${p.latitude}, ${p.longitude}'),
          ),
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              final isFav = state is FavouritesLoaded && state.uuids.contains(p.uuid);
              if (!isFav) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextField(
                      controller: _note,
                      maxLength: 120,
                      decoration: const InputDecoration(labelText: 'Note', border: OutlineInputBorder()),
                    ),
                    FilledButton(
                      onPressed: () => context.read<FavouritesCubit>().updateNote(p.uuid, _note.text),
                      child: const Text('Save note'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
