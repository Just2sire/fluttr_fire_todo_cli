# Todo CLI (Dart)

Une application en ligne de commande (CLI) de gestion de tâches développée en Dart pur.

## Fonctionnalités

- **Ajout de tâches** : Titre, priorité (Faible, Moyen, Élevé), date limite optionnelle (`JJ/MM`), et support des tâches urgentes.
- **Gestion intelligente des dates** : Entrez simplement `JJ/MM`. L'année en cours est sélectionnée si la date n'est pas encore passée, sinon l'année suivante est attribuée automatiquement.
- **Liste des tâches** : Affichage avec tri par priorité (par défaut), par date limite ou par titre.
- **Marquer comme terminée** : Mise à jour du statut d'une tâche via son identifiant.
- **Suppression** : Suppression d'une tâche existante de la liste.
- **Persistance locale** : Sauvegarde automatique dans un fichier local JSON (`tasks.json`).

## Structure du projet

```text
lib/
  ├── exceptions/        # Exceptions personnalisées (TaskNotFoundException, etc.)
  ├── formatters/        # Formateurs d'affichage CLI (TaskFormatter interface)
  ├── models/            # Modèles, classe abstraite Task (StandardTask, UrgentTask) & interfaces
  ├── repository/        # Dépôt générique Repository<T> & JsonRepository<T>
  ├── services/          # Logique métier (TaskService)
  └── utils/             # Utilitaires (date_parser.dart)
bin/
  └── todo_cli.dart      # Point d'entrée CLI
test/
  └── todo_cli_test.dart # Tests unitaires avec package test
```

## Configuration & Prérequis

Avoir le SDK Dart installé (Dart `>= 3.1.0`).

Installer les dépendances :
```bash
dart pub get
```

## Utilisation

Pour lancer l'application CLI :
```bash
dart run bin/todo_cli.dart
```

## Exécuter les tests

Pour exécuter les tests unitaires :
```bash
dart test
```
