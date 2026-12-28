# Récolte · Alertes

**WoW Forever 1.60.1 · Interface 16001 · Par Chamalla · Version 0.6.2 bêta**

[English documentation](README.en.md)

Récolte affiche un bandeau haut avec nom, icône, son et flèche de direction pour les métiers de récolte.

**Prérequis : installer [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) ET [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), versions Forever, puis importer les données de plantes et minerais dans `/gathermate`. Installer la DB ne réalise pas l'import. Ces dépendances ne sont pas incluses.**

## Télécharger

| Édition | Add-on installable | Guide |
| --- | --- | --- |
| Française | [ZIP FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_v0.6.2_FR_beta.zip) | [Guide FR](docs/Recolte_Documentation_v0.6.2_FR_beta.md) |
| Anglaise | [ZIP EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_v0.6.2_EN_beta.zip) | [English guide](docs/Recolte_Documentation_v0.6.2_EN_beta.md) |

[Version et fichiers](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.6.2-beta). Choisis une seule édition : elles utilisent le même dossier **Recolte** et les mêmes préférences. L'édition fixe la langue de l'interface ; les noms de ressources fournis par GatherMate2 suivent sa langue.

## Neuf effets visuels sur la ressource

Le nouvel onglet **Effets visuels** ajoute neuf animations sur la plante ou le filon réellement ciblé par l'interaction du jeu : **Halo vivant**, **Étincelles en spirale**, **Sceau runique**, **Faisceau**, **Balise**, **Orbites**, **Vortex**, **Fontaine d'étincelles** et **Ondes**.

La lumière est verte pour les plantes et dorée pour les minerais, avec des cœurs clairs et une aura colorée. La grille affiche neuf vignettes fixes et un grand aperçu animé du style sélectionné. Les boutons Plantes / Minerais changent la catégorie de l'aperçu ; les filtres de détection restent dans Général.

| Réglage visuel | Plage | Défaut |
| --- | --- | --- |
| Taille de l'effet | 50 à 200 % | 100 % |
| Intensité lumineuse | 50 à 300 % | 180 % |
| Opacité | 10 à 100 % | 65 % |
| Vitesse | 0,5 à 2 | 1 |
| Décalage vertical | -100 à +100 px | -30 px |

Ouvre `/recolte effets`, choisis ton style, puis utilise **Réparer l'affichage** hors combat pour préparer la proximité et le repère natif si nécessaire. Une préparation déjà fonctionnelle reste valable. Le scanner ne change jamais automatiquement les préférences du jeu. Les deux boutons de restauration préservent les préférences initiales et les modifications ultérieures du joueur.

Une seule ressource réelle porte l'effet à la fois, celle sélectionnée par l'interaction native, à courte portée. L'animation reste attachée même après la fermeture du bandeau et disparaît quand la cible ou son repère visible est perdu. Les points historiques GatherMate2 ne déclenchent pas ces animations. Les filtres de métier, la progression seule et les pauses en combat, instance, vol et mort sont respectés.

Les noms reconnus par GatherMate2 restent identiques à toutes les distances : le nom principal de la plante ou du minerai est conservé. Les préférences précédentes de style, taille, transparence, vitesse et placement sont préservées.

![Neuf effets visuels de Récolte](assets/previews/Recolte_Effets_Visuels.png)

*Aperçu hors jeu composé à partir des textures et positions de l'add-on, avec des silhouettes illustratives de ressources. L'ancrage a été confirmé en jeu ; les graphismes restent ajustables selon tes préférences et réglages d'affichage.*

## Nouveautés

Les choix de son portent les noms courts **Son 1**, **Son 2** et **Son 3** pour rester lisibles dans les boutons. Les sons associés et le choix déjà enregistré sont conservés.

Le rapport et les possibilités de craft fonctionnent désormais de façon autonome. Les ressources récoltées sont reliées aux recettes connues de ton autre métier, mémorisées en ouvrant sa fenêtre native. Les prix de l'hôtel des ventes et l'intégration à Atelier ont été retirés. Les trois colonnes restantes conservent le tri.

| Plaquettes | Français | English |
| --- | --- | --- |
| Générale | [PNG FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_FR.png) | [PNG EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_EN.png) |
| Horde | [PNG FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_Horde_FR.png) | [PNG EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.6.2-beta/Recolte_Plaquette_Horde_EN.png) |

