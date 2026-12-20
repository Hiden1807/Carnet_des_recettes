import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

/// COUCHE DONNÉES : lit et écrit les recettes sur le téléphone.
/// Tout est stocké dans shared_preferences, sous forme d'une seule chaîne JSON.
/// Les ViewModels ne savent pas COMMENT on sauvegarde : ils appellent juste ces méthodes.
class RecipeRepository {
  static const _key = 'recipes';
  Future<List<Recipe>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Recipe.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _saveAll(List<Recipe> recipes) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(recipes.map((r) => r.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  /// Ajoute la recette, ou la remplace si une recette avec le même id existe déjà.
  Future<void> upsert(Recipe recipe) async {
    final recipes = await loadAll();
    final index = recipes.indexWhere((r) => r.id == recipe.id);
    if (index >= 0) {
      recipes[index] = recipe;
    } else {
      recipes.add(recipe);
    }
    await _saveAll(recipes);
  }

  Future<void> delete(String id) async {
    final recipes = await loadAll();
    recipes.removeWhere((r) => r.id == id);
    await _saveAll(recipes);
  }
}
