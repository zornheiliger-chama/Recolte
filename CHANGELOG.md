# Récolte · Historique

## 0.6.2 bêta · 28 décembre 2026

- Nouvel onglet Effets visuels : neuf styles avec grille de sélection et grand aperçu animé.
- Halo, spirale, sceau, faisceau, balise, orbites, vortex, fontaine et ondes sur la ressource réellement ciblée, en vert ou doré.
- Intensité indépendante de 50 à 300 %, taille, opacité, vitesse et décalage vertical réglables. Textures originales haute définition et cœurs lumineux.
- Préparation explicite de la proximité et du repère natif en un bouton, sauvegarde des préférences et restauration transactionnelle. Ancrage confirmé en jeu.
- Noms de ressources harmonisés entre emplacement connu et cible d'interaction. Préférences et fonctions précédentes conservées.
- 1 014 contrôles fonctionnels en français et anglais ; 1 015 par édition installable avec vérification de la langue forcée.

### English

Nine selectable gathering effects, a large animated preview and independent 50–300% light intensity. Original HD textures, green herbs and amber ore, explicit native interaction setup with reversible preferences, and consistent canonical resource names. Existing banners, direction, filters, pauses, sortable session report and learned-recipe links are retained.


## 0.5.1 bêta · 24 décembre 2026

- Libellés des trois choix audio raccourcis en Son 1, Son 2 et Son 3 pour éviter le dépassement dans les boutons.
- Édition anglaise : Sound 1, Sound 2 et Sound 3. Sons associés, ordre et préférences conservés.
- 697 vérifications fonctionnelles et 698 par édition installable. Éditions FR / EN et guides actualisés.

### English

The sound selector uses Sound 1, Sound 2 and Sound 3 (Son 1/2/3 in French). Underlying sounds, order and saved choices remain unchanged. This is a label-only fix.

## 0.5.0 bêta · 24 décembre 2026

- Retrait complet de l'intégration Atelier, de la lecture de ses données et des colonnes de prix HDV / estimation financière.
- Recettes apprises lues directement dans la fenêtre native et mémorisées par personnage dans Récolte. Métier de fabrication principal ou secondaire, Fonte et liens via intermédiaire connu pris en compte.
- Liste native filtrée prise en charge sans modifier les filtres ; couverture partielle, chargement incomplet et recettes non prises en charge restent explicites.
- Lecture répartie en lots, contrôle du propriétaire et du métier, annulation lors d'une fermeture ou d'un changement de source, cache distinct pour chaque personnage.
- Rapport conservé avec trois colonnes triables : ressource, quantité et recettes liées. Compte des fabrications en sacs fondé sur les composants directs.
- Éditions FR / EN, documentation et deux plaquettes actualisées. Préférences et sessions sauvegardées conservées.
- 697 vérifications fonctionnelles et 698 par édition installable. Validation native en jeu encore nécessaire.

### English

Atelier integration, auction prices and financial estimates are removed. Récolte captures its own per-character learned recipes from the native profession window, including Smelting and known intermediates. Filtered lists remain partial without changing native filters. Bounded reads, ownership checks and cancellation protect the cache. The report retains resource, quantity and recipe-count sorting. Both editions, guides and promotional posters are updated.

## 0.4.6 bêta · 23 décembre 2026

- Tri cliquable sur les cinq colonnes du rapport : ressource, quantité, prix unitaire HDV, estimation brute et recettes liées.
- Sens croissant / décroissant au clic, flèche active et infobulles FR / EN. Premier clic alphabétique croissant ou numérique décroissant.
- Tri global avant pagination, montants numériques, inconnus en bas dans les deux sens et égalités stables.
- Tri conservé pendant les rafraîchissements et changements d'onglet ; retour à la première page lors d'un choix, sélection et détail des recettes conservés.
- 648 vérifications fonctionnelles et 649 par édition installable. Éditions FR et EN actualisées ; rendu natif à confirmer en jeu.

### English

All five report headers support ascending/descending sorting with an active arrow and localized tooltips. Sorting applies globally before pagination, compares raw numeric amounts and keeps unknown prices or recipe counts last in both directions. Ties are deterministic. Refreshes, tab changes and reopening options retain the chosen sort during the login session; changing sort resets the resource page while preserving selection and recipe details.

