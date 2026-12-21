import '../models/ingredient.dart';
import '../models/recipe.dart';

/// Sample data for the CookLogic app
///
/// This file contains hardcoded ingredients and recipes for testing
/// and development purposes.
class SampleData {
  /// List of all available ingredients
  /// Note: This list is now mutable to support adding new ingredients from user recipes
  static List<Ingredient> ingredients = [
    // Dairy
    const Ingredient(id: 'egg', name: 'Egg', category: 'dairy'),

    const Ingredient(id: 'milk', name: 'Milk', category: 'dairy'),

    const Ingredient(id: 'butter', name: 'Butter', category: 'dairy'),

    const Ingredient(id: 'cheese', name: 'Cheese', category: 'dairy'),

    const Ingredient(id: 'yogurt', name: 'Yogurt', category: 'dairy'),

    const Ingredient(id: 'margarine', name: 'Margarine', category: 'dairy'),

    const Ingredient(id: 'ghee', name: 'Ghee', category: 'dairy'),

    const Ingredient(id: 'cream', name: 'Heavy Cream', category: 'dairy'),

    const Ingredient(id: 'evaporated_milk', name: 'Evaporated Milk', category: 'dairy'),

    const Ingredient(id: 'feta', name: 'Feta Cheese', category: 'dairy'),

    const Ingredient(id: 'mozzarella', name: 'Mozzarella', category: 'dairy'),

    const Ingredient(id: 'cheddar', name: 'Cheddar Cheese', category: 'dairy'),

    const Ingredient(id: 'sour_cream', name: 'Sour Cream', category: 'dairy'),

    // Vegetables
    const Ingredient(id: 'tomato', name: 'Tomato', category: 'vegetables'),

    const Ingredient(id: 'onion', name: 'Onion', category: 'vegetables'),

    const Ingredient(id: 'garlic', name: 'Garlic', category: 'vegetables'),

    const Ingredient(id: 'lettuce', name: 'Lettuce', category: 'vegetables'),

    const Ingredient(id: 'carrot', name: 'Carrot', category: 'vegetables'),

    const Ingredient(id: 'potato', name: 'Potato', category: 'vegetables'),

    const Ingredient(id: 'bell_pepper', name: 'Bell Pepper', category: 'vegetables'),

    const Ingredient(id: 'spinach', name: 'Spinach', category: 'vegetables'),

    const Ingredient(id: 'shallot', name: 'Shallot', category: 'vegetables'),

    const Ingredient(id: 'leek', name: 'Leek', category: 'vegetables'),

    const Ingredient(id: 'sweet_potato', name: 'Sweet Potato', category: 'vegetables'),

    const Ingredient(id: 'parsnip', name: 'Parsnip', category: 'vegetables'),

    const Ingredient(id: 'kale', name: 'Kale', category: 'vegetables'),

    const Ingredient(id: 'swiss_chard', name: 'Swiss Chard', category: 'vegetables'),

    const Ingredient(id: 'cabbage', name: 'Cabbage', category: 'vegetables'),

    const Ingredient(id: 'zucchini', name: 'Zucchini', category: 'vegetables'),

    const Ingredient(id: 'cucumber', name: 'Cucumber', category: 'vegetables'),

    // Meat
    const Ingredient(id: 'chicken', name: 'Chicken Breast', category: 'meat'),

    const Ingredient(id: 'beef', name: 'Ground Beef', category: 'meat'),

    const Ingredient(id: 'pork', name: 'Pork Chop', category: 'meat'),

    const Ingredient(id: 'bacon', name: 'Bacon', category: 'meat'),

    const Ingredient(id: 'turkey', name: 'Turkey Breast', category: 'meat'),

    const Ingredient(id: 'lamb', name: 'Lamb', category: 'meat'),

    const Ingredient(id: 'ham', name: 'Ham', category: 'meat'),

    // Grains
    const Ingredient(id: 'flour', name: 'All-Purpose Flour', category: 'grains'),

    const Ingredient(id: 'rice', name: 'White Rice', category: 'grains'),

    const Ingredient(id: 'pasta', name: 'Pasta', category: 'grains'),

    const Ingredient(id: 'bread', name: 'Bread', category: 'grains'),

    const Ingredient(id: 'corn_starch', name: 'Corn Starch', category: 'grains'),

    const Ingredient(id: 'quinoa', name: 'Quinoa', category: 'grains'),

    const Ingredient(id: 'couscous', name: 'Couscous', category: 'grains'),

    // Oils & Condiments
    const Ingredient(id: 'olive_oil', name: 'Olive Oil', category: 'condiments'),

    const Ingredient(id: 'salt', name: 'Salt', category: 'condiments'),

    const Ingredient(id: 'pepper', name: 'Black Pepper', category: 'condiments'),

    const Ingredient(id: 'sugar', name: 'Sugar', category: 'condiments'),

    const Ingredient(id: 'honey', name: 'Honey', category: 'condiments'),

    const Ingredient(id: 'vegetable_oil', name: 'Vegetable Oil', category: 'condiments'),

    const Ingredient(id: 'sunflower_oil', name: 'Sunflower Oil', category: 'condiments'),

    const Ingredient(id: 'maple_syrup', name: 'Maple Syrup', category: 'condiments'),

    const Ingredient(id: 'soy_sauce', name: 'Soy Sauce', category: 'condiments'),

    const Ingredient(id: 'tomato_paste', name: 'Tomato Paste', category: 'condiments'),

    const Ingredient(id: 'tomato_sauce', name: 'Tomato Sauce', category: 'condiments'),

    // Fruits
    const Ingredient(id: 'apple', name: 'Apple', category: 'fruits'),

    const Ingredient(id: 'banana', name: 'Banana', category: 'fruits'),

    const Ingredient(id: 'lemon', name: 'Lemon', category: 'fruits'),

    const Ingredient(id: 'orange', name: 'Orange', category: 'fruits'),

    const Ingredient(id: 'pear', name: 'Pear', category: 'fruits'),

    const Ingredient(id: 'mango', name: 'Mango', category: 'fruits'),

    const Ingredient(id: 'lime', name: 'Lime', category: 'fruits'),

    const Ingredient(id: 'grapefruit', name: 'Grapefruit', category: 'fruits'),

    // Spices
    const Ingredient(id: 'paprika', name: 'Paprika', category: 'spices'),

    const Ingredient(id: 'cinnamon', name: 'Cinnamon', category: 'spices'),

    const Ingredient(id: 'oregano', name: 'Oregano', category: 'spices'),

    const Ingredient(id: 'cayenne', name: 'Cayenne Pepper', category: 'spices'),

    const Ingredient(id: 'chili_powder', name: 'Chili Powder', category: 'spices'),

    const Ingredient(id: 'thyme', name: 'Thyme', category: 'spices'),

    const Ingredient(id: 'basil', name: 'Basil', category: 'spices'),

    const Ingredient(id: 'marjoram', name: 'Marjoram', category: 'spices'),

    const Ingredient(id: 'nutmeg', name: 'Nutmeg', category: 'spices'),

    const Ingredient(id: 'allspice', name: 'Allspice', category: 'spices'),

    const Ingredient(id: 'garlic_powder', name: 'Garlic Powder', category: 'spices'),

    // Other
    const Ingredient(id: 'water', name: 'Water', category: 'other'),

    const Ingredient(id: 'vinegar', name: 'Vinegar', category: 'other'),

    const Ingredient(id: 'baking_powder', name: 'Baking Powder', category: 'other'),

    const Ingredient(id: 'baking_soda', name: 'Baking Soda', category: 'other'),
  ];

