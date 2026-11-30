import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/products_cubit.dart';
import 'data/product_api.dart';
import 'screens/products_screen.dart';

void main() {
  runApp(const ApiCatalogApp());
}

class ApiCatalogApp extends StatelessWidget {
  const ApiCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ProductApi>(
      create: (_) => ProductApi(),
      child: BlocProvider<ProductsCubit>(
        create: (context) => ProductsCubit(context.read<ProductApi>())..load(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'API Catalog',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            useMaterial3: true,
          ),
          home: const ProductsScreen(),
        ),
      ),
    );
  }
}