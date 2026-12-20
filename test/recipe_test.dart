import 'package:carnet_des_recettes/models/ingredient.dart';
import 'package:carnet_des_recettes/models/recipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Une recette de référence : crêpes pour 4 personnes.
  late Recipe crepes;
  setUp(() {
    crepes = const Recipe(
      id: '1',
      title: 'Crêpes',
      baseServings: 4,
      ingredients: [
        Ingredient(name: 'Farine', quantity: 200, unit: 'g'),
        Ingredient(name: 'Lait', quantity: 0.5, unit: 'L'),
        Ingredient(name: 'Oeufs', quantity: 2),
      ],
    );
  });
  group('Recalcul des quantités (règle du sujet 15)', () {
    test('même nombre de personnes : les quantités ne changent pas', () {
      final result = crepes.ingredientsFor(4);
      expect(result[0].quantity, closeTo(200, 0.001));
      expect(result[1].quantity, closeTo(0.5, 0.001));
      expect(result[2].quantity, closeTo(2, 0.001));
    });
    test('on double les personnes (4 -> 8) : les quantités sont doublées', () {
      final result = crepes.ingredientsFor(8);
      expect(result[0].quantity, closeTo(400, 0.001));
      expect(result[1].quantity, closeTo(1, 0.001));
      expect(result[2].quantity, closeTo(4, 0.001));
    });
    test(
      'on réduit de moitié (4 -> 2) : les quantités sont divisées par 2',
      () {
        final result = crepes.ingredientsFor(2);
        expect(result[0].quantity, closeTo(100, 0.001));
        expect(result[1].quantity, closeTo(0.25, 0.001));
        expect(result[2].quantity, closeTo(1, 0.001));
      },
    );
    test('résultat arrondi à 2 décimales (100 g pour 3 -> 1 personne)', () {
      const soupe = Recipe(
        id: '2',
        title: 'Soupe',
        baseServings: 3,
        ingredients: [Ingredient(name: 'Poireaux', quantity: 100, unit: 'g')],
      );
      final result = soupe.ingredientsFor(1);
      expect(result[0].quantity, closeTo(33.33, 0.001));
      expect(result[0].displayQuantity, '33.33');
    });
    test('nombre de personnes <= 0 : lance une erreur', () {
      expect(() => crepes.ingredientsFor(0), throwsArgumentError);
      expect(() => crepes.ingredientsFor(-3), throwsArgumentError);
    });
    test('la recette d\'origine n\'est jamais modifiée par le calcul', () {
      crepes.ingredientsFor(10);
      expect(crepes.ingredients[0].quantity, 200);
      expect(crepes.baseServings, 4);
    });
  });
  group('Affichage et sauvegarde', () {
    test('displayQuantity enlève les ".0" inutiles', () {
      expect(const Ingredient(name: 'a', quantity: 2.0).displayQuantity, '2');
      expect(const Ingredient(name: 'a', quantity: 1.5).displayQuantity, '1.5');
    });
    test('toJson puis fromJson redonne la même recette', () {
      final copy = Recipe.fromJson(crepes.toJson());
      expect(copy.id, crepes.id);
      expect(copy.title, crepes.title);
      expect(copy.baseServings, crepes.baseServings);
      expect(copy.ingredients.length, 3);
      expect(copy.ingredients[1].name, 'Lait');
      expect(copy.ingredients[1].quantity, 0.5);
    });
  });
}
