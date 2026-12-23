# Récolte · Alertes

**WoW Forever 1.60.1 · Interface 16001 · Par Chamalla · Version 0.3.2 bêta**

[English documentation](README.en.md)

Récolte affiche un bandeau haut avec nom, icône, son et flèche de direction pour les métiers de récolte.

**Prérequis : installer [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) ET [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), versions Forever, puis importer les données de plantes et minerais dans `/gathermate`. Installer la DB ne réalise pas l'import. Ces dépendances ne sont pas incluses.**

## Télécharger

| Édition | Add-on installable | Guide |
| --- | --- | --- |
| Française | [ZIP FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.3.2-beta/Recolte_v0.3.2_FR_beta.zip) | [Guide FR](docs/Recolte_Documentation_v0.3.2_FR_beta.md) |
| Anglaise | [ZIP EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.3.2-beta/Recolte_v0.3.2_EN_beta.zip) | [English guide](docs/Recolte_Documentation_v0.3.2_EN_beta.md) |

[Version et fichiers](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.3.2-beta). Choisis une seule édition : elles utilisent le même dossier **Recolte** et les mêmes préférences. L'édition fixe la langue de l'interface ; les noms de ressources fournis par GatherMate2 suivent sa langue.

## Nouveautés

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

**522 vérifications fonctionnelles** passent en FR et EN avec les API et widgets simulés, dont une passe avec les itérateurs réels de GatherMate2 1.52.8. Les éditions distribuées sont aussi vérifiées sur un client de langue opposée. Voir [VALIDATION.md](VALIDATION.md).

```sh
lua tests/run.lua
python3 scripts/build_release.py
```

Le [guide complet](docs/Recolte_Documentation_v0.3.2_FR_beta.md) décrit les limites et les tests en jeu. Récolte est indépendant d'Atelier. Aucun code ni base de données tiers n'est redistribué. Récolte ne récolte, ne clique, ne déplace le personnage et ne déclenche aucune interaction à ta place.
