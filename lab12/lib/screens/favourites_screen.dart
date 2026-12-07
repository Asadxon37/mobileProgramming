import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FavouritesCubit, FavouritesState>(
          builder: (context, state) =>
              Text(state is FavouritesLoaded ? 'Favourites (${state.count})' : 'Favourites'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by first or last name',
                border: OutlineInputBorder(),
              ),
              onChanged: context.read<FavouritesCubit>().search,
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) => switch (state) {
                FavouritesLoading() => const Center(child: CircularProgressIndicator()),
                FavouritesError(:final message) => Center(child: Text(message)),
                FavouritesLoaded(:final people) when people.isEmpty =>
                  const Center(child: Text('No favourites yet. Tap the star on a person.')),
                FavouritesLoaded(:final people) => ListView.builder(
                    itemCount: people.length,
                    itemBuilder: (context, i) {
                      final person = people[i];
                      return Dismissible(
                        key: ValueKey(person.uuid),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => context.read<FavouritesCubit>().remove(person.uuid),
                        child: PersonTile(
                          person: person,
                          extra: person.note,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => PersonDetailsScreen(person: person)),
                          ),
                        ),
                      );
                    },
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