## 0.4.5 bêta · 23 décembre 2026

- Correction du niveau tronqué : largeur calculée sur le texte complet et la police du jeu, avec une marge et un minimum élargi.
- Niveau et plafond lisibles en entier, par exemple 239/300 et 300/300 ; rond et message ancrés après les chiffres.
- Disposition sur trois lignes conservée. Éditions FR et EN actualisées.
- Régression reproduite avec une police simulée plus large, puis corrigée : 616 vérifications fonctionnelles et 617 par édition installable. Rendu natif à confirmer en jeu.

### English

Fix truncated profession ranks by measuring the complete rendered rank/cap string with padding and a wider minimum. The dot and message follow the full number, including 239/300 and 300/300. The three-row layout is retained in both editions. A wider-font regression reproduced the issue before the fix; 616 functional checks and 617 per packaged edition pass.

## 0.4.4 bêta · 23 décembre 2026

- Application du rendu validé sur trois lignes alignées à gauche : nom, distance et présence, puis progression.
- Nom et distance plus larges ; niveau/plafond, rond et message entre parenthèses sous la distance, à l'écart de Suivante.
- Suppression du titre supplémentaire dans le bandeau ; origine de la cible conservée dans l'infobulle, présence réelle ou non vérifiée toujours explicite.
- Thèmes et commandes conservés, textes longs adaptés, éditions FR et EN actualisées.
- 610 vérifications fonctionnelles et 611 par édition installable. Rendu natif à confirmer en jeu.

### English

The approved three-row layout is applied: resource name, distance/presence, then rank/cap, coloured dot and parenthesized gain. Rows share a left edge; name and distance have more width, and progression stays clear of Next. The extra heading is removed; source details remain in the tooltip and presence status stays explicit. Themes and controls are retained in both editions.

## 0.4.3 bêta · 23 décembre 2026

- Indicateur de progression sur une ligne : niveau/plafond compact, tiret, rond coloré, tiret, message entre parenthèses.
- Ligne placée à droite du bandeau, alignée verticalement sur le centre du nom de la ressource, y compris les noms sur deux lignes.
- Rond HD affiché à 12 unités, messages longs réduits sans retour à la ligne, espace du nom ajusté ; infobulle toujours à droite.
- 610 vérifications fonctionnelles et 611 par édition installable. Éditions FR et EN actualisées.

### English

The unboxed skill indicator is now a single right-aligned row: compact rank/cap, dash, coloured dot, dash and parenthesized gain message. It follows the vertical centre of the resource name, including wrapped names. The smaller HD dot and adapted single-line text retain hover details on the right.

## 0.4.2 bêta · 23 décembre 2026

- Application du rendu validé : indicateur de compétence intégré au bandeau, sans fond ni bordure de bouton.
- Rond HD orange, jaune, vert ou gris, niveau centré dessous, message de gain à droite centré sur l'ensemble.
- Message gris « Pas d'évolution » en français ; plafonds et états indisponibles gardent leurs libellés, niveau inconnu indiqué ? / ?.
- Nouvelle texture StatusDot.tga avec source vectorielle, transparence et bords lissés, indépendante du thème.
- Détails de compétence toujours accessibles au survol dans l'infobulle à droite ; largeur réservée au nom ajustée et messages longs adaptés.
- 610 vérifications fonctionnelles et 611 par édition installable. Éditions FR et EN actualisées.

### English

The approved unboxed skill indicator is integrated into the banner: a coloured HD dot, rank/cap centered underneath and gain text to the right, centered between them. The four dot colours cover progression and neutral states; explicit capped, blocked, unlearned and unknown messages remain. A new antialiased transparent texture is included. Hover details remain on the right, long messages adapt and the resource name retains reserved space.

## 0.4.1 bêta · 23 décembre 2026

