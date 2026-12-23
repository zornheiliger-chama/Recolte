# Récolte · Alertes

**WoW Forever 1.60.1 · Interface 16001 · Par Chamalla · Version 0.4.1 bêta**

[English documentation](README.en.md)

Récolte affiche un bandeau haut avec nom, icône, son et flèche de direction pour les métiers de récolte.

**Prérequis : installer [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) ET [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), versions Forever, puis importer les données de plantes et minerais dans `/gathermate`. Installer la DB ne réalise pas l'import. Ces dépendances ne sont pas incluses.**

## Télécharger

| Édition | Add-on installable | Guide |
| --- | --- | --- |
| Française | [ZIP FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.4.1-beta/Recolte_v0.4.1_FR_beta.zip) | [Guide FR](docs/Recolte_Documentation_v0.4.1_FR_beta.md) |
| Anglaise | [ZIP EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.4.1-beta/Recolte_v0.4.1_EN_beta.zip) | [English guide](docs/Recolte_Documentation_v0.4.1_EN_beta.md) |

[Version et fichiers](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.4.1-beta). Choisis une seule édition : elles utilisent le même dossier **Recolte** et les mêmes préférences. L'édition fixe la langue de l'interface ; les noms de ressources fournis par GatherMate2 suivent sa langue.

## Nouveautés

- **Correctif de fermeture des options** : la croix ferme la fenêtre complète depuis Général et Rapport de session. La mise à l’échelle porte sur toute la fenêtre.

- Deux onglets : **Général** et **Rapport de session**, accessible aussi par `/recolte session`.
- Ressources réellement récoltées, regroupées par objet et catégorie : quantités, prix unitaire enregistré, valeur brute estimée et recettes liées.
- Sélection d'une ressource pour voir les recettes apprises du personnage, directement ou via une transformation apprise, et les quantités couvertes par les sacs.
- Intégration **Atelier facultative**, en lecture seule : synchroniser les métiers et scanner l'HDV dans Atelier. Sans données, le comptage fonctionne et les prix restent inconnus.
- Rapport conservé après `/reload`, nouvelle session à la connexion ; commandes de pause/reprise et remise à zéro confirmée. Le suivi des récoltes reste indépendant des alertes.

- Infobulle du **gain de compétence à droite de l'encart**, avec une marge, pour dégager les commandes de fermeture et de suspension.
- Encarts **Gain et Suivante plus larges**, avec davantage de marge intérieure autour du texte. La hauteur du bandeau est ajustée pour conserver leur espacement ; le nom et la distance réservent automatiquement la place nécessaire.

- Option **« Ressources permettant de progresser »**, désactivée initialement : ne conserve que les ressources orange, jaunes ou vertes dans les alertes et Suivante. Les ressources grises, au plafond, inaccessibles ou au gain inconnu sont masquées. Les repères de GatherMate2 ne sont pas modifiés.
- Une cible qui devient grise ou atteint son plafond disparaît sans attendre la durée minimale. Désactiver le filtre permet à nouveau les ressources sans gain. L'aperçu fictif conserve ses quatre couleurs.
- Infobulle de **Suivante sous le bouton**, bandeau légèrement plus haut, bouton mieux espacé et ligne de distance remontée.
- **Progression d'abord : orange → jaune → vert → gris**, en fonction de la compétence actuelle du personnage en minage ou en herboristerie. Suivante applique le même classement.
- Un encart coloré **« +1 possible »** affiche la difficulté estimée et le niveau actuel, par exemple **« Jaune · 150/225 »**. Gris affiche **« Aucun gain »**, un plafond **« Plafond atteint »**, et une ressource inaccessible **« Trop difficile »**.
- Le nom garde sa couleur de qualité d'objet. La couleur de l'encart indique le potentiel de progression, qui est une information différente.
- La progression passe aussi avant la confirmation à courte portée : un emplacement connu orange peut prendre le relais sur une ressource réelle verte. À progression égale, confirmation réelle, qualité du matériau puis distance départagent les cibles.
- Le niveau est actualisé après un gain de compétence, un apprentissage ou un changement de plafond, sans `/reload`. Les bonus de récolte sont pris en compte pour l'accès à une ressource ; la progression est estimée depuis le niveau de base.
- Les ressources trop difficiles, les métiers non appris et les seuils inconnus ne reçoivent pas de fausse promesse de gain. Un plafond atteint est classé avec les ressources sans gain.

Le bandeau HD, les thèmes, la flèche, Suivante, la croix, l'œil, les confirmations agrandies et leur pulsation sont conservés. Le passage de cible à 10 m et les pauses en combat, en instance et en vol restent actifs.

