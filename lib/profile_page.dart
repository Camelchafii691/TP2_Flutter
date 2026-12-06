import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'boutique_theme.dart';

import 'add_product_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.user});

  final User user;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _postcode = TextEditingController();
  final _city = TextEditingController();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();

  late final _profile = FirebaseFirestore.instance
      .collection('utilisateurs')
      .doc(widget.user.uid);

  DateTime? _birthday;
  bool _loading = true;
  bool _loadFailed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _address.dispose();
    _postcode.dispose();
    _city.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final snapshot = await _profile.get();
      if (!mounted) return;
      final data = snapshot.data();
      final birthday = data?['dateNaissance'];
      _birthday = birthday is String ? DateTime.tryParse(birthday) : null;
      _address.text = data?['adresse']?.toString() ?? '';
      _postcode.text = data?['codePostal']?.toString() ?? '';
      _city.text = data?['ville']?.toString() ?? '';
    } on FirebaseException catch (error) {
      debugPrint('Lecture du profil : ${error.code}');
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickBirthday() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDate: _birthday,
      helpText: 'Date de naissance',
      cancelText: 'Annuler',
      confirmText: 'Choisir',
    );
    if (date != null && mounted) setState(() => _birthday = date);
  }

  Future<void> _saveProfile() async {
    if (_busy || _formKey.currentState?.validate() != true) return;
    setState(() => _busy = true);
    try {
      await _profile.set({
        'dateNaissance': _birthday?.toIso8601String().split('T').first ?? '',
        'adresse': _address.text.trim(),
        'codePostal': _postcode.text,
        'ville': _city.text.trim(),
      }, SetOptions(merge: true));
      _notify('Profil enregistré.');
    } on FirebaseException catch (error) {
      debugPrint('Écriture du profil : ${error.code}');
      _notify('Enregistrement impossible (${error.code}).');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changePassword() async {
    final email = widget.user.email;
    if (_busy || email == null) return;
    if (_currentPassword.text.isEmpty || _newPassword.text.length < 6) {
      _notify(
        'Saisis ton mot de passe actuel et un nouveau de 6 caractères minimum.',
      );
      return;
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: _currentPassword.text,
    );
    final newPassword = _newPassword.text;
    setState(() => _busy = true);
    try {
      await widget.user.reauthenticateWithCredential(credential);
      await widget.user.updatePassword(newPassword);
      if (!mounted) return;
      _currentPassword.clear();
      _newPassword.clear();
      _notify('Mot de passe modifié.');
    } on FirebaseAuthException catch (error) {
      final message = switch (error.code) {
        'wrong-password' ||
        'invalid-credential' => 'Mot de passe actuel incorrect.',
        'weak-password' =>
          'Le nouveau mot de passe ne respecte pas les critères.',
        _ => 'Modification impossible (${error.code}).',
      };
      _notify(message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addProduct() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => const AddProductPage()),
    );
    if (added == true) _notify('Vêtement ajouté au catalogue.');
  }

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.signOut();
    } on FirebaseAuthException catch (error) {
      _notify('Déconnexion impossible (${error.code}).');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final birthday = _birthday;
    final birthdayLabel = birthday == null
        ? 'Choisir une date'
        : '${birthday.day.toString().padLeft(2, '0')}/'
              '${birthday.month.toString().padLeft(2, '0')}/${birthday.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SectionHeading(
                title: 'Mon espace',
                subtitle: 'Tes informations personnelles, au même endroit.',
              ),
              TextFormField(
                initialValue: widget.user.email ?? '',
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Identifiant (e-mail)',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 20),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_loadFailed)
                Column(
                  children: [
                    const Text('Impossible de charger le profil.'),
                    OutlinedButton(
                      onPressed: _loadProfile,
                      child: const Text('Réessayer'),
                    ),
                  ],
                )
              else
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _pickBirthday,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text('Date de naissance • $birthdayLabel'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _address,
                        enabled: !_busy,
                        maxLength: 200,
                        decoration: const InputDecoration(labelText: 'Adresse'),
                      ),
                      TextFormField(
                        controller: _postcode,
                        enabled: !_busy,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        maxLength: 10,
                        decoration: const InputDecoration(
                          labelText: 'Code postal',
                        ),
                        validator: (value) {
                          if (!RegExp(r'^[0-9]*$').hasMatch(value ?? '')) {
                            return 'Utilise uniquement des chiffres.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _city,
                        enabled: !_busy,
                        maxLength: 100,
                        decoration: const InputDecoration(labelText: 'Ville'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: BoutiqueTheme.forest,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _busy ? null : _saveProfile,
                        child: const Text('Enregistrer les modifications'),
                      ),
                    ],
                  ),
                ),
              if (widget.user.email != null) ...[
                const SizedBox(height: 16),
                ExpansionTile(
                  title: const Text('Modifier le mot de passe'),
                  children: [
                    TextField(
                      controller: _currentPassword,
                      enabled: !_busy,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Mot de passe actuel',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _newPassword,
                      enabled: !_busy,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Nouveau mot de passe',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _busy ? null : _changePassword,
                      child: const Text('Changer le mot de passe'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : _addProduct,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un vêtement'),
              ),
              TextButton.icon(
                onPressed: _busy ? null : _signOut,
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
