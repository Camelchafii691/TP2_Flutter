import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'boutique_theme.dart';

import 'product_photo.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late final _user = FirebaseAuth.instance.currentUser;
  late final _firestore = FirebaseFirestore.instance;
  late final _panier = _firestore
      .collection('utilisateurs')
      .doc(_user!.uid)
      .collection('panier');
  late final _articles = _panier
      .orderBy('ajouteLe', descending: true)
      .snapshots()
      .asyncMap(
        (snapshot) => Future.wait(
          snapshot.docs.map((article) async {
            final vetement = await _firestore
                .collection('vetements')
                .doc(article.id)
                .get();
            return _Article(article.id, vetement.data());
          }),
        ),
      );

  Future<void> _retirer(String id) async {
    try {
      await _panier.doc(id).delete();
    } catch (error) {
      debugPrint('Erreur de retrait du panier : $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de retirer ce vêtement.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panier')),
      body: _user == null
          ? const Center(child: Text('Connecte-toi pour voir ton panier.'))
          : StreamBuilder<List<_Article>>(
              stream: _articles,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Erreur de lecture du panier : ${snapshot.error}');
                  return const Center(
                    child: Text('Impossible de charger le panier.'),
                  );
                }
                final articles = snapshot.data;
                if (articles == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (articles.isEmpty) {
                  return const BoutiqueEmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Ton panier attend ses trouvailles',
                    message: 'Ajoute un vêtement depuis le catalogue pour le retrouver ici.',
                  );
                }

                final total = articles.fold<int>(
                  0,
                  (somme, article) => somme + (article.prixCentimes ?? 0),
                );

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SectionHeading(
                              title: 'Mes trouvailles',
                              subtitle:
                                  '${articles.length} article${articles.length > 1 ? 's' : ''} dans ton panier',
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: articles.length,
                            itemBuilder: (context, index) {
                              final article = articles[index];
                              final donnees = article.donnees;
                              final prix = article.prixCentimes;

                              return Card(
                                child: ListTile(
                                  leading: SizedBox(
                                    width: 64,
                                    height: 72,
                                    child: ProductPhoto(
                                      product: donnees,
                                      placeholder: const Icon(Icons.checkroom),
                                    ),
                                  ),
                                  titleTextStyle: const TextStyle(
                                    color: BoutiqueTheme.ink,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                  title: Text(
                                    donnees?['titre'] as String? ??
                                        'Vêtement indisponible',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    'Taille ${donnees?['taille'] ?? '—'} · '
                                    '${prix == null ? 'Prix indisponible' : _prix(prix)}',
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.close),
                                    tooltip: 'Retirer du panier',
                                    onPressed: () => _retirer(article.id),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SafeArea(
                          top: false,
                          child: Container(
                            margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: BoutiqueTheme.forest,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    _prix(total),
                                    textAlign: TextAlign.end,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

String _prix(int centimes) => '${(centimes / 100).toStringAsFixed(2)} DH';

class _Article {
  const _Article(this.id, this.donnees);

  final String id;
  final Map<String, dynamic>? donnees;

  int? get prixCentimes {
    final prix = donnees?['prix'];
    return prix is num && prix.isFinite ? (prix * 100).round() : null;
  }
}
