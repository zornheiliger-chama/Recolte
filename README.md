# Récolte · Alertes

**WoW Forever 1.60.1 · Interface 16001 · Par Chamalla · Version 0.2.4 bêta**

[English documentation](README.en.md)

Récolte affiche un bandeau haut avec nom, icône, son et flèche de direction pour les métiers de récolte.

**Prérequis : installer [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) ET [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), versions Forever, puis importer les données de plantes et minerais dans `/gathermate`. Installer la DB ne réalise pas l'import. Ces dépendances ne sont pas incluses.**

## Télécharger

| Édition | Add-on installable | Guide |
| --- | --- | --- |
| Française | [ZIP FR](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.2.4-beta/Recolte_v0.2.4_FR_beta.zip) | [Guide FR](docs/Recolte_Documentation_v0.2.4_FR_beta.md) |
| Anglaise | [ZIP EN](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.2.4-beta/Recolte_v0.2.4_EN_beta.zip) | [English guide](docs/Recolte_Documentation_v0.2.4_EN_beta.md) |

[Version et fichiers](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.2.4-beta). Choisis une seule édition : elles utilisent le même dossier **Recolte** et les mêmes préférences. L'édition fixe la langue de l'interface ; les noms de ressources fournis par GatherMate2 suivent sa langue.

## Nouveautés

- **Qualité avant distance** : plantes et minerais verts avant les blancs ; à qualité égale, le plus proche. Lotus noir passe donc avant Feuillerêve. Suivante respecte cet ordre.
- Un point connu de meilleure qualité peut remplacer une route moins importante déjà suivie. Une confirmation réelle à courte portée reste prioritaire.
- **Rendu graphique validé** : bandeau doré et fond de faction, nom coloré selon la qualité, flèche pleine et médaillon en textures haute définition, avec transparence et filtrage.
- **Pause automatique en vol** : pas d'alertes ni de scans de ressources pendant un taxi ou un état de vol identifiable ; reprise à l'atterrissage.

- Bouton **Suivante** sur le bandeau pour passer immédiatement un point dont le repère n'apparaît pas sur ta mini-carte. La cible passée reste traitée pour cette approche ; sans alternative, le bandeau se ferme et le chat l'indique.
- **Médaillon de direction centré sous le bandeau**, avec anneau épuré et aiguille pleine. Il suit son échelle et sa visibilité.
- Thèmes **Alliance / Horde / Sobre** appliqués au bandeau, aux boutons et à la direction, avec fond de faction et emblème.
- **Confirmation à courte portée plus grande**, avec pulsation douce sur 1,8 seconde, sans répétition du son. Les prédictions restent fixes.

- À environ **10 mètres**, le point est considéré comme atteint : le bandeau disparaît et une autre cible proche peut prendre le relais dès le prochain contrôle, même avant la durée minimale.
- La sélection utilise les positions du contrôle courant. Un point disparu du rayon ou filtré ne reste pas dans une file d'attente.
- Un point atteint reste ignoré jusqu'à un éloignement au-delà de **18 mètres** et l'expiration du délai de répétition.
- Les autres changements de prédiction de qualité égale ou inférieure respectent la durée minimale. Une détection réelle reste prioritaire.
- Panneau de commande accessible par **clic droit sur la mini-carte** ou `/recolte`.

## Panneau de commande

| Paramètre | Choix |
| --- | --- |
| Skin du bandeau | Sobre, Alliance, Horde |
| Rayon des emplacements connus | Curseur de 20 à 200 m, initialement 80 m |
| Durée minimale du bandeau | Curseur de 2 à 60 s, initialement 6 s, sauf arrivée ou détection réelle prioritaire |
| Maintien de la cible proche | Oui / non, activé initialement, jusqu'à l'arrivée ou la perte de proximité |
| Taille du bandeau | Curseur de 60 à 160 %, initialement 100 % |
| Plantes et minerais | Activables séparément |
| Alertes en combat, en instance et en vol | Activables séparément, suspendues initialement |

Sons, flèche, icône, filtres GatherMate2, liaison au pistage, délai de répétition et position restent réglables. La qualité est celle du matériau principal, sans prix AH ni bonus rare hypothétique ; les ressources non cataloguées gardent une priorité neutre.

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

**410 vérifications fonctionnelles** passent en FR et EN avec les API et widgets simulés, dont une passe avec les itérateurs réels de GatherMate2 1.52.8. Les éditions distribuées sont aussi vérifiées sur un client de langue opposée. Voir [VALIDATION.md](VALIDATION.md).

```sh
lua tests/run.lua
python3 scripts/build_release.py
```

Le [guide complet](docs/Recolte_Documentation_v0.2.4_FR_beta.md) décrit les limites et les tests en jeu. Récolte est indépendant d'Atelier. Aucun code ni base de données tiers n'est redistribué. Récolte ne récolte, ne clique, ne déplace le personnage et ne déclenche aucune interaction à ta place.
