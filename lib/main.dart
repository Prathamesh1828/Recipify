import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/recipe.dart';
import 'repository/recipe_repository.dart';
import 'bloc/recipe_bloc.dart';
import 'bloc/recipe_event.dart';
import 'bloc/theme_cubit.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register adapters only if not already registered
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(RecipeAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(IngredientAdapter());
  }

  // Open the favorites box — clear it if the schema changed
  try {
    await Hive.openBox<Recipe>('favorites');
  } catch (e) {
    await Hive.deleteBoxFromDisk('favorites');
    await Hive.openBox<Recipe>('favorites');
  }

  // Open settings box for theme persistence
  await Hive.openBox('settings');

  runApp(const MyApp());
}

class MyScrollBehavior extends MaterialScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => RecipeRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => RecipeBloc(
              repository: RepositoryProvider.of<RecipeRepository>(context),
            )..add(const SearchRecipes()), // Initiate default search
          ),
          BlocProvider(
            create: (context) => ThemeCubit(Hive.box('settings')),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'Recipe Finder',
              debugShowCheckedModeBanner: false,
              scrollBehavior: MyScrollBehavior(),
              themeMode: themeMode,
              theme: _buildTheme(Brightness.light),
              darkTheme: _buildTheme(Brightness.dark),
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.deepOrange,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark ? colorScheme.surface : const Color(0xFFF5F5F5),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? colorScheme.surface : const Color(0xFFF5F5F5),
        scrolledUnderElevation: 0, // Removes shadow when scrolled in M3
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 2,
        shadowColor: isDark ? Colors.transparent : Colors.black12,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    );
  }
}