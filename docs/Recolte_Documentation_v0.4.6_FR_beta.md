# Récolte · Guide français 0.4.6 bêta

Par Chamalla. WoW Forever 1.60.1, interface 16001. Version du 23 décembre 2026.

## Installation et mise à jour

Installe **GatherMate2 ET GatherMate2_Data**, versions Forever, puis importe les plantes et minerais depuis la rubrique Importer de `/gathermate`. Installer le module Data seul ne réalise pas l'import. Les dépendances ne sont pas incluses.

- [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)
- [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)

Choisis le ZIP FR ou EN de la release, ferme WoW, remplace le dossier complet **Recolte**, y compris **Media**, dans `World of Warcraft/_forever_/Interface/AddOns/`, puis relance le jeu. Le chemin final est `AddOns/Recolte/Recolte.toc`. Les préférences sont conservées. Les éditions partagent le même dossier et la même variable sauvegardée ; installe une seule édition.

L'édition fixe la langue de l'interface, pas celle des noms fournis par GatherMate2. Le code source suit la langue du client automatiquement. Les ZIP nommés sont les archives installables ; les archives « Source code » de GitHub contiennent aussi le projet de développement.

## Correctif des options

La croix ferme désormais la fenêtre entière depuis les deux onglets. La fenêtre se rouvre normalement et conserve l'onglet sélectionné. Sur un petit écran, la réduction s'applique à l'ensemble du panneau, onglets et rapport compris. Fermer les options verrouille aussi un aperçu en déplacement, sans suspendre les alertes ni modifier le rapport.

## Rapport de session

Le menu comporte deux onglets : **Général**, qui conserve tous les réglages, et **Rapport de session**. Accès direct : `/recolte session` ou `/recolte rapport`.

Le tableau regroupe chaque objet réellement ramassé en une seule ligne, avec son icône, sa catégorie **Minage / Herboristerie**, sa quantité cumulée, son prix unitaire HDV enregistré, sa valeur brute estimée et le nombre de recettes liées. Les bonus de récolte, par exemple pierres ou gemmes, sont inclus dans la catégorie de la récolte. La liste est paginée ; clique une ressource pour afficher ses recettes dans la partie basse.

La collecte corrèle une réussite de minage / herboristerie, les sources du butin et les messages de réception du personnage. Un simple emplacement détecté ou une fenêtre de butin ouverte ne suffit pas. Les objets des sacs avant la session, achats, échanges, créations et butins de monstres ne sont pas ajoutés. Une source ou un message inaccessible au client ne sont pas devinés. Cette corrélation doit être confirmée en jeu sur Forever, notamment en ramassage automatique et avec les sacs pleins.

La session commence automatiquement à la connexion. `/reload` conserve les quantités ; une nouvelle connexion démarre un nouveau rapport pour le personnage. Le suivi fonctionne indépendamment du bouton d'alertes et du filtre de progression : une ressource grise réellement récoltée est donc comptée. **Suspendre le suivi** arrête le comptage et son chronomètre ; **Reprendre** continue la session. **Nouvelle session**, puis confirmation dans les cinq secondes, remet seulement le rapport à zéro. Aucun inventaire n'est modifié. Les personnages disposent de rapports distincts ; aucun historique multi-session n'est créé.

### Tri des colonnes

Clique un en-tête du tableau pour trier toute la session, avant de répartir les ressources sur les pages. Un second clic sur le même en-tête inverse le sens ; la flèche montre le tri actif. Le premier clic sur **Ressource / catégorie** trie par nom croissant, sans retirer la catégorie sous le nom. Le premier clic sur **Qté**, **HDV unité**, **Estimation brute** ou **Recettes liées** place les valeurs les plus élevées en premier. Les nombres et montants sont comparés numériquement ; les égalités gardent un ordre stable.

Les prix et nombres de recettes **Inconnu** restent en bas dans les deux sens ; un zéro connu est distinct d'une information manquante. Sans Atelier, quantités et noms restent triables. Le tri revient à la première page, conserve la ressource sélectionnée et son détail de recettes, et reste actif pendant les mises à jour du rapport, les changements d'onglet et la réouverture des options. Il n'est pas sauvegardé après déconnexion. Avant tout choix, le regroupement initial par catégorie est conservé.

### Prix et recettes avec Atelier

**Atelier est facultatif pour le comptage**, et nécessaire pour enrichir ce rapport de prix et recettes. Active-le, ouvre chaque métier pour synchroniser les recettes apprises, puis utilise son scan HDV. Récolte lit `AtelierDB` de schéma 1, sans le modifier et sans lancer de recherche HDV ou de fabrication. La démo privée d'Atelier n'est pas utilisée.