  /// List of all available recipes
  /// Note: This list is now mutable to support adding new recipes from users
  static List<Recipe> recipes = [
    // Breakfast recipes
    const Recipe(
      id: 'scrambled_eggs',
      title: 'Scrambled Eggs',
      description: 'Classic scrambled eggs with a creamy texture',
      requiredIngredientIds: ['egg', 'butter', 'salt', 'pepper'],
      ingredientQuantities: {
        'egg': '4 pieces',
        'butter': '1 tbsp',
        'salt': 'to taste',
        'pepper': 'to taste',
      },
      instructions: '1. Whisk eggs with salt and pepper. 2. Melt butter in a pan. 3. Pour eggs and cook on low heat, stirring gently. 4. Serve when eggs are softly set.',
      prepTimeMinutes: 10,
      servings: 2,
      category: 'breakfast',
      difficulty: 1.0,
    ),

    const Recipe(
      id: 'omelette',
      title: 'French Omelette',
      description: 'A simple yet elegant French-style omelette',
      requiredIngredientIds: ['egg', 'butter', 'salt', 'pepper'],
      ingredientQuantities: {
        'egg': '3 pieces',
        'butter': '1 tbsp',
        'salt': 'to taste',
        'pepper': '1 pinch',
      },
      instructions: '1. Whisk eggs with salt and pepper. 2. Melt butter in a non-stick pan. 3. Pour eggs and cook without stirring. 4. Fold and serve.',
      prepTimeMinutes: 15,
      servings: 1,
      category: 'breakfast',
      difficulty: 2.0,
    ),

    const Recipe(
      id: 'pancakes',
      title: 'Fluffy Pancakes',
      description: 'Light and fluffy pancakes perfect for breakfast',
      requiredIngredientIds: ['flour', 'egg', 'milk', 'sugar', 'baking_powder', 'butter'],
      ingredientQuantities: {
        'flour': '1 1/2 cups',
        'egg': '1 piece',
        'milk': '1 1/4 cups',
        'sugar': '2 tbsp',
        'baking_powder': '1 tbsp',
        'butter': '3 tbsp',
      },
      instructions: '1. Mix dry ingredients. 2. Add wet ingredients and mix. 3. Cook on buttered pan until bubbles form. 4. Flip and cook other side.',
      prepTimeMinutes: 20,
      servings: 4,
      category: 'breakfast',
      difficulty: 2.0,
    ),

    const Recipe(
      id: 'zucchini_fritters',
      title: 'Zucchini Fritters',
      description: 'Crispy golden zucchini pancakes - a quick way to use up zucchini',
      requiredIngredientIds: ['zucchini', 'flour', 'egg', 'salt', 'pepper', 'vegetable_oil'],
      ingredientQuantities: {
        'zucchini': '450 g',
        'flour': '3 tbsp',
        'egg': '2 pieces',
        'salt': '1 tsp',
        'pepper': 'to taste',
        'vegetable_oil': '3 tbsp',
      },
      instructions: '1. Grate zucchini, salt it, and let sit 10 minutes, then squeeze out the water. 2. Mix with eggs, flour, salt, and pepper into a thick batter. 3. Heat a thin layer of oil in a skillet. 4. Drop spoonfuls of batter and flatten slightly. 5. Fry 2-3 minutes per side until golden. 6. Drain on paper towels and serve warm.',
      prepTimeMinutes: 25,
      servings: 4,
      category: 'breakfast',
      difficulty: 2.0,
    ),

    // Lunch recipes
    const Recipe(
      id: 'grilled_cheese',
      title: 'Grilled Cheese Sandwich',
      description: 'Classic comfort food - crispy bread with melted cheese',
      requiredIngredientIds: ['bread', 'cheese', 'butter'],
      ingredientQuantities: {
        'bread': '2 slices',
        'cheese': '2 slices',
        'butter': '1 tbsp',
      },
      instructions: '1. Butter one side of each bread slice. 2. Place cheese between bread. 3. Grill in pan until golden and cheese is melted.',
      prepTimeMinutes: 10,
      servings: 1,
      category: 'lunch',
      difficulty: 1.0,
    ),

    const Recipe(
      id: 'caesar_salad',
      title: 'Caesar Salad',
      description: 'Fresh romaine lettuce with creamy Caesar dressing',
      requiredIngredientIds: ['lettuce', 'cheese', 'olive_oil', 'lemon', 'salt', 'pepper'],
      ingredientQuantities: {
        'lettuce': '150 g',
        'cheese': '1/3 cup',
        'olive_oil': '1 tbsp',
        'lemon': '1/2 lemon',
        'salt': '1 pinch',
        'pepper': 'to taste',
      },
      instructions: '1. Wash and dry lettuce. 2. Make dressing with olive oil, lemon, salt, pepper. 3. Toss lettuce with dressing. 4. Top with grated cheese.',
      prepTimeMinutes: 15,
      servings: 2,
      category: 'lunch',
      difficulty: 2.0,
    ),

    const Recipe(
      id: 'chicken_stir_fry',
      title: 'Chicken Stir Fry',
      description: 'Quick and healthy chicken stir fry with vegetables',
      requiredIngredientIds: [
        'chicken',
        'onion',
        'bell_pepper',
        'garlic',
        'olive_oil',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'chicken': '350 g',
        'onion': '1 piece',
        'bell_pepper': '1 piece',
        'garlic': '2 cloves',
        'olive_oil': '2 tbsp',
        'salt': '1 pinch',
        'pepper': 'to taste',
      },
      instructions: '1. Cut chicken into strips. 2. Heat oil in pan. 3. Stir fry chicken until cooked. 4. Add vegetables and cook until tender. 5. Season with salt and pepper.',
      prepTimeMinutes: 25,
      servings: 3,
      category: 'lunch',
      difficulty: 3.0,
    ),

    const Recipe(
      id: 'vegetable_soup',
      title: 'Homemade Vegetable Soup',
      description: 'A hearty one-pot vegetable soup, great for using up veggies on hand',
      requiredIngredientIds: [
        'tomato',
        'onion',
        'garlic',
        'carrot',
        'potato',
        'cabbage',
        'tomato_paste',
        'olive_oil',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'tomato': '1 can (400 g)',
        'onion': '1 piece',
        'garlic': '3 cloves',
        'carrot': '3 pieces',
        'potato': '3 pieces',
        'cabbage': '500 g',
        'tomato_paste': '2 tbsp',
        'olive_oil': '2 tbsp',
        'salt': '1 tsp',
        'pepper': '1/2 tsp',
      },
      instructions: '1. Heat olive oil in a large pot and cook the chopped onion about 5 minutes until soft. 2. Add garlic, carrots, and tomato paste; cook 1-2 minutes until fragrant. 3. Stir in diced tomatoes, potatoes, and cabbage, then pour in about 6 cups of water or broth. 4. Season with salt and pepper, bring to a boil, then cover and simmer 25-30 minutes until tender. 5. Taste, adjust seasoning, and serve hot.',
      prepTimeMinutes: 40,
      servings: 6,
      category: 'lunch',
      difficulty: 2.0,
    ),

    const Recipe(
      id: 'cucumber_salad',
      title: 'Greek Cucumber Salad',
      description:
          'A fresh Greek-style salad with crisp cucumber, feta, and lemon-olive oil dressing',
      requiredIngredientIds: [
        'cucumber',
        'tomato',
        'onion',
        'feta',
        'lemon',
        'olive_oil',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'cucumber': '1 piece',
        'tomato': '3 pieces',
        'onion': '1/4 cup',
        'feta': '120 g',
        'lemon': '1 piece',
        'olive_oil': '3 tbsp',
        'salt': '1/2 tsp',
        'pepper': '1 pinch',
      },
      instructions: '1. Slice the cucumber and tomatoes thinly and thinly slice the onion. 2. Crumble the feta over the vegetables in a bowl. 3. Whisk lemon juice with olive oil, salt, and pepper. 4. Pour the dressing over the salad, toss gently, and serve cold.',
      prepTimeMinutes: 15,
      servings: 4,
      category: 'lunch',
      difficulty: 1.0,
    ),

    // Dinner recipes
    const Recipe(
      id: 'spaghetti_bolognese',
      title: 'Spaghetti Bolognese',
      description: 'Classic Italian pasta with rich meat sauce',
      requiredIngredientIds: [
        'pasta',
        'beef',
        'onion',
        'garlic',
        'tomato',
        'olive_oil',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'pasta': '300 g',
        'beef': '300 g',
        'onion': '1 piece',
        'garlic': '2 cloves',
        'tomato': '1 can (400 g)',
        'olive_oil': '1 tbsp',
        'salt': 'to taste',
        'pepper': 'to taste',
      },
      instructions: '1. Cook pasta. 2. Brown beef in pan. 3. Add onion, garlic, tomato. 4. Simmer sauce. 5. Mix with pasta.',
      prepTimeMinutes: 45,
      servings: 4,
      category: 'dinner',
      difficulty: 3.0,
    ),

    const Recipe(
      id: 'roast_chicken',
      title: 'Roast Chicken',
      description: 'Whole roasted chicken with herbs',
      requiredIngredientIds: ['chicken', 'butter', 'salt', 'pepper', 'paprika', 'garlic'],
      ingredientQuantities: {
        'chicken': '1 piece (1.8 kg)',
        'butter': '1/4 cup',
        'salt': '1 tsp',
        'pepper': '1/2 tsp',
        'paprika': '2 tbsp',
        'garlic': '2 cloves',
      },
      instructions: '1. Preheat oven. 2. Rub chicken with butter and spices. 3. Roast for 1.5 hours. 4. Rest before serving.',
      prepTimeMinutes: 90,
      servings: 4,
      category: 'dinner',
      difficulty: 4.0,
    ),

    const Recipe(
      id: 'beef_stew',
      title: 'Beef Stew',
      description: 'Hearty beef stew with vegetables',
      requiredIngredientIds: [
        'beef',
        'onion',
        'carrot',
        'potato',
        'garlic',
        'olive_oil',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'beef': '900 g',
        'onion': '1 piece',
        'carrot': '4 pieces',
        'potato': '450 g',
        'garlic': '4 cloves',
        'olive_oil': '2 tbsp',
        'salt': '1 1/2 tsp',
        'pepper': '1/2 tsp',
      },
      instructions: '1. Brown beef in pot. 2. Add vegetables. 3. Cover with water. 4. Simmer for 2 hours. 5. Season to taste.',
      prepTimeMinutes: 120,
      servings: 6,
      category: 'dinner',
      difficulty: 3.5,
    ),

    const Recipe(
      id: 'stuffed_bell_peppers',
      title: 'Stuffed Bell Peppers with Ground Beef',
      description: 'Bell peppers filled with savory beef and rice, baked in tomato sauce under melted mozzarella',
      requiredIngredientIds: [
        'bell_pepper',
        'beef',
        'rice',
        'tomato_sauce',
        'onion',
        'garlic',
        'mozzarella',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'bell_pepper': '4 pieces',
        'beef': '450 g',
        'rice': '1 cup',
        'tomato_sauce': '1 can (226 g)',
        'onion': '1 piece',
        'garlic': '2 cloves',
        'mozzarella': '1 cup',
        'salt': '1 tsp',
        'pepper': '1/2 tsp',
      },
      instructions: '1. Cook the rice until almost done and heat the oven to 190°C. 2. Brown the beef with chopped onion and garlic; drain the fat. 3. Stir in half the tomato sauce and the cooked rice; season with salt and pepper. 4. Cut the tops off the peppers, remove the seeds, and fill them with the beef mixture. 5. Place in a baking dish, pour the remaining sauce around, cover with foil, and bake 35 minutes. 6. Uncover, top with mozzarella, and bake 10 more minutes until melted.',
      prepTimeMinutes: 60,
      servings: 4,
      category: 'dinner',
      difficulty: 3.0,
    ),

    const Recipe(
      id: 'shepherds_pie',
      title: "Easy Shepherd's Pie",
      description:
          'Classic comfort food - seasoned beef and vegetables under a golden mashed-potato crust',
      requiredIngredientIds: [
        'beef',
        'potato',
        'carrot',
        'onion',
        'butter',
        'milk',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'beef': '450 g',
        'potato': '900 g',
        'carrot': '2 pieces',
        'onion': '1 piece',
        'butter': '4 tbsp',
        'milk': '1/2 cup',
        'salt': '1 tsp',
        'pepper': '1/2 tsp',
      },
      instructions: '1. Boil the potatoes until tender, then mash with butter and warm milk; season with salt. 2. Brown the beef with chopped onion and sliced carrot; drain the fat. 3. Add about a cup of water, season, and simmer 10 minutes until slightly thickened. 4. Heat the oven to 200°C and spread the beef mixture in a baking dish. 5. Spread the mashed potatoes on top and rough them up with a fork. 6. Bake 20-25 minutes until golden; rest 5 minutes before serving.',
      prepTimeMinutes: 50,
      servings: 6,
      category: 'dinner',
      difficulty: 3.0,
    ),

    const Recipe(
      id: 'chicken_fried_rice',
      title: 'One-Pan Chicken Fried Rice',
      description: 'A fast weeknight fried rice with chicken and vegetables, all done in one pan',
      requiredIngredientIds: [
        'chicken',
        'rice',
        'egg',
        'butter',
        'soy_sauce',
        'garlic',
        'carrot',
        'salt',
        'pepper',
      ],
      ingredientQuantities: {
        'chicken': '400 g',
        'rice': '4 cups',
        'egg': '2 pieces',
        'butter': '2 tbsp',
        'soy_sauce': '2 tbsp',
        'garlic': '3 cloves',
        'carrot': '1 piece',
        'salt': '1/4 tsp',
        'pepper': '1/4 tsp',
      },
      instructions: '1. Cook the rice ahead and let it cool - day-old rice works best. 2. Melt butter in a large pan, scramble the eggs, and set aside. 3. Cook the diced chicken with garlic and carrot until done, about 6-8 minutes. 4. Add the rice and soy sauce, stirring and pressing until hot and slightly crispy, about 5 minutes. 5. Return the eggs, season with salt and pepper, toss together, and serve.',
      prepTimeMinutes: 25,
      servings: 4,
      category: 'dinner',
      difficulty: 2.0,
    ),

    // Dessert recipes
    const Recipe(
      id: 'apple_pie',
      title: 'Apple Pie',
      description: 'Classic American apple pie with flaky crust',
      requiredIngredientIds: ['flour', 'butter', 'sugar', 'apple', 'cinnamon'],
      ingredientQuantities: {
        'flour': '2 3/4 cups',
        'butter': '1 cup',
        'sugar': '3/4 cup',
        'apple': '6 pieces',
        'cinnamon': '1 tsp',
      },
      instructions: '1. Make crust with flour and butter. 2. Mix apples with sugar and cinnamon. 3. Fill crust with apples. 4. Bake until golden.',
      prepTimeMinutes: 60,
      servings: 8,
      category: 'dessert',
      difficulty: 4.0,
    ),

    const Recipe(
      id: 'banana_bread',
      title: 'Banana Bread',
      description: 'Moist and delicious banana bread',
      requiredIngredientIds: ['flour', 'sugar', 'egg', 'banana', 'butter', 'baking_powder'],
      ingredientQuantities: {
        'flour': '2 cups',
        'sugar': '3/4 cup',
        'egg': '2 pieces',
        'banana': '3 pieces',
        'butter': '1/2 cup',
        'baking_powder': '1 tsp',
      },
      instructions:
          '1. Mash bananas. 2. Mix with other ingredients. 3. Pour into pan. 4. Bake for 1 hour.',
      prepTimeMinutes: 70,
      servings: 8,
      category: 'dessert',
      difficulty: 2.5,
    ),

    // Drinks
    const Recipe(
      id: 'lemonade',
      title: 'Fresh Lemonade',
      description: 'Refreshing homemade lemonade',
      requiredIngredientIds: ['lemon', 'sugar', 'water'],
      ingredientQuantities: {
        'lemon': '5 pieces',
        'sugar': '3/4 cup',
        'water': '1 l',
      },
      instructions: '1. Squeeze lemon juice. 2. Mix with sugar and water. 3. Stir until sugar dissolves. 4. Chill and serve.',
      prepTimeMinutes: 10,
      servings: 4,
      category: 'drinks',
      difficulty: 1.0,
    ),
  ];

