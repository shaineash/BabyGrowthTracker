import 'package:flutter/material.dart';

import '../models/content_models.dart';

/// Recipes shown in the "Recipe" tab for both Mother and Father.
const recipes = <Recipe>[
  Recipe(
    id: 'squash', forBaby: true, color: Color(0xFFC98A1E),
    title: 'Squash (Kalabasa) Puree', age: '6+ months', time: '20 min', serves: '4 servings',
    description: 'A smooth, naturally sweet first food rich in vitamin A.',
    ingredients: [
      Ingredient('1 cup', 'kalabasa (squash), peeled and cubed'),
      Ingredient('2–4 tbsp', 'breast milk, formula, or cooled boiled water'),
    ],
    steps: [
      'Wash your hands and all utensils.',
      'Wash, peel and cut the squash into small cubes.',
      'Steam for 10–12 minutes until very soft.',
      'Mash or blend, adding the liquid a little at a time until smooth.',
      'Let it cool. Test a little on the inside of your elbow — it should feel lukewarm, not hot.',
      'Start with 1–2 teaspoons and watch how baby responds.',
    ],
  ),
  Recipe(
    id: 'banana', forBaby: true, color: Color(0xFFA88512),
    title: 'Banana Oatmeal', age: '6+ months', time: '10 min', serves: '2 servings',
    description: 'Creamy oats with ripe banana — a filling breakfast.',
    ingredients: [
      Ingredient('2 tbsp', 'rolled oats, finely ground'),
      Ingredient('½ cup', 'water'),
      Ingredient('½', 'ripe banana'),
    ],
    steps: [
      'Wash your hands and all utensils.',
      'Boil the water, add the ground oats, and cook for 5 minutes while stirring.',
      'Mash the banana until smooth.',
      'Mix the banana into the oatmeal. Add a little water or milk if it is too thick.',
      'Let it cool. Test a little on the inside of your elbow — it should feel lukewarm, not hot.',
    ],
  ),
  Recipe(
    id: 'kamote', forBaby: true, color: Color(0xFFB5653A),
    title: 'Kamote & Malunggay Mash', age: '7+ months', time: '25 min', serves: '3 servings',
    description: 'Sweet potato mashed with malunggay leaves for extra iron.',
    ingredients: [
      Ingredient('1 small', 'kamote (sweet potato), peeled and cubed'),
      Ingredient('1 tbsp', 'malunggay leaves, washed'),
      Ingredient('2–4 tbsp', 'breast milk, formula, or cooled boiled water'),
    ],
    steps: [
      'Wash your hands and all utensils.',
      'Boil or steam the kamote for 15 minutes until soft.',
      'Add the malunggay leaves for the last 2 minutes.',
      'Mash or blend with the liquid until smooth and lump-free.',
      'Let it cool. Test a little on the inside of your elbow — it should feel lukewarm, not hot.',
    ],
  ),
  Recipe(
    id: 'lugaw', forBaby: true, color: Color(0xFF7A6A48),
    title: 'Soft Chicken Lugaw', age: '9+ months', time: '40 min', serves: '4 servings',
    description: 'A soft rice porridge with finely chopped chicken for older babies.',
    ingredients: [
      Ingredient('¼ cup', 'rice, washed'),
      Ingredient('2 cups', 'water'),
      Ingredient('¼ cup', 'boneless chicken, finely chopped'),
      Ingredient('1 slice', 'ginger'),
    ],
    steps: [
      'Wash your hands and all utensils.',
      'Boil the water with the rice and ginger.',
      'Add the chicken and simmer for 30 minutes, stirring often, until the rice is very soft.',
      'Make sure the chicken is fully cooked, then remove the ginger.',
      'Mash to a texture baby can manage. Do not add salt or patis.',
      'Let it cool. Test a little on the inside of your elbow — it should feel lukewarm, not hot.',
    ],
  ),
  Recipe(
    id: 'tinola', forBaby: false, color: Color(0xFF4E8A5E),
    title: 'Chicken Tinola with Malunggay', age: 'For Mom', time: '45 min', serves: '4 servings',
    description: 'A warm ginger soup with protein and leafy greens.',
    ingredients: [
      Ingredient('500 g', 'chicken, cut into pieces'),
      Ingredient('1 thumb', 'ginger, sliced'),
      Ingredient('1', 'onion, sliced'),
      Ingredient('2 cloves', 'garlic, minced'),
      Ingredient('1', 'green papaya or sayote, cubed'),
      Ingredient('1 cup', 'malunggay leaves'),
      Ingredient('5 cups', 'water'),
    ],
    steps: [
      'Sauté the garlic, onion and ginger in a little oil.',
      'Add the chicken and cook until lightly browned.',
      'Pour in the water and simmer for 25 minutes.',
      'Add the papaya or sayote and cook until tender.',
      'Make sure the chicken is fully cooked, then add the malunggay and turn off the heat.',
    ],
  ),
  Recipe(
    id: 'monggo', forBaby: false, color: Color(0xFF5A7BB8),
    title: 'Ginisang Monggo with Spinach', age: 'For Mom', time: '1 hr', serves: '4 servings',
    description: 'Mung beans and greens — a good source of folate and fiber.',
    ingredients: [
      Ingredient('1 cup', 'monggo (mung beans), washed'),
      Ingredient('6 cups', 'water'),
      Ingredient('1', 'onion, chopped'),
      Ingredient('3 cloves', 'garlic, minced'),
      Ingredient('1', 'tomato, chopped'),
      Ingredient('2 cups', 'spinach or malunggay leaves'),
    ],
    steps: [
      'Boil the monggo in the water for 40 minutes until soft.',
      'In another pan, sauté the garlic, onion and tomato.',
      'Add the cooked monggo with its water and simmer for 10 minutes.',
      'Add the greens and cook for 2 more minutes.',
    ],
  ),
];

/// Food groups in the mother's Healthy Food Guide.
const foodGroups = <FoodGroup>[
  FoodGroup('Fruits', Color(0xFFE0A23A), ['Banana, mango and citrus fruits for vitamins.', 'Choose whole fruit over juice.', 'Keep cut fruit handy for snacks.']),
  FoodGroup('Vegetables', Color(0xFF5E9C6E), ['Malunggay, kangkong and spinach give folate and iron.', 'Add vegetables to soups and viands daily.', 'Wash vegetables well before cooking.']),
  FoodGroup('Protein', Color(0xFFC2553B), ['Eggs, fish, beans, tofu and lean meat.', 'Cook meat, fish and eggs thoroughly.', 'Include protein at every meal.']),
  FoodGroup('Calcium', Color(0xFF6C8CC7), ['Pasteurized milk, cheese and yogurt.', 'Small fish eaten with bones, like dilis.', 'Calcium supports baby’s bones and teeth.']),
  FoodGroup('Whole grains', Color(0xFFA07A4F), ['Brown rice, oats and whole-wheat bread.', 'Fiber helps with constipation.', 'Pair grains with protein for steady energy.']),
  FoodGroup('Hydration', Color(0xFF4AA3B8), ['Drink water throughout the day.', 'Limit coffee and sugary drinks.', 'Drink more in hot weather.']),
];
