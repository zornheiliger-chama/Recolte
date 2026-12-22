# Récolte · Alertes

**Par Chamalla · version 0.2.1 bêta · WoW Forever 1.60.1 · interface 16001**

Récolte signale les plantes et minerais avec un bandeau, une icône, un son et une flèche lorsque la position est exploitable. L'add-on reste entièrement dans WoW.

## Nouveautés de la version 0.2.1

- **6 secondes minimum** par défaut, au lieu de 4 secondes. Le réglage est disponible de 2 à 60 secondes.
- Option **Maintenir tant que la cible est proche**, activée initialement, pour garder le temps de suivre la flèche.
- **Croix de fermeture** : ferme l'alerte actuelle sans suspendre Récolte.
- **Bouton œil** : même activation/suspension et même liaison au pistage que le bouton de mini-carte ; clic droit pour les réglages.
- Les commandes restent accessibles après une pause effectuée avec l'œil pour pouvoir réactiver Récolte sans retourner à la mini-carte.

## Fonctions conservées depuis la version 0.2.0

- Contrôle toutes les **0,10 seconde**, au lieu de 0,75 seconde, sous réserve du rythme de rafraîchissement du client.
- Suppression de la file qui pouvait attendre la fin d'un bandeau de quatre secondes avant de signaler un nouvel emplacement.
- Regroupement des emplacements connus qui arrivent simultanément : le plus proche est annoncé, les autres ne forment pas une file de messages tardifs.
- Bandeau remonté : son centre est à environ **16 % de la hauteur depuis le haut**. Les anciennes positions basses sont remontées une seule fois lors de la mise à jour.
- **Flèche de direction** orientée par rapport au personnage, mise à jour pendant l'affichage et le maintien du bandeau.
- Mode expérimental de détection d'une **ressource réelle à courte portée**, via la cible d'interaction du jeu, avec priorité sur les prédictions GatherMate2.

## Deux sources d'alerte distinctes

| Message | Source | Ce que cela signifie |
| --- | --- | --- |
| **Emplacement connu à proximité** | Positions importées ou enregistrées dans GatherMate2 | Une plante ou un minerai a déjà été observé à cette position. Sa présence actuelle n'est pas vérifiée. |
| **Ressource détectée à proximité** | Cible d'interaction native, reconnue comme plante ou minerai | Le jeu expose actuellement un objet de récolte proche. Le nom est affiché s'il est accessible, sinon une catégorie générique est utilisée. |

**Cette version ne lit pas les points jaunes natifs de la mini-carte.** Elle ne reçoit pas leur apparition ni leur disparition. Une ressource qui apparaît sur la mini-carte ne provoquera donc pas nécessairement une nouvelle alerte de position connue. Un add-on ne peut pas lire les pixels de l'écran. Les anciennes méthodes de lecture d'infobulle de mini-carte ont également été bloquées sur Forever.

La détection réelle repose sur `PLAYER_SOFT_INTERACT_CHANGED` et sur des informations de la cible d'interaction que le jeu rend accessibles : objet du monde, type de curseur de récolte et nom éventuel. Elle ignore les PNJ, coffres et objets dont le type de récolte n'est pas identifiable. Aucune valeur restreinte n'est exploitée et aucun nom n'est déduit arbitrairement de la position GatherMate2 la plus proche.

La portée de cette interaction est inférieure à celle de la mini-carte. Elle dépend du terrain, de l'angle, des réglages et de la cible que le jeu sélectionne. Ce n'est pas un balayage de toutes les ressources autour du personnage. **Le fonctionnement réel de ce nouveau mode doit encore être confirmé en jeu.**

## Installation ou mise à jour

1. Conserve [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) et [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), dans leurs versions Forever. Le code de référence inspecté est GatherMate2 **1.52.8**, HereBeDragons révision **35** et la base **v43.0**.
2. Ferme le jeu, décompresse `Recolte_v0.2.1_beta.zip` et copie le dossier **Recolte** dans `World of Warcraft/_forever_/Interface/AddOns/`, en remplaçant l'ancien dossier.
3. Vérifie le chemin final : `.../AddOns/Recolte/Recolte.toc`.
4. Relance le jeu et active Récolte et GatherMate2 dans la liste des add-ons.
5. Dans `/gathermate`, importe les données Forever de plantes et minerais si ce n'est pas encore fait. Installer GatherMate2_Data seul ne réalise pas cet import.
6. Active le pistage de ton métier et ouvre `/recolte` pour tester le bandeau.