  // Fixed catalog IDs used by display localization. Runtime contributions
  // are never added to these sets, even when their text matches a built-in
  // English string.
  static const Set<String> _builtInIngredientIds = {
    'egg',
    'milk',
    'butter',
    'cheese',
    'yogurt',
    'margarine',
    'ghee',
    'cream',
    'evaporated_milk',
    'feta',
    'mozzarella',
    'cheddar',
    'sour_cream',
    'tomato',
    'onion',
    'garlic',
    'lettuce',
    'carrot',
    'potato',
    'bell_pepper',
    'spinach',
    'shallot',
    'leek',
    'sweet_potato',
    'parsnip',
    'kale',
    'swiss_chard',
    'cabbage',
    'zucchini',
    'cucumber',
    'chicken',
    'beef',
    'pork',
    'bacon',
    'turkey',
    'lamb',
    'ham',
    'flour',
    'rice',
    'pasta',
    'bread',
    'corn_starch',
    'quinoa',
    'couscous',
    'olive_oil',
    'salt',
    'pepper',
    'sugar',
    'honey',
    'vegetable_oil',
    'sunflower_oil',
    'maple_syrup',
    'soy_sauce',
    'tomato_paste',
    'tomato_sauce',
    'apple',
    'banana',
    'lemon',
    'orange',
    'pear',
    'mango',
    'lime',
    'grapefruit',
    'paprika',
    'cinnamon',
    'oregano',
    'cayenne',
    'chili_powder',
    'thyme',
    'basil',
    'marjoram',
    'nutmeg',
    'allspice',
    'garlic_powder',
    'water',
    'vinegar',
    'baking_powder',
    'baking_soda',
  };
  static const Set<String> _builtInRecipeIds = {
    'scrambled_eggs',
    'omelette',
    'pancakes',
    'zucchini_fritters',
    'grilled_cheese',
    'caesar_salad',
    'chicken_stir_fry',
    'vegetable_soup',
    'cucumber_salad',
    'spaghetti_bolognese',
    'roast_chicken',
    'beef_stew',
    'stuffed_bell_peppers',
    'shepherds_pie',
    'chicken_fried_rice',
    'apple_pie',
    'banana_bread',
    'lemonade',
  };

