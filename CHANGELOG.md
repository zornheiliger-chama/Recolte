# Récolte · Historique

## 0.2.2 bêta · 22 décembre 2026

- Arrivée à 10 m : fermeture et passage à une autre cible proche, même avant la durée minimale.
- Marge de réarmement à 18 m et conservation du délai pour éviter les répétitions à l'arrivée.
- Choix sur les données du contrôle courant ; les candidats non affichés restent admissibles, sans ancienne file de messages.
- Respect de la durée minimale pour les autres changements de prédiction ; priorité conservée pour les détections réelles.
- Panneau par clic droit sur la mini-carte : rayon 20–200 m, durée 2–60 s, maintien, taille 60–160 %, plantes/minerais, combat et instances.
- Libellés directs pour autoriser les alertes en combat ou en instance ; fermeture immédiate d'une catégorie désactivée.
- Éditions FR et EN installables séparément, guides traduits et prérequis GatherMate2 + GatherMate2_Data + import explicités.
- 285 vérifications fonctionnelles ; 286 pour chaque édition distribuée avec une langue de client opposée.

### English

Arrival at 10 m closes the current banner and releases another nearby target, with an 18 m margin and cooldown before rearming. Unshown candidates remain eligible and every handoff uses the current snapshot. Other known-location changes respect the minimum display time. The minimap settings panel exposes all requested controls with direct combat/instance toggles. Separate French and English packages and guides are provided. Both GatherMate2 and GatherMate2_Data, followed by database import, are required.

## 0.2.1 bêta · 22 décembre 2026

- Durée minimale par défaut portée de quatre à six secondes, plage de deux à soixante secondes.
- Maintien facultatif du bandeau tant que la même cible reste suivie à proximité.
- Conservation de la flèche pour le temps de suivi, sans répétition du son.
- Croix pour fermer seulement la notification et empêcher sa réouverture immédiate.
- Œil partageant les actions et la liaison au pistage du bouton de mini-carte.
- Commandes compactes utilisables en pause et restauration silencieuse de la cible encore suivie.
- 242 vérifications fonctionnelles et validation syntaxique Lua 5.1.

## 0.2.0 bêta · 22 décembre 2026

- Bandeau remonté et migration initiale des anciennes positions basses.
- Flèche relative au personnage pour les positions exploitables.
- Contrôle à 0,10 seconde et suppression de l'attente de fin du bandeau précédent.
- Regroupement des arrivées simultanées et suppression des files de messages tardifs.
- Détection réelle expérimentale via la cible d'interaction, distincte des emplacements connus.
- Configuration de proximité explicite et réversible depuis les réglages.
- 194 vérifications fonctionnelles en FR/EN et validation syntaxique Lua 5.1.

## 0.1.1 bêta · 22 décembre 2026

- Ajout du bouton de mini-carte avec activation/suspension, accès aux réglages, infobulle et déplacement mémorisé.
- Ajout de la liaison facultative aux suivis natifs de plantes et minerais lors des actions explicites de l'utilisateur.
- Réaction immédiate à MINIMAP_UPDATE_TRACKING et suppression du bandeau si le suivi de récolte est arrêté.
- Préservation des autres catégories suivies et de la sélection native ; aucune alternance automatique.
- Gestion explicite des changements impossibles en combat, des API absentes et des états restreints.
- Correction du diagnostic lorsque la lecture du pistage ne renvoie pas de données exploitables.
- 140 vérifications fonctionnelles et vérification syntaxique Lua 5.1.

## 0.1.0 bêta · 22 décembre 2026

Première version avec alertes d'approche sur les emplacements GatherMate2 importés, bandeau, nom, icône, distance, son et réglages.
