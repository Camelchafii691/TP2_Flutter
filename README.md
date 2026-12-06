# Dressing Bis

Application web Flutter de vente de vêtements de seconde main, réalisée pour le TP2 de développement mobile de l’EMSI.

## Fonctionnalités

- Connexion par e-mail et mot de passe avec Firebase Authentication.
- Catalogue Firestore, fiche vêtement et ajout au panier.
- Panier par utilisateur, retrait des articles et calcul du total.
- Profil modifiable avec date de naissance, adresse, code postal et ville.
- Ajout d’un vêtement depuis le profil. Gemini 3.5 Flash-Lite analyse la photo et préremplit le formulaire. Les données sont enregistrées dans Firestore après validation.

## Tester la démo en ligne

Ouvrir [Dressing Bis](https://tp2-boutique-6a236.web.app) dans un navigateur et se connecter avec un compte de démonstration ci-dessous.

Pour tester Gemini, aller dans **Profil → Ajouter un vêtement**, importer une image JPG, PNG ou WebP de 700 Ko maximum et vérifier que le formulaire se préremplit.

## Lancer le projet en local

Depuis la racine du projet :

```bash
flutter pub get
flutter run -d web-server --web-port=51854
```

Ouvrir [http://localhost:51854](http://localhost:51854) dans **Google Chrome**. Le catalogue et l’ajout du pantalon à partir d’une photo ont été testés dans Chrome. Le formulaire accepte les images JPG, PNG et WebP jusqu’à 700 Ko.

Pour une nouvelle installation sur un autre navigateur, l’analyse Gemini peut nécessiter l’enregistrement d’un jeton de débogage App Check dans la console Firebase du projet. Les jetons App Check restent privés.

## Comptes de démonstration

| Compte | E-mail | Mot de passe |
|---|---|---|
| Client 1 | `client1@example.com` | `client123` |
| Client 2 | `client2@example.com` | `douaa123` |

## Vérifications

```bash
flutter analyze
flutter test
```
