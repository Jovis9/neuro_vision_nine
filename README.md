# Neuro Vision Nine 9

**Application mobile de classification d'images et prédiction boursière utilisant l'Intelligence Artificielle**

[![Flutter](https://img.shields.io/badge/Flutter-3.3.0-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.3.0-blue.svg)](https://dart.dev/)
[![TensorFlow Lite](https://img.shields.io/badge/TensorFlow%20Lite-2.12-orange.svg)](https://www.tensorflow.org/lite)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

##  Table des matières

- [À propos](#-à-propos)
- [Fonctionnalités](#-fonctionnalités)
- [Architecture](#-architecture)
- [Technologies](#-technologies)
- [Installation](#-installation)
- [Utilisation](#-utilisation)
- [Structure du projet](#-structure-du-projet)
- [API et Services](#-api-et-services)
- [Tests](#-tests)
- [Performance](#-performance)
- [Contribuer](#-contribuer)
- [Licence](#-licence)

## À propos

Neuro Vision Nine est une application mobile développée dans le cadre d’un projet académique. Elle démontre l’intégration de l’Intelligence Artificielle sur mobile en combinant :

- **Classification CNN** : Reconnaissance d'images CIFAR-10 (avion, automobile, oiseau, chat, cerf, chien, grenouille, cheval, bateau, camion)
- **Prédiction LSTM** : Prévision boursière temporelle utilisant des séries chronologiques

L'application fonctionne entièrement **offline** grâce à TensorFlow Lite, assurant confidentialité et performance.

##  Fonctionnalités

###  Intelligence Artificielle
- **Classification d'images** : 10 classes CIFAR-10 avec scores de confiance
- **Prédiction météo** : Prévision de couts boursier sur après 60 observations avec graphiques
- **Traitement en temps réel** : Inférence optimisée pour mobile
- **Précision élevée** : Modèles entraînés sur datasets de référence

###  Interface Utilisateur
- **Design moderne** : Thèmes clair/sombre avec Material Design 3
- **Navigation intuitive** : Bottom Navigation Bar + Drawer
- **États de chargement** : Indicateurs de progression pour les classifications
- **Gestion d'erreurs** : Messages d'erreur informatifs et récupération
- **Accessibilité** : Support des permissions et feedback utilisateur

###  Stockage et Persistance
- **Historique local** : Sauvegarde automatique avec Hive
- **Cache intelligent** : Images et résultats mis en cache
- **Synchronisation** : État persistant entre sessions

###  Fonctionnalités Avancées
- **Sources multiples** : Appareil photo, galerie, URLs d'images
- **Partage de résultats** : Export des classifications
- **Métriques de performance** : Temps d'inférence et statistiques
- **Mode hors ligne** : Fonctionnement sans connexion réseau

##  Architecture

### Architecture Globale
```
lib/
├── main.dart                 # Point d'entrée + ProviderScope
├── models/                   # Modèles de données
│   ├── prediction_result.dart    # Résultats de classification
│   └── weather_data.dart         # Données météo
├── screens/                  # Interfaces utilisateur
│   ├── home_screen.dart          # Accueil avec métriques
│   ├── cnn_input_screen.dart     # Sélection d'images CNN
│   ├── cnn_result_screen.dart    # Résultats de classification
│   ├── lstm_dashboard_screen.dart # Dashboard météo
│   └── history_screen.dart       # Historique des analyses
├── services/                 # Logique métier
│   ├── cnn_classifier.dart       # Service de classification CNN
│   └── lstm_predictor.dart       # Service de prédiction LSTM
├── theme/                    # Thématisation
│   ├── app_theme.dart            # Thèmes clair/sombre
│   └── theme_notifier.dart       # Gestionnaire de thème
└── widgets/                  # Composants réutilisables
    ├── result_bar_widget.dart    # Barres de résultats
    └── weather_chart_widget.dart # Graphiques météo
```

### Flux de Données
1. **Interface** → Capture d'image (caméra/galerie/URL)
2. **Preprocessing** → Redimensionnement et normalisation
3. **IA** → Inférence TensorFlow Lite
4. **Postprocessing** → Interprétation des résultats
5. **Persistance** → Sauvegarde dans Hive
6. **Affichage** → Mise à jour UI avec animations

##  Technologies

### Core
- **Flutter 3.3.0** : Framework UI cross-platform
- **Dart 3.3.0** : Langage de programmation
- **TensorFlow Lite 2.12** : IA sur device

### State Management
- **Riverpod 2.5.1** : Gestion d'état réactive et moderne

### Persistance
- **Hive 2.2.3** : Base de données NoSQL locale
- **Shared Preferences** : Stockage clé-valeur

### UI/UX
- **Google Fonts** : Typographie moderne
- **Material Design 3** : Design system Google
- **FL Chart** : Graphiques interactifs

### Utilitaires
- **Image Picker** : Sélection d'images
- **Permission Handler** : Gestion des permissions
- **Cached Network Image** : Cache d'images réseau
- **Share Plus** : Partage de contenu

##  Installation

### Prérequis
- **Flutter SDK** : 3.3.0 ou supérieur
- **Dart SDK** : 3.3.0 ou supérieur
- **Android Studio** ou **VS Code** avec extensions Flutter
- **Android SDK** (API 21+) ou **Xcode** (iOS 11+)

### Étapes d'installation

1. **Cloner le repository**
   ```bash
   git clone https://github.com/votre-repo/neuro-vision-nine.git
   cd neuro_vision-nine
   ```

2. **Installer les dépendances**
   ```bash
   flutter pub get
   ```

3. **Générer les adaptateurs Hive**
   ```bash
   flutter pub run build_runner build
   ```

4. **Lancer l'application**
   ```bash
   flutter run
   ```

### Configuration Android
- Ajouter les permissions dans `android/app/src/main/AndroidManifest.xml` :
  ```xml
  <uses-permission android:name="android.permission.CAMERA" />
  <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
  ```

### Configuration iOS
- Ajouter les permissions dans `ios/Runner/Info.plist` :
  ```xml
  <key>NSCameraUsageDescription</key>
  <string>Cette application utilise la caméra pour classifier des images</string>
  <key>NSPhotoLibraryUsageDescription</key>
  <string>Cette application accède à la galerie pour sélectionner des images</string>
  ```

## 📱 Utilisation

### Classification CNN
1. Ouvrir l'onglet **CNN** depuis la barre de navigation
2. Sélectionner une source d'image :
   -  **Appareil photo** (permissions requises)
   -  **Galerie** (permissions requises)
   -  **URL d'image** (connexion internet requise)
3. Attendre le traitement automatique
4. Consulter les résultats avec scores de confiance

### Prédiction Boursière LSTM
1. Ouvrir l'onglet **LSTM** depuis la barre de navigation
2. Visualiser les prédictions sur 24h
3. Explorer les graphiques interactifs
4. Consulter les métriques de performance

### Historique
- Accéder à l'onglet **Historique**
- Filtrer par type (CNN/LSTM/Tout)
- Supprimer des éléments individuellement
- Vider tout l'historique

##  Structure du projet

```
neuro_vision_nine/
├── android/                    # Configuration Android
├── ios/                       # Configuration iOS
├── lib/                       # Code source Flutter
│   ├── assets/                # Ressources statiques
│   │   └── models/           # Modèles TFLite
│   ├── main.dart             # Point d'entrée
│   ├── models/               # Modèles de données
│   ├── screens/              # Écrans de l'application
│   ├── services/             # Services métier
│   ├── theme/                # Configuration thème
│   └── widgets/              # Composants réutilisables
├── test/                      # Tests unitaires
├── analysis_options.yaml      # Configuration linting
├── pubspec.yaml              # Dépendances
└── README.md                 # Cette documentation
```

##  API et Services

### CnnClassifier
```dart
class CnnClassifier {
  Future<void> loadModel();                    // Charge le modèle TFLite
  Future<PredictionResult> classify(File image); // Classifie une image
  void dispose();                             // Libère les ressources
}
```

### LstmPredictor
```dart
class LstmPredictor {
  Future<void> loadModel();                    // Charge le modèle YAHOO FINANCE
  Future<WeatherData> predictNextHours(int hours); // Prédit le cout bousier
}
```

### PredictionResult
```dart
class PredictionResult {
  final String predictedClass;     // Classe prédite (ex: "Chat")
  final double confidence;         // Score de confiance (0.0-1.0)
  final List<double> allScores;    // Scores pour toutes les classes
  final int inferenceTimeMs;       // Temps d'inférence en ms
  final DateTime timestamp;        // Horodatage
  final String? imagePath;         // Chemin de l'image source
}
```

##  Tests

### Tests unitaires
```bash
flutter test
```

### Tests d'intégration
```bash
flutter test integration_test/
```

### Tests de widgets
```bash
flutter test test/widget_test.dart
```

##  Performance

### Métriques actuelles
- **Temps d'inférence CNN** : ~50-200ms sur mobile moderne
- **Taille des modèles** : ~2.5MB (CNN) + ~500KB (LSTM)
- **Mémoire** : ~50MB RAM en utilisation normale
- **Batterie** : Impact minimal (inférence GPU/NNAPI)

### Optimisations implémentées
- **Traitement en isolate** : Processing d'images en arrière-plan
- **Cache intelligent** : Résultats et images mis en cache
- **Lazy loading** : Chargement à la demande des écrans
- **Compression** : Images optimisées pour l'inférence

##  Contribuer

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

### Guidelines
- Respecter le style de code Flutter
- Ajouter des tests pour les nouvelles fonctionnalités
- Mettre à jour la documentation
- Utiliser des commits descriptifs

##  Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

##  Équipe

- **Développement** : Étudiants "Jovis"
- **Encadrement** : Professeurs
- **Supervision** : Équipe pédagogique

##  Remerciements

- **TensorFlow** pour TensorFlow Lite
- **Flutter** pour le framework incroyable
- **Institution académique** pour le cadre académique ENSPD
- **Communauté open source** pour les packages utilisés

---

**Neuro Vision Nine** - Démonstration des capacités de l'IA sur mobile 