Les prix proviennent du marché de la région, du royaume et de la faction courants : saisie manuelle de vente d'Atelier si présente, sinon plus bas prix unitaire exploitable de son relevé. Survole une ligne pour voir la source, l'ancienneté et l'indication de relevé partiel. Un prix manquant reste **Inconnu**, et est exclu du total valorisé. Le résumé précise la couverture, par exemple 4/6 types valorisés. La valeur est brute, indicative, hors commission, dépôt, évolution du marché et ventes réelles ; aucun bénéfice n'est promis.

Seules les recettes synchronisées du personnage courant, correspondant à ses métiers actuellement appris et non marquées incompatibles par Atelier, sont utilisées. Les composants peuvent être liés directement ou via une transformation apprise, par exemple minerai → barre → objet d'ingénierie. Les chaînes sont limitées en profondeur et en travail pour garder l'interface réactive ; une liste vide n'est pas une preuve d'absence de recette non synchronisée.

Pour chaque recette : nom, métier et nombre de fabrications couvertes par les composants déjà présents dans les sacs. Ce nombre utilise les composants directs, sans banque, et n'est pas cumulable entre les différentes recettes. **Via intermédiaire** signale une transformation à réaliser ; **Composants à compléter** signale des manquants directs. Le survol détaille les composants, la production minimale et le prix unitaire du produit si connu. Outils, ateliers, délais et conditions spéciales restent à vérifier. Les coûts et bénéfices de transformation ne sont pas calculés ici.

Les données visibles se rafraîchissent chaque seconde ; les liens de recettes sont relus au plus toutes les cinq secondes. Les noms d'objets se résolvent quand le client les charge.

## Gain de compétence et couleurs

Le niveau/plafond reste affiché en entier, par exemple **239/300** ou **300/300**, sans points de suspension. Sa largeur est calculée selon la police du jeu, avec une marge, et le rond ainsi que le message sont ancrés à sa suite. Le chiffre actuel et le plafond appris restent ceux du personnage.

Récolte lit les métiers du personnage par identifiants natifs : **Minage 186** et **Herboristerie 182**. Le niveau et son plafond sont actualisés après un changement de compétence. Il n'est pas nécessaire d'ouvrir la fenêtre des métiers.

