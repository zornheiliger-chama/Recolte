# Validation · Récolte 0.2.1 bêta

Date : **22 décembre 2026**.

Cible : WoW Forever **1.60.1**, interface **16001**. Référence locale : GatherMate2 **1.52.8**, HereBeDragons révision **35**, GatherMate2_Data **v43.0**.

## Résultats

- Syntaxe de tous les modules et tests validée avec Lua 5.1.5.
- **242 assertions fonctionnelles** avec l'interface française et le bloc réel d'itérateurs de GatherMate2 1.52.8 installé.
- **242 assertions fonctionnelles** avec l'interface anglaise et les mêmes itérateurs.
- **242 assertions fonctionnelles** avec une simulation autonome des contrats GatherMate2.
- Archive vérifiée : manifeste complet, chemins installables, égalité des fichiers sources et des fichiers archivés, absence de code et données tiers redistribués.

Ce sont les mêmes 242 vérifications exécutées dans plusieurs configurations ; les nombres ne s'additionnent pas.

## Vérifications nouvelles de la version 0.2.1

Le module `tests/banner.lua` couvre la migration de quatre à six secondes, la conservation d'une durée personnalisée, l'expiration minimum à six secondes, le maintien d'un emplacement proche au-delà d'une minute sans réinitialiser son apparition, la période de grâce, la disparition après sortie, l'absence de maintien pour les aperçus fictifs, le maintien d'une identité réelle et la perte de cette identité.

Il vérifie aussi la croix, l'absence de réouverture immédiate, le cooldown des cibles réelles fermées, la conservation de l'activation après fermeture, la pause/reprise via l'œil, la disponibilité indépendante des commandes lorsque le bandeau est masqué, l'icône barrée, la restauration silencieuse d'une cible encore suivie, le clic droit pour les réglages, la reprise via la mini-carte après fermeture des commandes compactes, la liaison au pistage, les infobulles, la fermeture du mode déplacement et le respect des pauses automatiques.

## Vérifications conservées de la version 0.2.0

Le module `tests/reactivity.lua` couvre les directions cardinales, la rotation du personnage, le déplacement de sa position, l'arrivée au point, les positions restreintes, la flèche masquée en l'absence de position réelle, la remontée initiale et le respect des déplacements ultérieurs, la détection de proximité reconnue par le catalogue ou par le curseur natif, le nom inaccessible, les exclusions de PNJ/coffres, la priorité des alertes réelles, les événements immédiats, le délai de 0,10 seconde, l'absence de répétition pour un même objet, la configuration explicite d'interaction et sa restauration préservant les changements ultérieurs.

Le moteur vérifie le remplacement d'un bandeau admissible après l'intervalle de 0,35 seconde, le regroupement des points simultanés et l'absence de file tardive. La nouvelle logique de maintien empêche ce remplacement pour une cible encore suivie ; une détection réelle reste prioritaire.

Les contrôles précédents restent présents : réglages, valeurs invalides/restreintes, conversions, filtres, imports, zone vide, dépendance absente, choix du point le plus proche, retour après délai, hystérésis, thèmes, déplacement, langues, pauses, commandes, bouton de mini-carte, pistage natif, catégories préservées, combat, gestionnaires de boutons et infobulles.

## Limites de validation

Les widgets et les fonctions natives sont simulés. La passe avec GatherMate2 installé charge son bloc d'itérateurs depuis le fichier local ; elle n'est pas une connexion au serveur ni une session de jeu.

Le code des add-ons existants installés a été inspecté pour confirmer les signatures d'API utilisées pour les lignes de flèche, la cible `softinteract`, `SetUnitCursorTexture`, les positions HereBeDragons et les paramètres d'interaction. Aucun code tiers n'est inclus dans le ZIP.

Aucun paramètre du client réel, aucune préférence de pistage et aucune donnée GatherMate2 n'ont été modifiés pendant ces tests.

La lecture des points jaunes n'est pas implémentée. La fréquence demandée de 0,10 seconde ne prouve pas une détection d'apparition de ressource en 0,10 seconde. Les informations de proximité dépendent de ce que le client expose à cet instant.

## Rejouer

Depuis la racine du projet, avec Lua 5.1 :

```sh
lua tests/run.lua
lua tests/run.lua "/chemin/Interface/AddOns/GatherMate2"
RECOLTE_TEST_LOCALE=enUS lua tests/run.lua "/chemin/Interface/AddOns/GatherMate2"
```

## À vérifier en jeu

- Reconnaissance du manifeste et placement réellement haut après migration.
- Sens de la flèche lors de rotations du personnage, à différentes échelles d'interface.
- Qualité des noms et icônes, taille et lisibilité native du bandeau.
- Maintien pendant le déplacement, boutons de fermeture et œil, commandes compactes après une pause.
- Détection native de plantes et minerais avant la récolte, et informations réellement accessibles sur Forever.
- Portée effective, angle de visée, terrain et restauration des réglages d'interaction.
- Conservation du pistage et des préférences en présence d'autres interfaces.
- Sons, performances du client, conditions de mouvement et fenêtre en arrière-plan.