## Rapport de session

Le menu propose **Général**, **Rapport de session** et **Effets visuels**. Accès direct : `/recolte session` ou `/recolte rapport`. Chaque objet réellement ramassé est agrégé par ressource, avec son icône, sa catégorie **Minage / Herboristerie**, sa quantité et ses recettes liées. Les bonus de récolte sont inclus.

La collecte corrèle une réussite de récolte, les sources du butin et les messages de réception du personnage. Détecter un emplacement ou ouvrir le butin ne suffit pas. Sacs préexistants, achats, échanges, créations et butins de monstres sont exclus. Cette corrélation reste à confirmer dans une session Forever, notamment en ramassage automatique et avec les sacs pleins.

La session commence à la connexion. `/reload` conserve les quantités ; une nouvelle connexion démarre un nouveau rapport pour ce personnage. Le suivi reste indépendant des alertes et du filtre de progression. **Suspendre le suivi** arrête le comptage et son chronomètre ; **Reprendre** continue. **Nouvelle session**, confirmée dans les cinq secondes, remet seulement le rapport à zéro.

### Tri

Les trois colonnes **Ressource / catégorie**, **Qté** et **Recettes liées** sont cliquables. Le premier clic trie les noms par ordre croissant ou les nombres par ordre décroissant ; le suivant inverse le sens. Le tri est global avant pagination, avec une flèche active et des égalités stables. Un nombre de recettes inconnu reste en bas dans les deux sens. La catégorie reste sous le nom ; le premier en-tête trie par nom.

Le choix reste actif lors des rafraîchissements et des changements d'onglet, jusqu'à la déconnexion. Changer de tri revient à la première page et conserve la ressource sélectionnée et ses recettes.

### Possibilités de craft dans l'autre métier

**Récolte mémorise lui-même les recettes connues du personnage.** Ouvre la fenêtre native de chacun de tes métiers de fabrication, ainsi que la **Fonte** pour les transformations de minerais, puis reviens au rapport. La lecture se lance automatiquement ; **Lire le métier ouvert** permet de la redemander. Aucune autre extension de fabrication n'est nécessaire.

Clique une ressource récoltée pour voir les recettes apprises qui l'utilisent directement ou via une transformation connue, par exemple **minerai → barre → objet d'ingénierie**. Les deux métiers principaux et les métiers secondaires de fabrication, comme la Cuisine, sont pris en compte lorsqu'ils sont appris. Seuls les métiers actuellement présents sur ce personnage sont utilisés ; oublier un métier retire ses recettes des propositions.

Les recettes sont conservées par personnage dans les données propres à Récolte, y compris après reconnexion. Ouvre à nouveau le métier après un nouvel apprentissage. Les listes natives peuvent être filtrées : une lecture filtrée est signalée comme partielle, préserve les recettes déjà mémorisées et ne change aucun filtre du jeu. Sans recette trouvée et sans couverture complète, le nombre reste **Inconnu**, pas zéro. Une liste vide pendant le chargement n'efface pas un relevé valide.

Les recettes prises en charge produisent un objet et ont des composants obligatoires fixes. Les variantes à choix de composants, monnaies, qualités multiples et recettes sans objet de sortie sont exclues. Une liste vide ne prouve donc pas l'absence de toute recette possible. Les liens intermédiaires sont bornés en profondeur et en travail.

Chaque recette affiche son métier et le nombre de fabrications couvertes par ses **composants directs dans les sacs**. Ce nombre utilise tous les sacs du personnage, pas uniquement la récolte de cette session ; il exclut la banque et n'est pas cumulable entre recettes. **Via intermédiaire** signale une transformation à réaliser ; **Composants à compléter** signale des manquants directs. Le survol détaille les composants et la production minimale. Outils, ateliers, délais et conditions spéciales restent à vérifier. Récolte ne lance aucune fabrication.

Les colonnes de prix et d'estimation financière ont été retirées. Les données visibles se rafraîchissent chaque seconde ; les listes de recettes sont invalidées à la lecture des métiers et aux changements de compétence. Le chargement est réparti en lots de 25 recettes pour préserver la réactivité des alertes.

