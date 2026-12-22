# Récolte · Guide français 0.2.4 bêta

Par Chamalla. WoW Forever 1.60.1, interface 16001.

## Nouveautés de la version 0.2.4

- **Priorité par qualité du matériau principal** : qualité supérieure avant qualité inférieure, puis distance la plus courte et identité stable en cas d'égalité. Ainsi, Lotus noir passe avant Feuillerêve, et les minerais verts passent avant les blancs. Le bouton **Suivante** respecte le même ordre.
- Un point connu de qualité supérieure peut remplacer un point moins important déjà suivi, même avant sa durée minimale, en respectant l'espacement des alertes automatiques. La cible interrompue reste disponible pour la suite. Une ressource réellement confirmée à courte portée reste prioritaire sur les positions seulement connues.
- La qualité provient de l'objet récolté principal, via les données du client. Une table de secours couvre les matériaux verts classiques pendant le chargement. Les points non reconnus gardent une priorité neutre. Ce classement ne repose ni sur les prix de l'hôtel des ventes ni sur un éventuel butin rare secondaire.
- Le **bandeau et la flèche reprennent le rendu graphique validé** : encadrement doré biseauté, fond bleu / rouge / sombre, emblème de faction, nom coloré selon la qualité, médaillon séparé et aiguille pleine. Les textures haute définition avec transparence et filtrage remplacent l'ancien assemblage de petites lignes. La direction reste relative au personnage ; les quatre repères ne prétendent pas indiquer un nord absolu.
- **Suspension automatique en vol**, activée initialement : taxi et autres états de vol que le client permet d'identifier. Le bandeau disparaît et les scans de ressources s'arrêtent. La surveillance reprend à l'atterrissage, sans modifier l'activation choisie ni le pistage natif.
- Le panneau propose **Activer les alertes en vol**, décoché initialement. Les boutons Suivante, croix et œil, les confirmations agrandies et leur pulsation douce sont conservés.

## Dépendances obligatoires et installation

Installe **GatherMate2 et GatherMate2_Data**, dans leurs versions Forever, puis importe les plantes et minerais depuis `/gathermate`, rubrique Importer. **Installer la DB seule ne réalise pas l'import.** Références locales inspectées : GatherMate2 1.52.8, HereBeDragons révision 35, Data v43.0. Aucun de ces modules n'est inclus dans Récolte.

- [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)
- [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)

Ferme le jeu, décompresse le ZIP FR puis copie uniquement le dossier **Recolte** dans `World of Warcraft/_forever_/Interface/AddOns/`. Le chemin final doit être `AddOns/Recolte/Recolte.toc`. Remplace l'ancien dossier lors d'une mise à jour. Relance le jeu, active les dépendances et Récolte, puis ouvre `/recolte` et clique **Tester l'alerte**.

Une seule édition doit être installée. Les ZIP FR et EN utilisent le même nom de dossier et la même variable sauvegardée `RecolteDB`, donc les préférences sont conservées lors du changement de langue. Le ZIP FR impose l'interface française ; le ZIP EN impose l'interface anglaise. Les noms issus du catalogue GatherMate2 restent dans sa langue. Le code source suit automatiquement la langue du client.

## Arrivée et changement de cible

Le moteur contrôle les emplacements du rayon choisi toutes les 0,10 seconde demandées. Il annonce le point admissible de meilleure qualité qui n'a pas déjà été traité, puis utilise la distance pour départager les points de même qualité. Les autres restent disponibles pour un prochain changement de cible et sont réévalués depuis la position courante, sans file de messages mémorisée.

À une distance horizontale de **10 mètres ou moins**, l'emplacement est considéré comme atteint, même si sa ressource réelle est absente. Le bandeau correspondant disparaît et une autre cible admissible peut prendre le relais au même contrôle. L'intervalle de 0,35 seconde entre alertes de positions connues reste respecté. **L'arrivée prend priorité sur la durée minimale**, y compris si elle est réglée à 60 secondes.

Un point déjà sous le personnage n'est pas annoncé. Un point atteint reste ignoré tant qu'on reste à moins de 18 mètres. Pour pouvoir l'annoncer de nouveau, il faut s'en éloigner au-delà de 18 mètres et avoir laissé expirer son délai de répétition. Cette marge évite les réapparitions dues aux petites variations de position.

