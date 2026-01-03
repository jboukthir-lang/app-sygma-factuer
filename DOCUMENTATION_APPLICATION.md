# 📱 Application Mobile Sygma Invoice - Documentation Complète

## 🎁 Présentation

Cette application mobile Android est un **cadeau professionnel** développé spécialement pour faciliter la gestion de facturation et de clients en déplacement. Elle offre une expérience utilisateur moderne et intuitive, synchronisée en temps réel avec votre panneau d'administration web.

---

## ✨ Caractéristiques Principales

### 🔐 Authentification Sécurisée

- **Connexion unifiée** : Utilisez les mêmes identifiants que votre site web
- **Sécurité renforcée** : Authentification via Supabase avec chiffrement de bout en bout
- **Gestion de session** : Restez connecté en toute sécurité

### 📊 Gestion des Factures

- **Création rapide** : Créez des factures, devis et avoirs en quelques clics
- **Aperçu PDF professionnel** : Visualisez vos documents avant envoi
- **Téléchargement automatique** : Sauvegardez les factures directement dans le dossier "Téléchargements" de votre téléphone
- **Ouverture automatique** : Les PDF s'ouvrent automatiquement après téléchargement
- **Partage facile** : Partagez vos factures par email, WhatsApp, etc.
- **Impression directe** : Imprimez depuis votre téléphone
- **Statuts multiples** : Brouillon, Envoyé, Accepté, Payé
- **Calculs automatiques** : TVA, totaux HT et TTC calculés automatiquement

### 👥 Gestion des Clients

- **Carnet d'adresses complet** : Tous vos clients à portée de main
- **Recherche rapide** : Trouvez un client instantanément
- **Informations détaillées** : Nom, adresse, SIRET, TVA, email, téléphone
- **Historique** : Consultez toutes les factures d'un client

### 🏢 Profil d'Entreprise

- **Informations complètes** : Nom, adresse, SIRET, forme juridique
- **Logo personnalisé** : Votre logo apparaît sur toutes les factures
- **Coordonnées bancaires** : IBAN, BIC pour faciliter les paiements
- **Mentions légales** : RCS, capital social, exonération TVA

### 🔄 Synchronisation Temps Réel

- **Données unifiées** : Toutes les modifications sont instantanément synchronisées avec le site web
- **Travail multi-plateforme** : Créez une facture sur mobile, modifiez-la sur web
- **Sauvegarde cloud** : Vos données sont sécurisées dans le cloud Supabase

### 🎨 Interface Moderne

- **Design "Lux"** : Interface élégante et professionnelle
- **Thème sombre/clair** : Adaptation automatique selon vos préférences système
- **Navigation intuitive** : Accès rapide à toutes les fonctionnalités
- **Animations fluides** : Expérience utilisateur agréable

---

## 📋 Spécifications Techniques

### Plateforme

- **Système d'exploitation** : Android 5.0 (Lollipop) et supérieur
- **Taille du fichier** : 59.3 MB
- **Architecture** : APK Release optimisé
- **Emplacement du fichier** : `build/app/outputs/flutter-apk/app-release.apk`

### Technologies Utilisées

- **Framework** : Flutter (Dart)
- **Base de données** : Supabase (PostgreSQL)
- **Authentification** : Supabase Auth
- **Génération PDF** : Package `pdf` et `printing`
- **Gestion d'état** : Riverpod
- **Navigation** : GoRouter
- **Internationalisation** : Support multilingue (Français/Anglais)

### Permissions Requises

- **Internet** : Pour la synchronisation des données
- **Stockage** : Pour sauvegarder les factures PDF
- **Lecture/Écriture** : Pour accéder au dossier Téléchargements

### Fonctionnalités de Stockage

- **Sauvegarde locale** : Les PDF sont enregistrés dans `/storage/emulated/0/Download/`
- **Gestion des permissions** : Demande automatique des autorisations nécessaires
- **Compatibilité Android** : Support des versions Android 5 à 14+
- **Ouverture automatique** : Utilise le lecteur PDF par défaut du téléphone

---

## 👤 Guide Utilisateur

### Installation

1. **Téléchargez** le fichier `app-release.apk` depuis votre ordinateur vers votre téléphone
2. **Autorisez** l'installation depuis des sources inconnues (Paramètres > Sécurité)
3. **Installez** l'application en ouvrant le fichier APK
4. **Lancez** l'application depuis votre écran d'accueil

### Première Utilisation

1. **Connexion** : Utilisez vos identifiants du site web
2. **Configuration** : Vérifiez votre profil d'entreprise (Menu > Profil)
3. **Ajoutez des clients** : Créez votre premier client
4. **Créez une facture** : Testez la création d'une facture

### Créer une Facture

1. Appuyez sur le bouton **"+"** flottant
2. Sélectionnez le **type** (Facture, Devis, Avoir)
3. Choisissez un **client**
4. Ajoutez des **articles** avec quantités et prix
5. Vérifiez l'**aperçu PDF**
6. **Enregistrez** et **téléchargez** ou **partagez**

### Télécharger une Facture