**Il s'agit d'une estimation fondée sur les seuils connus : aucun point ni pourcentage de chance n'est garanti.** L'aperçu `/recolte test`, puis Suivante, permet d'essayer les quatre couleurs avec des données fictives.

## Rapport de session

Le menu comporte deux onglets : **Général**, qui conserve tous les réglages, et **Rapport de session**. Accès direct : `/recolte session` ou `/recolte rapport`.

Le tableau regroupe chaque objet réellement ramassé en une seule ligne, avec son icône, sa catégorie **Minage / Herboristerie**, sa quantité cumulée, son prix unitaire HDV enregistré, sa valeur brute estimée et le nombre de recettes liées. Les bonus de récolte, par exemple pierres ou gemmes, sont inclus dans la catégorie de la récolte. La liste est paginée ; clique une ressource pour afficher ses recettes dans la partie basse.

La collecte corrèle une réussite de minage / herboristerie, les sources du butin et les messages de réception du personnage. Un simple emplacement détecté ou une fenêtre de butin ouverte ne suffit pas. Les objets des sacs avant la session, achats, échanges, créations et butins de monstres ne sont pas ajoutés. Une source ou un message inaccessible au client ne sont pas devinés. Cette corrélation doit être confirmée en jeu sur Forever, notamment en ramassage automatique et avec les sacs pleins.

La session commence automatiquement à la connexion. `/reload` conserve les quantités ; une nouvelle connexion démarre un nouveau rapport pour le personnage. Le suivi fonctionne indépendamment du bouton d'alertes et du filtre de progression : une ressource grise réellement récoltée est donc comptée. **Suspendre le suivi** arrête le comptage et son chronomètre ; **Reprendre** continue la session. **Nouvelle session**, puis confirmation dans les cinq secondes, remet seulement le rapport à zéro. Aucun inventaire n'est modifié. Les personnages disposent de rapports distincts ; aucun historique multi-session n'est créé.

### Prix et recettes avec Atelier

**Atelier est facultatif pour le comptage**, et nécessaire pour enrichir ce rapport de prix et recettes. Active-le, ouvre chaque métier pour synchroniser les recettes apprises, puis utilise son scan HDV. Récolte lit `AtelierDB` de schéma 1, sans le modifier et sans lancer de recherche HDV ou de fabrication. La démo privée d'Atelier n'est pas utilisée.

Les prix proviennent du marché de la région, du royaume et de la faction courants : saisie manuelle de vente d'Atelier si présente, sinon plus bas prix unitaire exploitable de son relevé. Survole une ligne pour voir la source, l'ancienneté et l'indication de relevé partiel. Un prix manquant reste **Inconnu**, et est exclu du total valorisé. Le résumé précise la couverture, par exemple 4/6 types valorisés. La valeur est brute, indicative, hors commission, dépôt, évolution du marché et ventes réelles ; aucun bénéfice n'est promis.

Seules les recettes synchronisées du personnage courant, correspondant à ses métiers actuellement appris et non marquées incompatibles par Atelier, sont utilisées. Les composants peuvent être liés directement ou via une transformation apprise, par exemple minerai → barre → objet d'ingénierie. Les chaînes sont limitées en profondeur et en travail pour garder l'interface réactive ; une liste vide n'est pas une preuve d'absence de recette non synchronisée.

Pour chaque recette : nom, métier et nombre de fabrications couvertes par les composants déjà présents dans les sacs. Ce nombre utilise les composants directs, sans banque, et n'est pas cumulable entre les différentes recettes. **Via intermédiaire** signale une transformation à réaliser ; **Composants à compléter** signale des manquants directs. Le survol détaille les composants, la production minimale et le prix unitaire du produit si connu. Outils, ateliers, délais et conditions spéciales restent à vérifier. Les coûts et bénéfices de transformation ne sont pas calculés ici.

Les données visibles se rafraîchissent chaque seconde ; les liens de recettes sont relus au plus toutes les cinq secondes. Les noms d'objets se résolvent quand le client les charge.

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

**610 vérifications fonctionnelles** passent en FR et EN avec les API et widgets simulés, dont une passe avec les itérateurs réels de GatherMate2 1.52.8. Les éditions distribuées sont aussi vérifiées sur un client de langue opposée. Voir [VALIDATION.md](VALIDATION.md).

```sh
lua tests/run.lua
python3 scripts/build_release.py
```

Le [guide complet](docs/Recolte_Documentation_v0.4.1_FR_beta.md) décrit les limites et les tests en jeu. Récolte est indépendant d'Atelier. Aucun code ni base de données tiers n'est redistribué. Récolte ne récolte, ne clique, ne déplace le personnage et ne déclenche aucune interaction à ta place.