  static bool isBuiltInIngredient(String id) => _builtInIngredientIds.contains(id);

  static bool isBuiltInRecipe(String id) => _builtInRecipeIds.contains(id);

  /// Gets ingredients by category
  static List<Ingredient> getIngredientsByCategory(String category) {
    return ingredients.where((ingredient) => ingredient.category == category).toList();
  }

  /// Gets recipes by category
  static List<Recipe> getRecipesByCategory(String category) {
    return recipes.where((recipe) => recipe.category == category).toList();
  }

  /// Rețetele recomandate pentru fiecare sezon (cheile lui SeasonalAccent).
  ///
  /// Static: sosirea unui anotimp nu schimbă harta, doar ce cheie e
  /// activă. Rețetele contribuite de utilizatori nu intră aici.
  static const Map<String, List<String>> seasonalRecipeIds = {
    'spring': [
      'caesar_salad',
      'cucumber_salad',
      'chicken_stir_fry',
      'lemonade',
      'pancakes',
    ],
    'summer': [
      'lemonade',
      'cucumber_salad',
      'grilled_cheese',
      'chicken_fried_rice',
      'caesar_salad',
    ],
    'autumn': [
      'apple_pie',
      'banana_bread',
      'beef_stew',
      'vegetable_soup',
      'roast_chicken',
    ],
    'winter': [
      'beef_stew',
      'shepherds_pie',
      'vegetable_soup',
      'roast_chicken',
      'stuffed_bell_peppers',
    ],
  };