Avec **Maintenir la cible proche** activé, la cible reste affichée après la durée minimale jusqu'à l'arrivée ou la perte de proximité. Un emplacement connu est maintenu dans le rayon d'alerte avec une marge de 12 mètres. Une interruption de 1,5 seconde est tolérée. Sans maintien, le bandeau expire à la durée minimale et le prochain point admissible encore présent peut être annoncé. Une autre prédiction de qualité égale ou inférieure ne remplace pas le bandeau avant cette durée, sauf arrivée. Un point connu de meilleure qualité peut prendre le relais auparavant. Une nouvelle ressource réellement détectée par l'interaction native conserve la priorité.

Pour une cible réelle, l'arrivée à 10 mètres exige une identité et une position effectivement accessibles. Si sa position est inaccessible, aucune proximité exacte n'est déduite d'un autre point GatherMate2 : le maintien cesse à la perte de la cible d'interaction ou par fermeture manuelle. L'option de flèche peut être coupée sans désactiver le calcul d'arrivée lorsqu'une position est disponible.

## Panneau de commande

**Clic droit sur le bouton de mini-carte**, clic droit sur l'œil ou `/recolte` ouvre le panneau.

| Paramètre | Initialement | Plage ou choix |
| --- | --- | --- |
| Skin | Sobre | Sobre, Alliance, Horde |
| Rayon des emplacements connus | 80 m | Curseur de 20 à 200 m |
| Durée minimale du bandeau | 6 s | Curseur de 2 à 60 s ; arrivée et nouvelle détection réelle prioritaires |
| Maintenir la cible proche | Oui | Oui / non |
| Taille du bandeau | 100 % | Curseur de 60 à 160 % |
| Plantes | Activées | Indépendant des minerais |
| Minerais | Activés | Indépendant des plantes |
| Activer les alertes en combat | Décoché | Coché : alertes autorisées en combat |
| Activer les alertes en instance | Décoché | Coché : alertes autorisées en instance |
| Activer les alertes en vol | Décoché | Coché : alertes autorisées en taxi et en vol détectable |
| Délai pour un même emplacement | 180 s | 30 à 600 s |
| Son | Signal de carte | Carte, raid, préparation ; désactivable |
| Icône et flèche | Activées | Masquables séparément |
| Détection réelle de proximité | Activée dans Récolte | Interaction native à configurer explicitement si nécessaire |
| Pistage natif et filtres GatherMate2 | Respectés | Désactivables |
| Liaison au pistage | Activée | Désactivable |

Les réglages s'appliquent immédiatement. Désactiver une catégorie ferme son alerte en cours. Les thèmes sont des palettes visuelles et ne changent aucune affiliation du personnage. **Tester l'alerte** présente un exemple fictif avec flèche. **Déplacer l'alerte** permet de glisser le bandeau ; verrouiller ou fermer le panneau termine le déplacement. **Recentrer l'alerte** place son centre à environ 16 % de la hauteur depuis le haut.

Les préférences des anciennes versions sont conservées. Seule l'ancienne valeur par défaut de quatre secondes passe à six secondes ; une autre valeur personnalisée reste inchangée.

## Boutons et pistage

| Action | Résultat |
| --- | --- |
| Mini-carte ou œil, clic gauche | Activer / suspendre Récolte |
| Mini-carte ou œil, clic droit | Ouvrir / fermer le panneau |
| Mini-carte, glisser | Déplacer le bouton autour de la mini-carte |
| Suivante, dans le bandeau | Passer à un autre point proche admissible |
| Croix du bandeau | Fermer cette notification sans suspendre Récolte |

La croix empêche la réouverture immédiate de cette cible. Les autres restent surveillées. L'œil garde des commandes compactes accessibles après une suspension ; si une cible encore admissible est suivie à la reprise, son bandeau peut être rétabli silencieusement. La croix peut aussi fermer ces commandes compactes sans changer l'activation.

La liaison au pistage agit uniquement lors d'un clic explicite d'activation/suspension. Elle respecte les catégories autorisées, préserve les autres suivis et reprend le dernier pistage de récolte disponible. Elle ne fait pas alterner automatiquement plantes et minerais. Les changements natifs de Pistage sont pris en compte immédiatement. Les changements impossibles en combat ne sont pas différés.

Le bouton affiche ON lorsque la surveillance est active, OFF après suspension volontaire et ... lorsqu'elle attend des données ou est suspendue automatiquement. Son infobulle précise la situation.

## Sources de détection et limites

