class Recipe {
  final String id;
  final String name;
  final String description;
  final String difficulty;
  final int cookingTimeSeconds;
  final List<String> requiredIngredients;
  final bool isUnlocked;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.difficulty,
    required this.cookingTimeSeconds,
    required this.requiredIngredients,
    this.isUnlocked = true,
  });
}

// Initial mock recipes (we will load these from SQLite later)
final List<Recipe> sampleRecipes = [
  const Recipe(
    id: 'dolma',
    name: 'Zeytinyağlı Sebze Dolması',
    description: 'Pirinç, Sebze ve Zeytinyağı ile harmanlanmış geleneksel iftar lezzeti.',
    difficulty: 'Orta',
    cookingTimeSeconds: 180,
    requiredIngredients: ['zucchini', 'rice', 'skibidi', 'spices'],
  ),
  const Recipe(
    id: 'corba',
    name: 'Süzme Mercimek Çorbası',
    description: 'İftarların vazgeçilmezi sıcacık, tereyağlı mercimek çorbası.',
    difficulty: 'Kolay',
    cookingTimeSeconds: 120,
    requiredIngredients: ['lentils', 'onion', 'butter', 'spices'],
  ),
  const Recipe(
    id: 'karniyarik',
    name: 'Karnıyarık',
    description: 'Kızarmış patlıcan yatağında kıymalı, domatesli nefis ziyafet.',
    difficulty: 'Zor',
    cookingTimeSeconds: 210,
    requiredIngredients: ['eggplant', 'minced_meat', 'tomato_paste', 'onion'],
  ),
];