1. Ouvrez une facture existante
2. Appuyez sur le bouton **"Télécharger PDF"** (en bas)
3. L'application demande l'autorisation de stockage (première fois uniquement)
4. Le PDF est automatiquement sauvegardé dans **Téléchargements**
5. Une notification affiche le chemin du fichier
6. Le PDF s'ouvre automatiquement pour vérification

### Partager une Facture

1. Ouvrez une facture
2. Appuyez sur l'icône **"Partager"** (en haut)
3. Choisissez votre application de partage (Email, WhatsApp, etc.)

### Imprimer une Facture

1. Ouvrez une facture
2. Appuyez sur l'icône **"Imprimer"** (en haut)
3. Sélectionnez votre imprimante

---

## 🎯 Guide pour le Propriétaire de l'Application

### Architecture de l'Application

#### Structure des Données

L'application utilise **Supabase** comme backend avec les tables suivantes :

- `company_profiles` : Profils d'entreprise
- `clients` : Base de données clients
- `invoices` : Factures, devis et avoirs
- `products` : Catalogue de produits/services

#### Synchronisation Web ↔ Mobile

Un script SQL (`SYNC_DATABASES_FINAL.sql`) assure la synchronisation bidirectionnelle entre :

- Table `company_profiles` (Mobile) ↔ Table `companies` (Web)
- Synchronisation automatique via triggers PostgreSQL
- Logo et informations d'entreprise unifiés

### Maintenance et Mises à Jour

#### Mettre à Jour l'Application

```bash
# 1. Modifier le code source
# 2. Nettoyer le projet
flutter clean

# 3. Récupérer les dépendances
flutter pub get

# 4. Construire le nouvel APK
flutter build apk --release

# 5. Le fichier se trouve dans :
# build/app/outputs/flutter-apk/app-release.apk
```

#### Changer le Logo

1. Remplacez `assets/images/logo.png` par votre nouveau logo
2. Exécutez : `flutter pub run flutter_launcher_icons`
3. Reconstruisez l'APK

#### Changer l'Écran de Démarrage

1. Modifiez la configuration dans `pubspec.yaml` (section `flutter_native_splash`)
2. Exécutez : `flutter pub run flutter_native_splash:create`
3. Reconstruisez l'APK

### Personnalisation

#### Modifier les Couleurs

Éditez `lib/core/theme/app_pallete.dart` pour changer le thème de couleurs.

#### Ajouter une Langue

1. Ajoutez les traductions dans `lib/l10n/`
2. Mettez à jour `l10n.yaml`
3. Exécutez : `flutter gen-l10n`

#### Modifier les Informations de l'App

Éditez `android/app/build.gradle` pour changer :

- Nom de l'application
- Numéro de version
- Code de version

### Déploiement

#### Publication sur Google Play Store

1. **Créez une clé de signature** :

   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. **Configurez** `android/key.properties` :

   ```
   storePassword=<mot-de-passe>
   keyPassword=<mot-de-passe>
   keyAlias=upload
   storeFile=<chemin-vers-keystore>
   ```

3. **Construisez l'App Bundle** :

   ```bash
   flutter build appbundle --release
   ```

4. **Téléchargez** sur Google Play Console

### Support et Dépannage

#### Problèmes Courants

**L'application ne se connecte pas**

- Vérifiez la connexion Internet
- Vérifiez les identifiants Supabase dans `lib/core/config/supabase_config.dart`

**Les factures ne se téléchargent pas**

- Vérifiez les permissions de stockage
- Sur Android 10+, les fichiers vont dans le dossier app-specific si les permissions sont refusées

**Erreur de synchronisation**

- Exécutez le script `SYNC_DATABASES_FINAL.sql` dans Supabase
- Vérifiez que les triggers sont actifs

#### Logs et Débogage

Pour voir les logs en temps réel :

```bash
flutter run --release
# ou
adb logcat | grep flutter
```

### Sécurité

#### Bonnes Pratiques

- ✅ Les clés API Supabase sont dans des variables d'environnement
- ✅ Row Level Security (RLS) activé sur toutes les tables
- ✅ Authentification sécurisée via Supabase Auth
- ✅ HTTPS pour toutes les communications

#### Sauvegardes

- Les données sont automatiquement sauvegardées dans Supabase
- Configurez des sauvegardes régulières de votre base de données Supabase
- Exportez régulièrement vos données importantes

---

## 📞 Support

### Pour les Utilisateurs

- Consultez ce guide en cas de problème
- Contactez le support via l'application web

### Pour le Propriétaire

- **Documentation Flutter** : <https://flutter.dev/docs>
- **Documentation Supabase** : <https://supabase.com/docs>
- **Code source** : `c:\Users\utilisateur\Desktop\sygma consult\sygma_invoice_app`

---

## 🎉 Conclusion

Cette application mobile est un outil professionnel complet qui vous permet de gérer votre facturation en déplacement. Elle est synchronisée avec votre site web, offrant une expérience unifiée sur tous vos appareils.

**Fichier APK** : `build/app/outputs/flutter-apk/app-release.apk` (59.3 MB)

**Bon usage et bonne facturation ! 🚀**