Le bandeau présente trois lignes alignées à gauche : **nom de la ressource**, **distance et présence**, puis **progression du métier**. La troisième ligne, sans encadré, affiche le niveau/plafond (par exemple **220/240**), un tiret, un rond orange / jaune / vert / gris, un tiret et un message entre parenthèses, par exemple **(+1 possible)** ou **(Pas d'évolution)**. Elle reste à l'écart de Suivante. Les messages longs adaptent leur taille. Les plafonds, ressources inaccessibles et gains inconnus gardent un message explicite avec un rond gris ; un niveau indisponible affiche **?/?**. Le survol conserve les détails de compétence et l'origine de la cible dans l'infobulle à droite.

| Indication | Sens | Priorité de progression |
| --- | --- | --- |
| Orange, +1 possible | Gain de compétence estimé le plus favorable | 1 |
| Jaune, +1 possible | Gain encore possible | 2 |
| Vert, +1 possible | Gain encore possible, moins favorable | 3 |
| Gris, Pas d'évolution | Ressource devenue triviale | 4 |
| Plafond atteint | Pas de progression avec le plafond actuellement appris | Avec les ressources sans gain |
| Trop difficile | Niveau effectif insuffisant pour récolter | Après les ressources utilisables |
| Non appris | Métier absent du personnage | Après les ressources utilisables |
| Gain inconnu | Compétence ou seuil non disponible | Aucun gain positif supposé |

**La couleur du nom reste celle de la qualité de l'objet. La couleur du rond indique la progression du métier.** Une plante de qualité verte peut donc avoir un gain orange, jaune, vert ou gris selon ton niveau.

Il s'agit d'une **estimation**, pas d'une lecture du résultat futur du serveur. Aucun gain ni pourcentage n'est garanti. Le catalogue couvre les nœuds connus du monde d'origine. Les seuils de couleur utilisent le niveau requis, puis les écarts connus de 25, 50 et 100 points ; les nœuds de départ utilisent 1 / 25 / 50 / 100. Un seuil inconnu reste inconnu.

Le niveau effectif, bonus compris, détermine si la ressource paraît accessible. L'estimation de progression utilise le niveau de base. Si le plafond actuellement appris est atteint, Récolte indique ce blocage plutôt qu'un faux gain possible ; un apprentissage de rang supérieur met à jour cet état. Les règles propres au serveur et les ressources ajoutées à Forever peuvent demander des ajustements après test en jeu.

## Filtre de progression

Dans les réglages, **Ressources permettant de progresser** est désactivé initialement pour conserver le comportement précédent. Coche-le pour n'afficher et ne sonoriser que les ressources **orange, jaunes ou vertes** à ton niveau actuel. Suivante et les confirmations natives respectent aussi ce filtre. Les ressources grises, les plafonds atteints, les métiers non appris, les ressources inaccessibles et les gains inconnus sont exclus. Les repères et données de GatherMate2 ne sont pas modifiés.

L'activation retire immédiatement une cible devenue inadmissible. Un gain de compétence qui fait passer la cible au gris, ou l'atteinte du plafond appris, ferme aussi le bandeau sans attendre sa durée minimale. La cible n'est pas considérée comme ignorée manuellement : elle peut revenir après un apprentissage qui permet de progresser, ou si le filtre est désactivé. L'aperçu fictif conserve ses quatre couleurs, même avec le filtre actif.

## Ordre des cibles

Le moteur classe d'abord les cibles admissibles selon **orange → jaune → vert → gris**. À progression égale, il privilégie la confirmation réelle, puis la qualité du matériau principal, puis la distance et une identité stable.

Une cible orange peut prendre le relais sur une cible jaune ou verte déjà maintenue, même si cette dernière est confirmée à courte portée. La cible interrompue est différée, pas supprimée, et peut être proposée ensuite. Le bouton **Suivante** applique le même classement aux points restants. Les filtres, le rayon, les arrivées, les fermetures et les délais de répétition restent respectés.

Les candidats connus et réels sont comparés avant d'afficher le nouveau bandeau, ce qui évite de jouer deux sons dans un même contrôle. Une confirmation réelle conserve la priorité lorsque le potentiel de progression est égal. Le classement ne repose pas sur les prix de l'hôtel des ventes ni sur un hypothétique butin rare secondaire.

## Bandeau, flèche et commandes

Le bandeau conserve son cadre doré HD, les fonds Sobre / Alliance / Horde, l'icône de la ressource et le médaillon de direction en dessous. La flèche est relative au personnage, pas à une rotation indépendante de la caméra. Elle utilise une position enregistrée ou une position réelle exploitable ; elle ne calcule aucun chemin, obstacle, grotte ou étage.

Le bandeau mesure 136 unités de haut à taille de réglage égale. Le nom, la distance et la progression partagent le même départ à gauche, après l'icône. La ligne de progression conserve sa texture circulaire HD de 128 × 128, affichée à 12 × 12 unités. Son groupe de survol invisible mesure 230 × 24 unités avec l'icône, et s'élargit si l'icône est masquée. Suivante garde ses marges et son infobulle en dessous.

Le nom dispose de sa propre largeur, à l'écart des commandes fermer / masquer. Les noms longs sont réduits ou peuvent occuper deux lignes. Une confirmation réelle est plus grande et pulse doucement sur 1,8 seconde, sans répétition du son ni redémarrage de l'affichage. La deuxième ligne distingue présence non vérifiée, confirmation native et aperçu fictif ; le libellé de source détaillé est accessible dans l'infobulle.

| Action | Résultat |
| --- | --- |
| Mini-carte ou œil, clic gauche | Activer / suspendre Récolte |
| Mini-carte ou œil, clic droit | Ouvrir / fermer les réglages |
| Glisser le bouton de mini-carte | Modifier sa position |
| Suivante | Ignorer la cible courante pour cette approche et afficher la suivante admissible |
| Croix | Fermer cette notification sans suspendre l'add-on |
| `/recolte`, `/rcl` | Panneau de commande |
| `/recolte test` | Aperçu fictif ; Suivante alterne les quatre couleurs |
| `/recolte move` | Déplacer / verrouiller le bandeau |
| `/recolte on`, `/recolte off` | Activer / suspendre |
| `/recolte interact`, `/recolte proximite` | Configurer / rétablir l'interaction native |
| `/recolte diag` | Diagnostic |

## Arrivée, durée et pauses

À **10 m ou moins**, une position est considérée comme atteinte : son bandeau se ferme et une autre cible peut prendre le relais. Ce passage peut raccourcir la durée minimale. Un point atteint reste ignoré jusqu'à un éloignement au-delà de **18 m** et l'expiration du délai de répétition.

Avec le maintien activé, le bandeau reste au-delà de la durée minimale tant que la cible est suivie, sauf arrivée, fermeture ou cible plus prioritaire. Les positions connues utilisent le rayon plus une marge de 12 m et une grâce de 1,5 s. Sans maintien, le bandeau expire à la durée minimale. Les aperçus fictifs restent limités.

La surveillance est suspendue initialement en combat, en instance et en vol. Le vol couvre le taxi et les états de vol exposés par le client ; la surveillance reprend à l'atterrissage, sans changer l'activation choisie ou le pistage. Une suspension manuelle reste prioritaire.

## Réglages

| Paramètre | Valeur initiale et choix |
| --- | --- |
| Skin | Sobre ; Alliance ou Horde |
| Rayon des emplacements connus | 80 m ; curseur 20–200 m |
| Durée minimale | 6 s ; curseur 2–60 s, avec exceptions d'arrivée et de priorité |
| Maintien de la cible proche | Activé, désactivable |
| Taille | 100 % ; curseur 60–160 % |
| Plantes / minerais | Activables séparément |
| Ressources permettant de progresser | Désactivé ; cocher pour orange, jaune et vert uniquement |
| Alertes en combat / instance / vol | Suspendues initialement, autorisations séparées |
| Répétition du même point | 180 s ; 30–600 s |
| Icône / flèche / son | Activés, désactivables |
| Filtres GatherMate2 et suivi actif | Respectés, désactivables |
| Liaison au pistage | Activée, désactivable |

La liaison agit uniquement après une action explicite d'activation/suspension. Elle respecte les métiers autorisés, conserve les autres catégories de suivi et ne fait pas alterner les professions automatiquement. Les actions impossibles en combat ne sont pas différées.

## Sources de détection et limites

**EMPLACEMENT CONNU À PROXIMITÉ** : position importée ou enregistrée dans GatherMate2, sans confirmation de la présence actuelle. **RESSOURCE DÉTECTÉE À PROXIMITÉ** : cible native d'interaction identifiable comme objet de récolte. Le nom reste générique s'il n'est pas accessible ; les PNJ, coffres et objets non identifiables sont exclus.

Récolte ne lit pas les points jaunes natifs de la mini-carte. Le contrôle demandé toutes les 0,10 s ne garantit pas la détection d'une apparition dans ce délai. La proximité dépend du terrain, du client et de la cible d'interaction, avec une portée inférieure à la mini-carte.

**Activer la proximité**, hors combat, règle explicitement `SoftTargetInteract=3`, `SoftTargetInteractOnlyInRange=0`, `SoftTargetInteractRange=40`. Le bouton sauvegarde les anciennes valeurs. **Rétablir l'interaction** restaure uniquement les préférences restées inchangées depuis cette configuration. Suspendre Récolte ne les restaure pas automatiquement. Le scanner ne change jamais ces préférences.

## Vérification en jeu

1. Teste les quatre couleurs fictives avec `/recolte test`, puis Suivante.
2. Compare le niveau affiché à celui de tes métiers, y compris les bonus et le plafond appris.
3. Approche plusieurs ressources de difficultés différentes : orange doit passer avant jaune, vert et gris, même si le point est plus loin dans le rayon autorisé.
4. Gagne un point à une frontière de couleur et vérifie que l'indicateur se met à jour sans redémarrage du bandeau.
5. Active le filtre de progression : aucune ressource grise ou inconnue ne doit alerter, y compris via Suivante ou une confirmation native. Vérifie la fermeture lors du passage au gris et le retour possible après apprentissage ou désactivation du filtre.
6. Survole l'indicateur du gain : son infobulle doit être à droite et laisser fermer / masquer accessibles. Vérifie les trois lignes nom / distance et présence / progression, alignées à gauche, ainsi que les marges de Suivante, y compris les messages longs comme Plafond atteint.
7. Survole Suivante : son infobulle doit rester sous le bouton sans couvrir le statut coloré. Vérifie les espacements à différentes tailles et avec les trois thèmes.
8. Vérifie Suivante, les états trop difficile / plafond, les noms longs, les deux langues et les pauses en vol.

**648 vérifications fonctionnelles passent** avec des widgets et API simulés en FR et EN ; une passe charge les itérateurs réels de GatherMate2 1.52.8. Les éditions distribuées sont aussi vérifiées sur un client de langue opposée. Le rendu natif et la justesse des estimations doivent encore être confirmés en jeu.
