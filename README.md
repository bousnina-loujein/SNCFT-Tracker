# SNCFT Tracker

Application mobile Flutter pour suivre les trains en temps réel, réalisée pendant un stage d'ingénieur à la SNCFT (Société Nationale des Chemins de Fer Tunisiens) en 2025.

Un boîtier ESP32 relève la position GPS du train. L'application l'affiche sur une carte et donne accès à la liste des trains et aux alertes.

## Fonctionnalités

**Voyageurs et agents**

- Carte du train, mise à jour en direct par Socket.IO, avec une actualisation de secours toutes les 10 secondes
- Liste des trains, alertes et historique d'activité
- Inscription, connexion et mot de passe oublié
- Préférences de notification
- Interface en français, arabe, anglais et espagnol

**Administration**

- Tableau de bord
- Ajout, modification et suppression de trains
- Journal des dernières positions

## À terminer

Gestion des utilisateurs, contrôle des alertes, paramètres système et situation du train : l'interface est prête, il reste à la relier à l'API

## Technologies

| Besoin | Outil |
| --- | --- |
| Application | Flutter, Dart |
| Carte | flutter_map, OpenStreetMap |
| Temps réel | socket_io_client |
| Appels API | Dio, avec jeton JWT |
| Stockage du jeton | flutter_secure_storage |
| Traductions | flutter_localizations, fichiers ARB |

## Organisation du code

```text
lib/
├── constants/   couleurs et adresse du serveur
├── i18n/        choix de la langue
├── l10n/        traductions
├── models/      modèle de train
├── screens/     écrans, classés par fonctionnalité
└── services/    appels à l'API et stockage du jeton
```

## Lancer l'application

Il faut Flutter avec Dart 3.8 ou plus récent, et l'[API SNCFT](https://github.com/bousnina-loujein/sncft-backend-api) démarrée sur le port 4000.

```bash
git clone https://github.com/bousnina-loujein/SNCFT-Tracker.git
cd SNCFT-Tracker
flutter pub get
flutter run
```

Par défaut, l'application cherche l'API sur `10.0.2.2`, l'adresse du PC vue depuis l'émulateur Android. Sur un téléphone connecté au même Wi-Fi, indiquez l'adresse IP du PC :

```bash
flutter run --dart-define=HOST=192.168.1.50
```

## Les autres parties du projet

- [API](https://github.com/bousnina-loujein/sncft-backend-api) : NestJS, MongoDB
- [Tableau de bord web](https://github.com/bousnina-loujein/sncft-web-dashboard) : Flutter Web
- [Tests GPS et flux Node-RED](https://github.com/bousnina-loujein/sncft-iot-testing) : Arduino, MQTT
- [Carte électronique](https://github.com/bousnina-loujein/sncft-pcb-design) : ESP32, GPS
- [Antenne GPS](https://github.com/bousnina-loujein/sncft_AntenneGps_CST) : simulation CST
- [Modèle prédictif](https://github.com/bousnina-loujein/sncft-smart-model) : TensorFlow

## Auteure

Loujein Bousnina, ingénieure diplômée d'ESPRIT.
[LinkedIn](https://www.linkedin.com/in/loujein-bousnina/) | [Portfolio](https://bousnina-loujein.github.io/)
