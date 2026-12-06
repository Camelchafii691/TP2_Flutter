import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tp2_boutique/boutique_theme.dart';
import 'package:tp2_boutique/main.dart';
import 'package:tp2_boutique/product_details_page.dart';

void main() {
  for (final size in [const Size(320, 568), const Size(1440, 900)]) {
    testWidgets('Connexion accessible sur $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(theme: BoutiqueTheme.theme, home: const LoginPage()),
      );
      await tester.scrollUntilVisible(
        find.text('Se connecter'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Remplis les deux champs.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Fiche produit lisible sur $size avec texte agrandi', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: BoutiqueTheme.theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.4)),
            child: child!,
          ),
          home: const ProductDetailsPage(
            vetementId: 'preview',
            vetement: {
              'titre': 'Veste en coton à la coupe décontractée',
              'categorie': 'Veste',
              'taille': 'XL',
              'marque': 'Une marque au nom particulièrement long',
              'prix': 180,
            },
          ),
        ),
      );
      await tester.scrollUntilVisible(find.text('180.00 DH'), 200);
      expect(find.text('180.00 DH'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Ajouter au panier'), 200);
      expect(find.text('Ajouter au panier'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Message de panier vide lisible avec peu de hauteur', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: BoutiqueTheme.theme,
        home: const Scaffold(
          body: BoutiqueEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'Ton panier attend ses trouvailles',
            message:
                'Ajoute un vêtement depuis le catalogue pour le retrouver ici.',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
