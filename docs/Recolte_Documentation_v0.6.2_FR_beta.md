# Récolte · Guide français 0.6.2 bêta

Par Chamalla. WoW Forever 1.60.1, interface 16001. Version du 28 décembre 2026.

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

![Neuf effets visuels de Récolte](https://github.com/zornheiliger-chama/Recolte/blob/main/assets/previews/Recolte_Effets_Visuels.png)

*Aperçu hors jeu composé à partir des textures et positions de l'add-on, avec des silhouettes illustratives de ressources. L'ancrage a été confirmé en jeu ; les graphismes restent ajustables selon tes préférences et réglages d'affichage.*


## Choix du son

Les trois boutons affichent **Son 1**, **Son 2** et **Son 3** : signal de carte, avertissement de raid et appel de préparation, dans cet ordre. Seuls les libellés changent ; les sons et les préférences enregistrées sont conservés.

## Installation et mise à jour

Installe **GatherMate2 ET GatherMate2_Data**, versions Forever, puis importe les plantes et minerais depuis la rubrique Importer de `/gathermate`. Installer le module Data seul ne réalise pas l'import. Les dépendances ne sont pas incluses.

- [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)
- [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)

Choisis le ZIP FR ou EN de la release, ferme WoW, remplace le dossier complet **Recolte**, y compris **Media**, dans `World of Warcraft/_forever_/Interface/AddOns/`, puis relance le jeu. Le chemin final est `AddOns/Recolte/Recolte.toc`. Les préférences sont conservées. Les éditions partagent le même dossier et la même variable sauvegardée ; installe une seule édition.

L'édition fixe la langue de l'interface, pas celle des noms fournis par GatherMate2. Le code source suit la langue du client automatiquement. Les ZIP nommés sont les archives installables ; les archives « Source code » de GitHub contiennent aussi le projet de développement.

## Correctif des options

La croix ferme désormais la fenêtre entière depuis les trois onglets. La fenêtre se rouvre normalement et conserve l'onglet sélectionné. Sur un petit écran, la réduction s'applique à l'ensemble du panneau, onglets et rapport compris. Fermer les options verrouille aussi un aperçu en déplacement, sans suspendre les alertes ni modifier le rapport.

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

**697 vérifications fonctionnelles passent** avec des widgets et API simulés en FR et EN ; une passe charge les itérateurs réels de GatherMate2 1.52.8. Les éditions distribuées sont aussi vérifiées sur un client de langue opposée. Le rendu natif et la justesse des estimations doivent encore être confirmés en jeu.