Sur macOS, le dossier observé est `/Applications/World of Warcraft/_forever_/Interface/AddOns/`. Récolte est indépendant d'Atelier et ne reprend que son style de référence. Les préférences précédentes sont conservées. L'ancienne durée par défaut de quatre secondes passe automatiquement à six secondes ; une autre durée personnalisée est conservée. Le maintien à proximité est initialement activé. Les versions précédentes restent disponibles séparément.

Le ZIP n'inclut ni GatherMate2, ni ses données, ni les autres add-ons du joueur.

## Activer la détection réelle de proximité

Dans `/recolte` :

1. Laisse **Détecter les ressources proches réelles** coché.
2. Clique **Activer la proximité**, hors combat.
3. Approche une plante ou un minerai que le jeu peut prendre pour cible d'interaction, sans commencer à le récolter.

Ce bouton active la fonction d'interaction du jeu et demande une portée de 40 yards environ, sans garantir que le terrain et le client permettront cette portée. Les trois réglages concernés sont `SoftTargetInteract`, `SoftTargetInteractOnlyInRange` et `SoftTargetInteractRange`. La fonction d'interaction peut aussi rendre visibles des indications natives du jeu.

Les valeurs précédentes sont sauvegardées. Le bouton devient **Rétablir l'interaction**, qui restaure les valeurs restées identiques à celles appliquées par Récolte. Une modification ultérieure du joueur ou d'un autre add-on est conservée. Aucun réglage d'interaction n'est modifié automatiquement au démarrage ou pendant la surveillance. Désactiver les alertes ou décocher le mode de proximité ne restaure pas ces préférences du jeu : utilise ce bouton pour cela.

Les informations réelles disponibles sont utilisées immédiatement à la réception de l'événement natif. Un contrôle périodique sert aussi de secours. La fenêtre active et les performances du jeu déterminent le rythme réel ; 0,10 seconde est l'intervalle de contrôle demandé, pas une promesse de délai entre l'apparition visuelle d'une ressource et son alerte.

## Flèche et position du bandeau

La flèche figure à droite du bandeau. Elle tourne lorsque le personnage change d'orientation et se recalcule lorsque sa position change. Elle se réfère à la direction du personnage, pas à une rotation indépendante de la caméra.

- Pour GatherMate2, elle indique la direction de **l'emplacement enregistré**, dont la présence reste non vérifiée.
- Pour une détection d'interaction, elle apparaît seulement si l'identité et la position réelle de l'objet sont accessibles. Sinon elle reste masquée.
- Elle ne calcule aucun chemin : relief, obstacles, grottes et étages ne sont pas pris en compte.
- Elle accompagne le bandeau pendant toute sa visibilité, y compris lorsque son maintien est prolongé.

Le bandeau a une durée minimale initiale de **6 secondes**, avec apparition et disparition progressives. Avec **Maintenir tant que la cible est proche**, il reste ensuite affiché tant que la source courante reste suivie. Un aperçu fictif garde une durée limitée.

Pour un emplacement GatherMate2, le maintien signifie que le point enregistré reste dans le rayon d'alerte, avec une marge de 12 mètres. **Il ne confirme pas que la ressource est encore présente.** Pour une détection réelle, c'est l'identité de la cible d'interaction actuellement exposée par le jeu qui permet de prolonger l'affichage. Une interruption de 1,5 seconde est tolérée avant de terminer le maintien ; la durée minimale reste respectée.

Une autre prédiction ne remplace pas la cible tant qu'elle est ainsi suivie. Une nouvelle détection réelle reste prioritaire. Les autres emplacements connus ne sont pas mis en file pour produire des notifications tardives. Si le maintien est décoché, une nouvelle vague de prédictions peut remplacer le bandeau après l'intervalle minimal de 0,35 seconde.

