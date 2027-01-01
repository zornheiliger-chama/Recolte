# Récolte for Taurens

Radar de plantes pour les **Tauren sans Herboristerie**, compatible WoW Forever 1.60.1 / Interface 16001. Version de test **0.2.0 alpha**, sur la branche `feature/recolte-for-taurens`.

[English](README.en.md)

GatherMate2 signale les emplacements de plantes connus à proximité. Un bandeau, un son et une flèche permettent de garder les yeux sur le monde, puis de vérifier la présence réelle de la plante en jeu. Les points sont classés par distance, sans priorité de rareté ou de progression du métier.

## Téléchargement

- [Version automatique français / anglais](downloads/Recolte_for_Taurens_0.2.0-taurens-alpha_preview.zip) : français sur un client frFR, anglais sinon.
- [English edition](downloads/Recolte_for_Taurens_0.2.0-taurens-alpha_EN_preview.zip) : interface toujours en anglais.

Installer **une seule** de ces archives. Elles contiennent le même dossier `RecolteTaurens` et partagent ses réglages. Remplacer l'ancien dossier dans `_forever_/Interface/AddOns/`, puis redémarrer le jeu.

## Réglages

Le thème fixe **Gardiens des plaines** habille le panneau, le bandeau et la boussole. Le contenu et les boutons sont placés dans la zone de cuir, à distance des totems et du cadre.

| Onglet | Réglages |
| --- | --- |
| Général | Activation, son 1/2/3, flèche, pauses en combat, en instance et en vol ; taille du bandeau de 60 à 160 %, déplacement, verrouillage, recentrage et aperçu |
| Détection | Rayon de 20 à 200 m ; intervalle de lecture de 0,05 à 1 s ; durée de 2 à 60 s ; délai pour un même point de 30 à 600 s ; arrivée de 3 à 20 m ; maintien de la cible proche ; pause après récolte |
| Effets des plantes | Neuf styles, aperçu animé, taille, intensité, opacité, vitesse, décalage vertical et réinitialisation |

Le panneau se déplace en glissant son fond. Le bandeau possède son propre bouton **Déplacer le bandeau** et conserve séparément sa position et sa taille. **Suivante** ignore le point actuel ; la croix le ferme. L'œil ou le bouton de mini-carte active ou suspend le suivi.

## Pause après récolte

Le bouton **Récoltée** déclenche une pause manuelle de **15 minutes**, activée par défaut. Les alertes sonores, le bandeau et les effets sur les plantes sont suspendus. Le décompte est visible dans Général et survit à `/reload` ou à une reconnexion. À son terme, le suivi reprend automatiquement. **Reprendre maintenant** permet de l'interrompre.

À l'arrivée sur un point connu, le bandeau reste disponible pendant la durée configurée pour laisser le temps de cliquer Récoltée. L'option de maintien peut prolonger cet affichage tant que le point reste proche. Si la pause après récolte est désactivée, l'arrivée ferme directement le bandeau. Le bouton Récoltée de l'aperçu ne lance aucune pause.

Ce minuteur part de la confirmation du joueur : il ne lit pas le temps de recharge réel du racial et ne lance aucun sort.

## Effets sur les plantes au sol

Halo vivant, étincelles en spirale, sceau runique, faisceau, balise, orbites, vortex, fontaine d'étincelles et ondes.

Ouvrir **Effets des plantes**, choisir un style, puis cliquer **Réparer l'affichage** hors combat. Ce bouton prépare les réglages natifs d'interaction et d'ancrage et sauvegarde leurs valeurs précédentes. **Rétablir les réglages du jeu** les restaure si le joueur ne les a pas modifiées depuis. Aucune préférence du jeu n'est écrite pendant la simple détection.

L'effet suit **une plante réelle ciblée par l'interaction native**, indépendamment du bandeau. Il ne nécessite pas le pistage des herboristes. Sa disponibilité et sa position précise dépendent des API et du repère natif fournis par le client. Les points historiques GatherMate ne sont jamais projetés en effets dans le monde. Si aucun repère n'est disponible, le panneau l'indique et le bandeau des emplacements connus continue de fonctionner.

## Dépendances indispensables

Installer **[GatherMate2](https://www.curseforge.com/wow/addons/gathermate2)** et **[GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data)** pour Forever, puis **importer manuellement les plantes depuis `/gathermate`**. La base n'est pas incluse. Les filtres de métier et d'affichage GatherMate sont ignorés pendant la lecture des plantes, sans modifier GatherMate ni le pistage natif.

**Un emplacement connu ne confirme pas l'apparition actuelle de la plante ni son éligibilité au racial.** Le jeu valide son utilisation. La flèche utilise une distance horizontale et ne calcule pas de chemin.

## Commandes et portée

`/rct` ou `/recoltetaurens` ouvre les options. `/rct test`, `/rct move`, `/rct effects`, `/rct on`, `/rct off` et `/rct diag` sont disponibles. Clic gauche sur le bouton de mini-carte : activation ; clic droit : options.

Autres races, Tauren herboristes ou informations de profil indisponibles : suivi suspendu. Aucun minerai, rapport de session, recette ou indicateur de progression. Cette édition a ses propres commandes et variables `RecolteTaurensDB`, distinctes de Récolte standard. Les réglages natifs d'interaction restent des préférences partagées du jeu.

Les paquets contiennent uniquement `RecolteTaurens`. Le dossier `Recolte` du dépôt sert de référence. La branche principale et les releases officielles restent inchangées. Construction : `python3 scripts/build_taurens.py`. [Validation automatisée et vérifications en jeu](VALIDATION.md).

Création et maintenance : **Chamalla · Chamadon**.