**EMPLACEMENT CONNU À PROXIMITÉ** : position importée ou enregistrée dans GatherMate2. Présence actuelle non vérifiée. Le rayon configurable s'applique à ces positions.

**RESSOURCE DÉTECTÉE À PROXIMITÉ** : cible native `softinteract` identifiable comme objet de récolte par son curseur ou son nom. Les PNJ, coffres et objets non identifiables sont exclus. Un nom inaccessible est remplacé par une catégorie générique. Ce mode expérimental n'est pas un balayage de toutes les ressources autour du joueur.

**Récolte ne lit pas les points jaunes natifs de la mini-carte** et ne reçoit pas leur apparition ou disparition. Le contrôle à 0,10 seconde n'est pas une garantie de délai de détection d'une ressource apparue. La fréquence réelle dépend aussi du client, du terrain et de la fenêtre active.

La flèche suit l'orientation du personnage, indépendamment d'une rotation de caméra. Elle indique l'emplacement enregistré ou une position réelle exploitable. Elle ne calcule aucun chemin, obstacle, grotte ou étage. Les distances sont horizontales et converties de yards en mètres. Aux frontières de zone, les points de la carte voisine peuvent n'apparaître qu'après le changement de carte.

## Configurer l'interaction de proximité

Laisse **Détecter les ressources proches réelles** coché et clique **Activer la proximité**, hors combat. Le bouton règle explicitement `SoftTargetInteract=3`, `SoftTargetInteractOnlyInRange=0` et `SoftTargetInteractRange=40`. Cette portée demandée au jeu est en yards, inférieure à celle de la mini-carte, et n'est pas garantie par le terrain ou le client. Des indications natives d'interaction peuvent aussi devenir visibles.

Les anciennes valeurs sont sauvegardées. **Rétablir l'interaction** restaure uniquement celles qui sont restées identiques aux valeurs appliquées par Récolte ; les modifications ultérieures du joueur ou d'un autre add-on sont préservées. Décocher la proximité ou suspendre Récolte ne restaure pas automatiquement ces préférences : utilise le bouton. Le scanner ne change jamais les préférences d'interaction.

## Commandes

| Commande | Fonction |
| --- | --- |
| `/recolte`, `/rcl` | Panneau de commande |
| `/recolte test` | Aperçu fictif |
| `/recolte move` | Déplacer / verrouiller le bandeau |
| `/recolte on`, `/recolte off` | Activer / suspendre |
| `/recolte interact`, `/recolte proximite` | Configurer / rétablir l'interaction |
| `/recolte diag` | Version, état, intervalle et diagnostic |

## Vérification en jeu

1. Ouvre le panneau par la mini-carte, teste Alliance / Horde, les limites des trois curseurs et les catégories.
2. Approche un point connu, puis tourne le personnage pour vérifier la flèche.
3. Passe sous 10 m avec une autre ressource connue proche : le bandeau doit changer de cible. Sans autre point, il doit disparaître.
4. Reste sur place et varie légèrement autour de 10 m : le point atteint ne doit pas revenir. Éloigne-toi au-delà de 18 m puis reviens après le délai.
5. Désactive le maintien et vérifie la durée minimale de 2 s puis de 60 s. Une arrivée continue à la raccourcir.
6. Teste les alertes en combat et en instance, puis la croix, l'œil et la liaison au pistage.
7. Clique **Suivante** avant la fin de la durée : un autre point doit apparaître immédiatement, ou le bandeau doit se fermer avec un retour dans le chat.
8. Vérifie le médaillon sous le bandeau, puis les couleurs et emblèmes des thèmes.
9. Avec deux points de qualités différentes dans le rayon, vérifie que le vert passe avant le blanc, puis que Suivante revient au suivant admissible.
10. Prends un taxi : l'état doit indiquer **Suspendu pendant le vol**, sans alerte. À l'arrivée, la surveillance doit reprendre.
11. Essaie la proximité native sans récolter : une confirmation doit être plus grande et pulser doucement, sans répétition du son. Si elle ne répond pas, conserve `/recolte diag`.

**410 vérifications fonctionnelles passent** avec des widgets et API simulés en FR et EN. Une passe charge les itérateurs réels de GatherMate2 1.52.8. Les ZIP sont aussi testés avec un client de langue opposée. La portée native, le rendu, les sons et les interactions avec les autres add-ons restent à vérifier en jeu. Récolte n'automatise aucune récolte ni action du personnage.
