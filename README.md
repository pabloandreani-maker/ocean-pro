## Ocean Pro – App iOS (Surf & Pêche)

**Vision**: Ocean Pro est une application mobile pour surfeurs et pêcheurs qui fournit une aide à la décision personnalisée, et non une simple app météo. Elle prédit la qualité de session, identifie les conditions personnelles optimales, recommande des créneaux horaires et détecte des patterns de performance cachés.

### Architecture générale

L’architecture suit les couches décrites dans le PRD, adaptées à iOS / SwiftUI :

- **Présentation (`App/`)** : Vues SwiftUI, navigation, composants UI.
- **Application (`Core/UseCases` + `App/ViewModels`)** : orchestration des cas d’usage, glue entre UI, domaine et data.
- **Domaine (`Core/Entities`, `Core/ValueObjects`, `Core/UseCases`)** : logique métier pure (sessions, spots, scores, prédictions).
- **Données (`Data/`)** : repositories, accès Firebase (Firestore) et APIs externes (météo, marées…).
- **Intelligence (`Intelligence/`)** : moteur de features, scoring, détection de patterns, construction du dataset pour l’IA.
- **Configuration (`Config/`)** : poids de scoring, paramètres IA.

La règle clé est la **séparation stricte** : aucune logique prédictive ne vit dans l’UI. L’UI consomme uniquement des cas d’usage ou des ViewModels.

### Pile technologique

- **Langage** : Swift 5+
- **UI** : SwiftUI (iOS 16+ recommandé)
- **Architecture** : Clean / hexagonale inspirée (couches Domaine / Données / Application / Présentation)
- **Backend-as-a-Service** : Firebase (Firestore, Authentication, Crashlytics, éventuellement Analytics)

### Intégration Firebase (haut niveau)

1. Créer un projet Firebase (voir documentation officielle).
2. Enregistrer l’app iOS dans Firebase, télécharger le `GoogleService-Info.plist` et l’ajouter au projet Xcode.
3. Ajouter le SDK Firebase via **Swift Package Manager** avec l’URL du repo `https://github.com/firebase/firebase-ios-sdk.git`.
4. Activer au minimum :
   - `FirebaseCore`
   - `FirebaseFirestore`
   - Optionnel : `FirebaseAuth`, `FirebaseAnalytics`, `FirebaseCrashlytics`.

La couche `Data/Repositories` expose uniquement des **protocoles Swift**. Les implémentations Firebase vivent dans `Data/Database/Firebase`.

### IA et moteur de scoring

- **Phase 1** : scoring statique par somme pondérée (poids définis dans `Config/ScoringWeights.swift`).
- **Phase 2** : adaptation dynamique des poids par utilisateur.
- **Phase 3** : intégration d’un modèle ML (Core ML ou Vertex AI via Firebase).
- **Phase 4** : clustering de conditions (PatternDetector).

Contraintes fortes (depuis le PRD) :

- **Aucune logique prédictive dans l’UI**.
- Toutes les variables environnementales sont **normalisées** (0–1 ou plage contrôlée).
- Les fonctions IA sont **pures** (pas d’effets de bord, data en entrée → résultat déterministe en sortie).
- Toujours fournir un **score de repli déterministe** si les données sont incomplètes.

### UI & Apple HIG

L’UI est construite en SwiftUI en suivant les Human Interface Guidelines :

- Utilisation de `NavigationStack`, typographie SF, couleurs système.
- Dashboard simple, lisible, orienté **score prédictif**, **confiance**, **créneau recommandé** et **explication** (pas de boîte noire).
- Formulaire de saisie de session optimisé pour un usage rapide sur le terrain.

### Structure de dossiers (iOS)

    /App
      /Screens
      /Components
      /Navigation
      /ViewModels
      OceanProApp.swift

    /Core
      /Entities
      /ValueObjects
      /UseCases

    /Intelligence

    /Data
      /Repositories
      /Database
      /API

    /Config

### Prochaines étapes

- Implémenter les entités (`User`, `Spot`, `Session`, `EnvironmentalData`).
- Implémenter les value objects (`Score`, `Prediction`).
- Coder `FeatureExtractor` et `ScoreEngine` (Phase 1).
- Créer un premier Dashboard SwiftUI connecté à un ViewModel qui utilise les cas d’usage.

# ocean-pro
# ocean-pro
