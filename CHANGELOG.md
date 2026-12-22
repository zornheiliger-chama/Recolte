# Récolte · Historique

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
