# Récolte for Taurens

Branche expérimentale `feature/recolte-for-taurens`, issue de Récolte 0.6.2 bêta. **Prototype de développement 0.1.0, sur une branche dédiée. Aucune nouvelle release officielle ni publication CurseForge.** Cible : WoW Forever 1.60.1, interface 16001. Auteur : Chamalla.

[English](README.en.md)

Un radar de plantes destiné aux **Tauren qui ne sont pas herboristes**. Il utilise les positions enregistrées ou importées dans GatherMate2 pour signaler une plante potentielle à proximité, avec un bandeau, un son et une flèche.

## Fonctionnement retenu

- Uniquement les plantes et les personnages Tauren sans Herboristerie.
- Emplacements les plus proches en premier, sans classement de rareté ou de gain de compétence.
- Nom de la plante, distance horizontale et mention explicite « présence à vérifier ».
- Son, flèche, bouton Suivante, fermeture et mise en pause par le bouton de mini-carte ou l'œil.
- Un panneau unique : activation, son, rayon de 20 à 200 m, durée de 2 à 60 s, taille de 60 à 160 %, pause en vol, test et déplacement du bandeau.
- Thème Tauren fixe « Gardiens des plaines » : totems sculptés, bois, cuir, plumes, terre cuite et turquoise.
- Mise en pause en combat, en instance et pendant la mort. Les données de race ou de métier indisponibles suspendent le suivi.

Le suivi de progression, le classement orange/jaune/vert/gris, les minerais, les recettes et le rapport de session ont été retirés. Cette édition ne lit ni ne modifie les réglages de Récolte standard. Son dossier `RecolteTaurens`, ses variables `RecolteTaurensDB`, ses commandes et ses fenêtres sont distincts.

## Données indispensables

Installer **[GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)** et **[GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)** pour Forever, puis **importer manuellement les plantes depuis `/gathermate`**. La base n'est pas incluse.

Les filtres d'affichage et de métier de GatherMate2 sont ignorés lors de la lecture des plantes, sans modifier GatherMate2. Le pistage natif des plantes n'est pas nécessaire. Aucun réglage natif de pistage ou d'interaction n'est modifié.

Un emplacement connu ne confirme pas l'apparition actuelle de la plante, ni sa disponibilité pour le racial. Le jeu valide son utilisation et la récolte. L'addon ne lit pas les points jaunes natifs, ne lance aucun sort et ne récolte pas automatiquement. La flèche pointe vers une position cartographique ; elle ne calcule pas de chemin. Les alertes ne sont pas conditionnées par le temps de recharge du racial.

## Version de test

[ZIP de test installable](downloads/Recolte_for_Taurens_0.1.0-taurens-alpha_preview.zip). Archive de prévisualisation, distincte des releases officielles.

## Installation du prototype

1. Construire le paquet avec `python3 scripts/build_taurens.py`, ou copier uniquement `RecolteTaurens` dans `_forever_/Interface/AddOns/`.
2. Redémarrer le jeu, avec les deux dépendances installées et la base importée.
3. Ouvrir `/recoltetaurens` ou `/rct`, puis **Tester**. Le test utilise un Lotus noir fictif et reste accessible pour vérifier l'interface.
4. Effectuer un essai en jeu avec un Tauren sans Herboristerie. La validation automatisée simule les API du jeu.

Le paquet suit automatiquement la langue du client : français pour frFR, anglais sinon. Le bouton de mini-carte active ou suspend le tracker au clic gauche et ouvre le panneau au clic droit. Les commandes `/rct test`, `/rct move`, `/rct on`, `/rct off` et `/rct diag` sont disponibles.

## Propositions graphiques

**Piste 03 · Gardiens des plaines choisie par Nicolas.** Le panneau, le bandeau et le médaillon emploient des textures originales dérivées de cette direction, avec une flèche ivoire séparée. Les textes et les commandes restent gérés par le jeu.

![Direction graphique retenue : Gardiens des plaines](assets/taurens/concepts/03_Gardiens_des_Plaines.png)

Les trois images ci-dessous sont des **maquettes graphiques générées**, avec données fictives. Elles ne sont pas des captures du jeu. Le rendu natif doit encore être validé en jeu.

| Piste | Univers | Visuel |
| --- | --- | --- |
| 01 · Mulgore | Bois chaud, cuir, turquoise et herbes des plaines | [01_Mulgore.png](assets/taurens/concepts/01_Mulgore.png) |
| 02 · Terre-Mère | Racines, feuillage, vert profond et pierres émeraude | [02_Terre_Mere.png](assets/taurens/concepts/02_Terre_Mere.png) |
| 03 · Gardiens des plaines | Totems sculptés, motifs terre cuite, cuir et plumes | [03_Gardiens_des_Plaines.png](assets/taurens/concepts/03_Gardiens_des_Plaines.png) |

La piste 03 est le thème unique de cette édition. [Brief de création](docs/DIRECTION_GRAPHIQUE.md). [Validation](VALIDATION.md).

## Organisation de cette branche

La branche `main` et les releases Récolte standard restent inchangées. Le dossier `Recolte` et ses anciennes ressources sont conservés comme référence dans le dépôt ; le paquet Tauren contient uniquement `RecolteTaurens`. Le build et les tests dédiés sont `scripts/build_taurens.py` et `tests/taurens_run.lua`.
