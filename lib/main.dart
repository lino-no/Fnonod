import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'models/recipe_models.dart';
import 'data/recipes_db.dart';
import 'services/note_storage.dart';
import 'screens/home_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'screens/ratio_tool_screen.dart';
import 'screens/kitchen_notes_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FoodRatioApp());
}

class FoodRatioApp extends StatelessWidget {
  const FoodRatioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '食光比例',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
        fontFamilyFallback: const ['PingFang SC', 'Microsoft YaHei'],
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  List<KitchenNote> _savedNotes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await NoteStorage.loadNotes();
    if (mounted) {
      setState(() => _savedNotes = notes);
    }
  }

  void _addNote(KitchenNote note) {
    setState(() {
      _savedNotes.insert(0, note);
    });
    NoteStorage.saveNotes(_savedNotes);
  }

  void _deleteNote(String id) {
    setState(() {
      _savedNotes.removeWhere((n) => n.id == id);
    });
    NoteStorage.saveNotes(_savedNotes);
  }

  void _openRecipe(Recipe recipe, {double initialMultiplier = 1.0}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(
          recipe: recipe,
          initialMultiplier: initialMultiplier,
          onSaveNote: _addNote,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenRecipe: (r) => _openRecipe(r),
        onGoRatioTool: () => setState(() => _tabIndex = 1),
      ),
      const RatioToolScreen(),
      KitchenNotesScreen(
        notes: _savedNotes,
        onDelete: _deleteNote,
        onReopenRecipe: (note) {
          final recipe = recipesDB.firstWhere(
            (r) => r.id == note.recipeId,
            orElse: () => recipesDB.first,
          );
          _openRecipe(recipe, initialMultiplier: note.multiplier);
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primaryLight,
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.primary), label: '首页'),
          NavigationDestination(icon: Icon(Icons.balance_outlined), selectedIcon: Icon(Icons.balance, color: AppColors.primary), label: '比例尺'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: AppColors.primary), label: '我的厨房'),
        ],
      ),
    );
  }
}