  /// Rețetele sezonului [seasonKey], în ordinea din hartă; ID-urile
  /// necunoscute sunt ignorate, ca o rețetă ștearsă să nu strice lista.
  static List<Recipe> recipesForSeason(String seasonKey) {
    final ids = seasonalRecipeIds[seasonKey] ?? const [];
    return ids.map(findRecipeById).whereType<Recipe>().toList();
  }

  /// Gets all available categories for ingredients
  static List<String> getIngredientCategories() {
    return ingredients
        .map((ingredient) => ingredient.category)
        .toSet()
        .where((category) => category != null)
        .cast<String>()
        .toList();
  }

  /// Gets all available categories for recipes
  static List<String> getRecipeCategories() {
    return recipes.map((recipe) => recipe.category).toSet().toList();
  }

  /// Finds an ingredient by ID
  static Ingredient? findIngredientById(String id) {
    try {
      return ingredients.firstWhere((ingredient) => ingredient.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Finds a recipe by ID
  static Recipe? findRecipeById(String id) {
    try {
      return recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Plural/Singular mapping for ingredient matching
  static final Map<String, String> _pluralMap = {
    'tomato': 'tomatoes',
    'potato': 'potatoes',
    'pepper': 'peppers',
    'carrot': 'carrots',
    'onion': 'onions',
    'garlic': 'garlics',
    'apple': 'apples',
    'banana': 'bananas',
    'berry': 'berries',
    'cherry': 'cherries',
    'pea': 'peas',
    'bean': 'beans',
    'nut': 'nuts',
    'egg': 'eggs',
    'leaf': 'leaves',
    'loaf': 'loaves',
    'shrimp': 'shrimp',
    'fish': 'fish',
    'sheep': 'sheep',
    'deer': 'deer',
    'moose': 'moose',
  };

  /// Normalizes ingredient name by converting plural to singular
  static String _normalizeIngredientName(String name) {
    final lowerName = name.toLowerCase().trim();
    // Check if it's a plural form
    for (final entry in _pluralMap.entries) {
      if (entry.value == lowerName) {
        return entry.key; // Return singular form
      }
    }
    return lowerName; // Return as-is if not found in map
  }

  /// Checks if an ingredient with a similar name already exists
  /// Uses case-insensitive comparison and plural/singular matching
  static Ingredient? findSimilarIngredient(String name) {
    final normalizedName = _normalizeIngredientName(name);

    for (final ingredient in ingredients) {
      final ingredientNormalized = _normalizeIngredientName(ingredient.name);
      if (ingredientNormalized == normalizedName) {
        return ingredient;
      }
    }
    return null;
  }

  /// Adds a new ingredient if it doesn't already exist
  /// Returns the existing ingredient if found, or the new one if added
  static Ingredient addIngredient(String name, String category) {
    // Check if ingredient already exists (case-insensitive, plural-aware)
    final existing = findSimilarIngredient(name);
    if (existing != null) {
      return existing; // Return existing ingredient
    }

    // Create new ingredient with unique ID
    final newIngredient = Ingredient(
      id: 'ing_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      category: category,
    );

    ingredients.add(newIngredient);
    return newIngredient;
  }

  /// Restores a previously contributed ingredient with its original ID,
  /// used when loading saved contributions at startup so recipes keep
  /// pointing at the same ingredient. Does nothing if an ingredient with
  /// the same ID or a similar name already exists.
  static void restoreIngredient(Ingredient ingredient) {
    final existsById = ingredients.any((i) => i.id == ingredient.id);
    if (existsById) return;

    final similar = findSimilarIngredient(ingredient.name);
    if (similar != null) return;

    ingredients.add(ingredient);
  }

  /// Adds a new recipe
  static Recipe addRecipe(Recipe recipe) {
    // Check if recipe with same ID already exists
    final existingIndex = recipes.indexWhere((r) => r.id == recipe.id);
    if (existingIndex >= 0) {
      // Update existing recipe
      recipes[existingIndex] = recipe;
      return recipes[existingIndex];
    }

    // Add new recipe
    recipes.add(recipe);
    return recipe;
  }

  /// Removes an ingredient by ID
  static bool removeIngredient(String id) {
    final index = ingredients.indexWhere((i) => i.id == id);
    if (index >= 0) {
      ingredients.removeAt(index);
      return true;
    }
    return false;
  }

  /// Removes a recipe by ID
  static bool removeRecipe(String id) {
    final index = recipes.indexWhere((r) => r.id == id);
    if (index >= 0) {
      recipes.removeAt(index);
      return true;
    }
    return false;
  }
}