## Panneau de commande

| Paramètre | Choix |
| --- | --- |
| Skin du bandeau | Sobre, Alliance, Horde |
| Rayon des emplacements connus | Curseur de 20 à 200 m, initialement 80 m |
| Durée minimale du bandeau | Curseur de 2 à 60 s, initialement 6 s, sauf arrivée ou cible plus prioritaire |
| Maintien de la cible proche | Oui / non, activé initialement, jusqu'à l'arrivée ou la perte de proximité |
| Taille du bandeau | Curseur de 60 à 160 %, initialement 100 % |
| Plantes et minerais | Activables séparément |
| Ressources permettant de progresser | Désactivé initialement ; orange, jaune et vert uniquement si activé |
| Alertes en combat, en instance et en vol | Activables séparément, suspendues initialement |

Sons, flèche, icône, filtres GatherMate2, liaison au pistage, délai de répétition et position restent réglables. La qualité du matériau principal est un critère secondaire, après la progression et la confirmation. Elle ne dépend ni des prix AH ni d'un éventuel butin secondaire rare.

## Installation

1. Installe et active les **deux dépendances**, puis importe la DB Forever dans GatherMate2.
2. Télécharge un ZIP **FR ou EN** ci-dessus. Les archives « Source code » de GitHub contiennent le projet de développement.
3. Ferme WoW et copie uniquement son dossier **Recolte** dans `World of Warcraft/_forever_/Interface/AddOns/`, en remplaçant l'ancien.
4. Relance le jeu et ouvre `/recolte`, puis **Tester l'alerte**.
5. Pour le mode expérimental d'interaction, clique **Activer la proximité**, hors combat. **Rétablir l'interaction** restaure les préférences précédentes restées inchangées.

Les préférences sont conservées lors des mises à jour et du changement d'édition.

## Contrôles

| Action | Résultat |
| --- | --- |
| Mini-carte ou œil : clic gauche | Activer / suspendre Récolte |
| Mini-carte ou œil : clic droit | Ouvrir les réglages |
| Mini-carte : glisser | Déplacer le bouton |
| Suivante | Passer immédiatement à un autre point proche admissible |
| Croix | Fermer seulement la notification courante |
| `/recolte` ou `/rcl` | Panneau de commande |
| `/recolte test` | Aperçu fictif |
| `/recolte move` | Déplacer / verrouiller le bandeau |
| `/recolte on` / `/recolte off` | Activer / suspendre |
| `/recolte diag` | Diagnostic |

## Ce que l'alerte indique

**Emplacement connu à proximité** : position enregistrée ou importée dans GatherMate2, avec présence actuelle non vérifiée.

**Ressource détectée à proximité** : cible native d'interaction actuellement identifiable comme plante ou minerai. Sa portée dépend du terrain et des informations exposées par le client. Ce mode est expérimental.

Récolte ne lit pas les points jaunes natifs de la mini-carte. La flèche et l'arrivée à 10 m utilisent uniquement une position exploitable. Pour une cible réelle sans position accessible, aucune distance n'est inventée : son maintien prend fin à la perte de la cible native ou à la fermeture manuelle. Les distances sont horizontales, sans calcul de chemin ni d'étage.

Le contrôle est demandé toutes les **0,10 s**, avec un intervalle de **0,35 s** entre deux alertes de positions connues. Cela ne garantit pas la détection d'une apparition dans ces délais. Un clic sur Suivante déclenche un contrôle immédiat et contourne uniquement les délais de notification, en respectant les filtres et les pauses.

## Développement et validation

**697 vérifications fonctionnelles** passent en FR et EN avec les API et widgets simulés, dont une passe avec les itérateurs réels de GatherMate2 1.52.8. Les éditions distribuées sont aussi vérifiées sur un client de langue opposée. Voir [VALIDATION.md](VALIDATION.md).

```sh
lua tests/run.lua
python3 scripts/build_release.py
```

Le [guide complet](docs/Recolte_Documentation_v0.6.2_FR_beta.md) décrit les limites et les tests en jeu. Aucun code ni base de données tiers n'est redistribué. Récolte ne récolte, ne clique, ne déplace le personnage et ne déclenche aucune interaction à ta place.