Les positions de plantes et minerais, noms et icônes proviennent du catalogue GatherMate2. Pour une ressource réelle sans nom exploitable, le libellé reste générique. Le son reste soumis aux réglages audio de WoW et ne modifie aucun volume.

**Déplacer l'alerte** permet de glisser le bandeau. **Verrouiller la position** ou fermer les réglages termine le déplacement. **Recentrer l'alerte** restaure le nouveau placement haut. Une position choisie manuellement après cette mise à jour est conservée.

## Croix et œil sur le bandeau

Deux petits boutons sont placés en haut à droite, au-dessus de la flèche :

| Commande | Fonction |
| --- | --- |
| Croix | Fermer cette notification sans désactiver Récolte |
| Œil, clic gauche | Activer ou suspendre Récolte, avec la même liaison au pistage que la mini-carte |
| Œil, clic droit | Ouvrir ou fermer les réglages |

La croix marque la cible courante comme traitée, ce qui empêche sa réapparition immédiate. Les autres ressources restent surveillées. Elle ferme aussi un aperçu ou le bandeau en cours de déplacement.

Lorsque tu suspends Récolte avec l'œil, le message de ressource disparaît et l'œil est barré. Les deux petites commandes restent accessibles à leur emplacement pour pouvoir réactiver Récolte. Si la cible est encore présente dans les dernières données reçues lors de la réactivation, son bandeau est rétabli sans rejouer le son. Une pause automatique, par exemple en combat, reste respectée.

Tu peux également fermer ces petites commandes avec la croix ; Récolte reste alors dans l'état choisi et le bouton de mini-carte reste disponible. La fermeture d'une notification ne modifie jamais le pistage natif.

## Bouton de mini-carte et pistage

| Action | Résultat |
| --- | --- |
| Clic gauche | Activer ou suspendre les alertes |
| Clic droit | Ouvrir ou fermer les réglages |
| Glisser le bouton | Changer sa position autour de la mini-carte |
| Survoler | Afficher l'état et les commandes |

Le bouton affiche **ON** lorsque la surveillance GatherMate2 est active, **OFF** après une suspension volontaire et **...** lorsqu'elle est en attente ou en pause. L'infobulle précise la situation.

Avec **Coupler le bouton au pistage du jeu**, l'activation conserve le pistage de récolte actif ou réactive le dernier suivi disponible utilisé pendant cette session. La suspension coupe uniquement les suivis de récolte actifs autorisés dans Récolte. Les autres catégories restent inchangées. Aucun suivi concurrent n'est activé automatiquement et aucune alternance de métiers n'est mise en place.

Les changements dans **Pistage** sont pris en compte immédiatement. Une suspension volontaire de Récolte reste prioritaire. Le mode indépendant est disponible en décochant la liaison ; décocher le filtre de suivi désactive aussi la liaison. En combat, les alertes peuvent être suspendues, mais les modifications de pistage et de configuration d'interaction doivent être effectuées hors combat ; aucune action différée n'est programmée.

Le bouton prend en charge les mini-cartes rondes et carrées. Si un gestionnaire de boutons le récupère dans un autre conteneur, Récolte lui laisse le contrôle du placement.

## Réglages

| Réglage | Initialement | Plage ou choix |
| --- | --- | --- |
| Rayon des emplacements connus | 80 mètres | 20 à 200 mètres |
| Durée minimale du bandeau | 6 secondes | 2 à 60 secondes |
| Maintien de la cible proche | Activé | Désactivable |
| Délai pour revenir au même emplacement | 180 secondes | 30 à 600 secondes |
| Taille | 100 % | 60 à 160 % |
| Nom, icône et flèche | Affichés si disponibles | Icône et flèche masquables |
| Son | Signal de carte | Carte, raid, préparation ; désactivable |
| Plantes / minerais | Les deux autorisés | Séparés |
| Détection réelle de proximité | Activée dans Récolte | Fonction d'interaction à configurer explicitement si nécessaire |
| Liaison au pistage | Activée | Désactivable |
| Filtres de ressources GatherMate2 | Respectés | Désactivables |
| Combat et instances | Alertes suspendues | Désactivables séparément |
| Thème | Sobre | Sobre, Alliance, Horde |

