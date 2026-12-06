import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'boutique_theme.dart';

import 'product_photo.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({
    super.key,
    required this.vetementId,
    required this.vetement,
  });

  final String vetementId;
  final Map<String, dynamic> vetement;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  bool _ajoutEnCours = false;

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _ajouterAuPanier() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _afficherMessage('Connecte-toi pour ajouter ce vêtement.');
      return;
    }

    setState(() => _ajoutEnCours = true);

    try {
      await FirebaseFirestore.instance
          .collection('utilisateurs')
          .doc(user.uid)
          .collection('panier')
          .doc(widget.vetementId)
          .set({'ajouteLe': FieldValue.serverTimestamp()});

      if (mounted) _afficherMessage('Vêtement ajouté au panier.');
    } catch (error) {
      debugPrint('Erreur panier : $error');
      if (mounted) _afficherMessage('Impossible d’ajouter le vêtement.');
    } finally {
      if (mounted) setState(() => _ajoutEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vetement = widget.vetement;
    final titre = vetement['titre'] as String? ?? 'Vêtement';
    final prix = vetement['prix'] as num?;

    return Scaffold(
      appBar: AppBar(title: const Text('Détail du vêtement')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Container(
                height: 320,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: BoutiqueTheme.line),
                ),
                child: ProductPhoto(
                  product: vetement,
                  placeholder: const Icon(
                    Icons.checkroom_outlined,
                    size: 64,
                    color: BoutiqueTheme.muted,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                titre,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                prix == null
                    ? 'Prix indisponible'
                    : '${prix.toStringAsFixed(2)} DH',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: BoutiqueTheme.forest,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: BoutiqueTheme.sage,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Catégorie',
                      value: '${vetement['categorie'] ?? '—'}',
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Taille',
                      value: '${vetement['taille'] ?? '—'}',
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      label: 'Marque',
                      value: '${vetement['marque'] ?? '—'}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _ajoutEnCours || prix == null
                    ? null
                    : _ajouterAuPanier,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(
                  _ajoutEnCours ? 'Ajout en cours…' : 'Ajouter au panier',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: BoutiqueTheme.muted),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
