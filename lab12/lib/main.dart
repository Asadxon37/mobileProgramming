import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final prefs = await SharedPreferences.getInstance();
    final db = await FavouritesDb.open();
    runApp(PeopleBookApp(settings: SettingsStore(prefs), favourites: db));
  } catch (e, st) {
    runApp(MaterialApp(
      home: Scaffold(
        body: SafeArea(child: SingleChildScrollView(child: Text('STARTUP ERROR:\n$e\n\n$st'))),
      ),
    ));
  }
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings, required this.favourites});
  final SettingsStore settings;
  final FavouritesDb favourites;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: favourites),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (c) => SettingsCubit(c.read<SettingsStore>())),
          BlocProvider(create: (c) => PeopleCubit(c.read<PeopleApi>(), c.read<SettingsStore>())..load()),
          BlocProvider(create: (c) => FavouritesCubit(c.read<FavouritesDb>())..load()),
        ],
        // Changing page size or nationalities reloads the list.
        child: BlocListener<SettingsCubit, Settings>(
          listenWhen: (a, b) => a.pageSize != b.pageSize || !listEquals(a.nationalities, b.nationalities),
          listener: (context, _) => context.read<PeopleCubit>().load(),
          child: BlocBuilder<SettingsCubit, Settings>(
            buildWhen: (a, b) => a.darkMode != b.darkMode,
            builder: (context, s) => MaterialApp(
              title: 'People Book',
              themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
              theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
              darkTheme: ThemeData(
                colorSchemeSeed: Colors.indigo,
                brightness: Brightness.dark,
                useMaterial3: true,
              ),
              home: const PeopleScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