L'interface est en français sur `frFR`, en anglais sinon. Les noms issus de GatherMate2 suivent sa langue. La compétence du personnage n'est pas utilisée pour filtrer les ressources. La distance GatherMate2 est horizontale, convertie de yards en mètres. Aux frontières de zones, les positions de la carte voisine peuvent ne devenir disponibles qu'après le changement de carte.

Rester sur place ne répète pas un emplacement connu. Une sortie puis un retour dans son rayon, avec une marge de 12 mètres, et l'expiration du délai permettent une nouvelle alerte. Les détections réelles sont distinguées par l'identité du point lorsqu'elle est accessible ; une ressource dont l'identité reste indistincte est traitée de façon conservatrice pour éviter les répétitions.

## Commandes

| Commande | Fonction |
| --- | --- |
| `/recolte` ou `/rcl` | Ouvrir ou fermer les réglages |
| `/recolte test` | Aperçu fictif, son autorisé et exemple de flèche |
| `/recolte move` | Déplacer ou verrouiller le bandeau |
| `/recolte on` et `/recolte off` | Activer ou suspendre les alertes |
| `/recolte interact` ou `/recolte proximite` | Activer la configuration de proximité ou rétablir les réglages précédents |
| `/recolte diag` | Version, état, intervalle et diagnostic d'interaction |

## Premier test en jeu

1. Vérifie le nouveau placement haut avec `/recolte test`, puis les thèmes, la taille et la flèche.
2. Approche un emplacement importé. Le message doit indiquer **Emplacement connu**.
3. Tourne le personnage : la flèche doit suivre sa direction relative au point.
4. Clique **Activer la proximité** puis approche une ressource réelle. Si le jeu l'expose comme cible d'interaction identifiable, le message doit indiquer **Ressource détectée**.
5. Vérifie que le bandeau reste affiché pendant le suivi de la cible, que la croix le ferme sans suspension et que l'œil permet de suspendre puis de réactiver Récolte.
6. Si la proximité ne répond pas, conserve la sortie de `/recolte diag`. Sa portée dépend du terrain et de la cible d'interaction native ; elle ne remplace pas l'ensemble de la portée de la mini-carte.

**242 vérifications automatisées passent** avec les interfaces FR et EN. Les widgets et API de jeu sont simulés ; les véritables itérateurs de GatherMate2 1.52.8 sont inclus dans une passe de vérification. La détection réelle, la portée, la disposition native de la flèche, les sons et les interactions avec les autres add-ons doivent encore être validés en jeu.

## English quick start

Replace the `Recolte` folder, restart WoW, import Forever gathering data through GatherMate2, then open `/recolte`. The banner is higher, known-location checks run every 0.10 seconds and simultaneous known locations no longer create a delayed message queue.

The default minimum display time is now six seconds. The banner stays visible while its target remains followed nearby, unless dismissed. The close button dismisses only this alert; the eye shares the minimap enable/pause and right-click settings actions. Its compact controls remain available while paused.

The direction arrow follows the character's facing toward a recorded location. For a live interaction target it appears only if a usable actual position is available. Use **Enable proximity** outside combat to configure the native interaction target and **Restore interaction** to restore unchanged preferences. This is a short-range experimental signal, not yellow-dot detection. The addon cannot read the minimap's native pixels or receive every resource spawn from it.

## Sources et dépendances

- [GatherMate2](https://github.com/Nevcairiel/GatherMate2) : positions, noms, icônes et cartographie HereBeDragons.
- [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data) : base à importer séparément.
- [NodeScanner, arrêt du projet](https://github.com/moddycss/NodeScanner) : restriction des infobulles natives de mini-carte sur Forever depuis novembre 2026.
- [NodeAlertSeli](https://www.curseforge.com/wow/addons/nodealertseli) : exemple documenté d'alertes via la proximité d'interaction sur Forever.

Aucun code, illustration ou base de données d'un autre add-on n'est redistribué. Récolte utilise les informations de ses dépendances installées et les textures du client. Il ne récolte, ne clique, ne déplace le personnage et ne déclenche aucune interaction à ta place.