- Correction de la croix des options : elle masque la fenêtre complète, depuis Général comme depuis Rapport de session.
- Référence stable de la fenêtre pour les callbacks, indépendamment du panneau Général utilisé lors de la construction des réglages.
- Correction associée de la mise à l'échelle sur petits écrans : toute la fenêtre est réduite ensemble.
- Test reproduisant l'échec de fermeture avant correction ; vérification des deux onglets, de la réouverture, de l'échelle et du verrouillage de l'aperçu lors de la fermeture.
- 610 vérifications fonctionnelles et 611 par édition installable. Éditions FR et EN actualisées.

### English

The options close button now hides the entire window from both tabs. Window callbacks retain a stable root reference rather than the reassigned General-panel variable. Small-screen scaling applies to the whole window. Regression coverage reproduces the original failure and checks both tabs, reopening, scaling and movable-preview cleanup.

## 0.4.0 bêta · 23 décembre 2026

- Onglets Général et Rapport de session dans le panneau, avec conservation des réglages existants et raccourci `/recolte session`.
- Comptage des objets réellement reçus après minage / herboristerie, corrélé aux sources du butin. Agrégation par objet et catégorie, bonus inclus ; protection contre les doublons, butins non ramassés et sources étrangères.
- Rapport par personnage, conservé au rechargement et renouvelé à la connexion ; pause/reprise indépendante des alertes et nouvelle session avec confirmation.
- Prix unitaires enregistrés, estimations brutes et couverture explicite des prix inconnus via le marché Atelier de la région / royaume / faction courants, en lecture seule.
- Recettes apprises synchronisées du personnage et des métiers encore actifs, avec liens directs et intermédiaires appris ; quantités couvertes par les composants directs en sacs, détails et limites visibles.
- Tableaux paginés, icônes, source et âge des prix en survol, gestion des objets non encore chargés et traductions FR / EN.
- 597 vérifications fonctionnelles et 598 par édition installable. Le comportement natif des récoltes reste à valider en jeu.

### English

General and Session report tabs retain the existing settings. Actual harvested loot is aggregated per item/category with bonus drops, per-character sessions, reload persistence, login reset and independent pause/resume. Optional read-only Atelier integration supplies the current market's recorded prices and this character's learned recipes, including known intermediates. Tables show quantities, gross estimates, price coverage and bag-component craft counts with explicit limitations. French and English editions are updated.

## 0.3.2 bêta · 23 décembre 2026

- Infobulle du gain explicitement à droite de son encart, avec une marge de 12 unités ; les commandes fermer et masquer restent dégagées.
- Encart de gain élargi de 126 à 152 unités et porté à 40 de haut ; lignes de texte de 120 unités avec des marges intérieures accrues.
- Suivante élargi de 104 à 128 unités et porté à 32 de haut ; infobulle toujours sous le bouton.
- Hauteur du bandeau ajustée à 136 pour conserver l'espacement ; largeurs du nom et de la distance calculées depuis celles des contrôles.
- 522 vérifications fonctionnelles et 523 par édition installable. Éditions FR et EN actualisées.

### English

The skill-gain tooltip opens to the right of its badge with a 12-unit gap, leaving close and pause unobscured. Gain and Next controls are wider and have more internal text padding. Banner height is adjusted to retain their spacing; resource name and distance widths follow the control sizes. Next's tooltip remains below its button. French and English editions are updated.

## 0.3.1 bêta · 23 décembre 2026

- Option « Ressources permettant de progresser », désactivée initialement : alertes et Suivante limités aux ressources orange, jaunes ou vertes ; gris, plafonds, inaccessibles, métiers absents et gains inconnus exclus.
- Filtre commun aux emplacements connus et aux confirmations natives, sans son ni consommation des ressources masquées. Les repères de GatherMate2 restent inchangés.
- Fermeture immédiate d'une cible devenue grise ou plafonnée, y compris pendant son maintien ; retour possible après apprentissage ou désactivation du filtre. Aperçu fictif toujours disponible.
- Infobulle de Suivante explicitement sous le bouton ; hauteur du bandeau de 112 à 128, marge accrue autour de Suivante et ligne de distance remontée.
- 522 vérifications fonctionnelles et 523 par édition installable. Éditions FR et EN actualisées.

### English

