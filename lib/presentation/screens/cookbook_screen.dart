import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/recipe_model.dart';
import '../../logic/game_controller.dart';
import '../../data/local/database_helper.dart';

class CookbookScreen extends ConsumerStatefulWidget {
  const CookbookScreen({super.key});

  @override
  ConsumerState<CookbookScreen> createState() => _CookbookScreenState();
}

class _CookbookScreenState extends ConsumerState<CookbookScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.88);
  int _currentPage = 0;
  List<Recipe> _recipes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecipesFromDB();
  }

  Future<void> _loadRecipesFromDB() async {
    print('--> [COOKBOOK] Requesting recipes from DatabaseHelper...');
    final data = await DatabaseHelper.instance.getAllRecipes();

    setState(() {
      _recipes = data.where((recipe) => recipe.id == 'karniyarik').toList();
      _isLoading = false;
    });
    print(
      '--> [COOKBOOK] State updated with ${_recipes.length} recipes from SQLite.',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF3E2723),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFFD54F)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF3E2723),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFFFFD54F),
                  size: 28,
                ),
                SizedBox(width: 10),
                Text(
                  'BABAANNENİN YEMEK KİTABI',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Color(0xFFFFD54F),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'SQLite Veritabanından Yüklenen Tarifler',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                reverse: true,
                itemCount: _recipes.isEmpty ? 0 : _recipes.length + 1,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  if (index == _recipes.length) {
                    return _buildComingSoonPage();
                  }
                  return _buildBookPage(_recipes[index], index);
                },
              ),
            ),

            if (_currentPage < _recipes.length)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _recipes.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 16,
                    ),
                    width: _currentPage == i ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? const Color(0xFFFFD54F)
                          : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildComingSoonPage() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 16,
            spreadRadius: 2,
            offset: Offset(4, 6),
          ),
        ],
        border: Border.all(color: const Color(0xFFD7CCC8), width: 2),
      ),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, size: 64, color: Colors.deepOrange),
              SizedBox(height: 16),
              Text(
                'Diğer tarifler yakında!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Keep the existing _buildBookPage method below...
  Widget _buildBookPage(Recipe recipe, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6), // Old recipe parchment color
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 16,
            spreadRadius: 2,
            offset: Offset(4, 6),
          ),
        ],
        border: Border.all(color: const Color(0xFFD7CCC8), width: 2),
      ),
      child: Stack(
        children: [
          // Left page binding crease shadow
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 24,
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(14),
                ),
                gradient: LinearGradient(
                  colors: [Colors.black26, Colors.transparent],
                ),
              ),
            ),
          ),

          // Page Content
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 24, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.deepOrange.shade300,
                              width: 3,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              index == 0
                                  ? Icons.eco_rounded
                                  : (index == 1
                                        ? Icons.soup_kitchen_rounded
                                        : Icons.restaurant_rounded),
                              size: 64,
                              color: Colors.deepOrange,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          recipe.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'serif',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4E342E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.brown.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Zorluk: ${recipe.difficulty} • Süre: 3 Dakika',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.brown.shade800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          recipe.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                            height: 1.4,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Gerekli Malzemeler (${recipe.requiredIngredients.length} adet):',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.brown,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          children: recipe.requiredIngredients
                              .map(
                                (ing) => Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(
                                    ing.toUpperCase(),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  backgroundColor: Colors.white,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 4,
                    ),
                    onPressed: () {
                      // 1. Set the chosen recipe in state
                      ref.read(gameProvider.notifier).selectRecipe(recipe.id);

                      // 2. Pop back to the KitchenScreen
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text(
                      'BU MENÜYÜ PİŞİR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