An optional progression-only filter limits alerts and Next to orange/yellow/green resources, including native confirmations. It is off by default; gray, capped, inaccessible, unlearned and unknown-gain resources are excluded. Targets that become ineligible close immediately without being manually dismissed. Training or disabling the filter permits them again. Fictional previews remain available. Next's tooltip is below its button, the banner is slightly taller with more button spacing, and its distance line is raised. French and English editions are updated.

## 0.3.0 bêta · 23 décembre 2026

- Compétences du personnage lues par identifiants de métiers, avec niveau de base, plafond et bonus d'accès.
- Priorité de progression orange, jaune, vert, gris ; confirmation réelle, qualité du matériau et distance servent ensuite à départager.
- La progression prime également entre un emplacement connu et une ressource confirmée à courte portée.
- Encart de gain estimé dans le bandeau : +1 possible, aucun gain, plafond atteint, trop difficile, métier non appris ou données inconnues ; infobulle détaillée.
- Niveaux actualisés après les changements de compétence ; lectures mises en cache et événements regroupés.
- Aperçu et Suivante permettant d'essayer quatre couleurs fictives sans modifier les niveaux réels.
- Arbitrage des sources avant affichage : une seule nouvelle alerte sonore par contrôle ; les cibles interrompues restent disponibles.
- 479 vérifications fonctionnelles et 480 par édition installable. Éditions FR et EN actualisées.

### English

Character Mining and Herbalism ranks now drive orange/yellow/green/gray priority. A coloured skill-gain badge shows estimates and explicit capped, blocked, unlearned or unknown states. Progression outranks source confidence; live confirmation, material quality and distance break equal-progression ties. Skills refresh after changes, previews cycle fictional colour examples, and candidate arbitration emits one new alert per scan. French and English editions are updated.

## 0.2.4 bêta · 22 décembre 2026

- Priorité par qualité du matériau principal avant la distance, pour les plantes, minerais et Suivante.
- Qualités du client, chargement asynchrone, cache et secours pour les matériaux verts classiques ; aucune priorité déduite des prix ou du butin secondaire.
- Un point connu de meilleure qualité peut remplacer une route de moindre qualité ; la route interrompue reste disponible. Les confirmations réelles gardent la priorité.
- Nouveau bandeau doré, fonds et emblèmes de faction, nom coloré selon la qualité, flèche pleine et médaillon : dix textures HD transparentes avec filtrage, remplaçant les segments de lignes.
- Suspension automatique en taxi et autres états de vol identifiables, reprise à l'atterrissage, sans modification du pistage ni de l'activation choisie.
- Nouveau réglage d'autorisation des alertes en vol, décoché initialement.
- 410 vérifications fonctionnelles et 411 par édition installable. Éditions FR et EN actualisées.

### English

Primary resource quality now precedes distance, including Next. Higher-quality known locations can interrupt lower-quality routes, while confirmed live resources retain priority. The approved gold/faction banner and filled compass arrow use ten high-resolution transparent textures. Taxi and other detectable flying states automatically pause resource scans and alerts, with monitoring resuming on landing. French and English editions and documentation are updated.

## 0.2.3 bêta · 22 décembre 2026

- Bouton Suivante dans le bandeau : ignore la cible courante pour cette approche et sélectionne un autre point depuis un contrôle immédiat.
- Aucun retour immédiat aux points passés ; si aucun autre point n'est admissible, fermeture et retour dans le chat. Les filtres et pauses restent respectés.
- Médaillon de direction graphique séparé, centré sous le bandeau, suivant sa position, son échelle, sa visibilité et le thème.
- Bandeau Alliance bleu, Horde rouge, emblèmes correspondants et thème Sobre, appliqués aussi aux boutons et à la direction.
- Confirmations réelles : nom plus grand, taille augmentée de 12 %, pulsation d'opacité douce sur 1,8 seconde, sans répétition du son.
- Éditions FR et EN et guides actualisés. 351 vérifications fonctionnelles et 352 par édition distribuée.

### English

Next skips the current target and selects another eligible location from a fresh scan, while preserving filters and pauses. A separate compass medallion is centred below the banner. Alliance/Horde/Sober skins apply throughout the alert. Real short-range confirmations are larger and gently pulse without repeating their sound. French and English packages and guides are updated.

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
