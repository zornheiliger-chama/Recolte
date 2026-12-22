# Récolte · Alertes

**WoW Forever 1.60.1 · Interface 16001 · Par Chamalla · Version 0.2.1 bêta**

Récolte affiche une alerte visuelle et sonore pour les métiers de récolte, avec nom, icône et flèche de direction lorsque la position est accessible. L'interface est en français sur un client FR et en anglais sur les autres clients.

## Télécharger

| Fichier | Lien |
| --- | --- |
| Add-on installable, FR et EN dans le même package | [Recolte_v0.2.1_beta.zip](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.2.1-beta/Recolte_v0.2.1_beta.zip) |
| Guide complet | [Recolte_Documentation_v0.2.1_beta.md](https://github.com/zornheiliger-chama/Recolte/releases/download/v0.2.1-beta/Recolte_Documentation_v0.2.1_beta.md) |
| Notes de version | [Release v0.2.1-beta](https://github.com/zornheiliger-chama/Recolte/releases/tag/v0.2.1-beta) |

## Fonctions

- Bandeau placé en haut de l'écran, avec nom et icône de la ressource.
- Flèche relative à l'orientation du personnage si une position exploitable est disponible.
- Affichage de six secondes minimum, prolongeable tant que la cible reste suivie à proximité.
- Croix pour fermer seulement la notification et œil pour activer ou suspendre Récolte.
- Bouton de mini-carte avec liaison facultative au pistage du jeu.
- Sons, position, taille, durée, filtres et thèmes Sobre / Alliance / Horde réglables.
- Emplacements connus issus de GatherMate2 et mode expérimental d'interaction à courte portée, distingués à l'écran.

## Installation

1. Installe [GatherMate2](https://www.curseforge.com/wow/addons/gathermate2) et [GatherMate2_Data](https://www.curseforge.com/wow/addons/gathermate2_data), versions Forever.
2. Télécharge le ZIP nommé ci-dessus et décompresse-le. Les archives de code source générées automatiquement par GitHub contiennent aussi le projet de développement.
3. Copie uniquement le dossier **Recolte** dans `World of Warcraft/_forever_/Interface/AddOns/`.
4. Ferme et relance le jeu pour charger le nouvel add-on, puis active Récolte dans la liste des add-ons.
5. Dans `/gathermate`, importe les données Forever de plantes et minerais. L'installation du module Data ne réalise pas cet import.
6. Ouvre `/recolte`, puis clique **Tester l'alerte**.
7. Pour essayer la détection réelle à courte portée, clique **Activer la proximité**, hors combat. **Rétablir l'interaction** permet de restaurer les paramètres précédents restés inchangés.

Lors d'une mise à jour, remplace le dossier `Recolte`. Les préférences sont conservées ; l'ancienne durée par défaut de quatre secondes passe à six secondes.

## Commandes et contrôles

| Action | Résultat |
| --- | --- |
| `/recolte` ou `/rcl` | Ouvrir les réglages |
| `/recolte test` | Aperçu fictif |
| `/recolte move` | Déplacer ou verrouiller le bandeau |
| `/recolte on` / `/recolte off` | Activer / suspendre les alertes |
| `/recolte diag` | Diagnostic |
| Mini-carte ou œil : clic gauche | Activer / suspendre Récolte |
| Mini-carte ou œil : clic droit | Réglages |
| Croix | Fermer la notification courante |

## Ce que l'alerte détecte

**Emplacement connu à proximité** : une position enregistrée ou importée dans GatherMate2. Elle ne confirme pas la présence actuelle de la ressource.

**Ressource détectée à proximité** : une cible d'interaction native actuellement identifiable comme plante ou minerai. Sa portée est inférieure à celle de la mini-carte et dépend du terrain et de ce que le client expose. Ce mode reste expérimental.

Récolte ne lit pas les points jaunes natifs de la mini-carte et n'annonce pas chacune de leurs apparitions. Il ne récolte, ne clique, ne déplace le personnage et ne déclenche aucune interaction à ta place.

Le [guide complet](docs/Recolte_Documentation_v0.2.1_beta.md) précise les modes, les réglages d'interaction, les limitations et les étapes de test.

## Validation

**242 vérifications fonctionnelles** passent en français et en anglais, avec des API et widgets simulés, dont une passe utilisant les itérateurs réels de GatherMate2 1.52.8. Le comportement natif, le rendu et la portée restent à confirmer en jeu. Voir [VALIDATION.md](VALIDATION.md).

Avec Lua 5.1, depuis la racine du projet :

```sh
lua tests/run.lua
```

Les détails d'exécution et le test facultatif avec une installation GatherMate2 figurent dans le rapport de validation.

## English quick start

Download the named ZIP from the release, copy its **Recolte** folder into `_forever_/Interface/AddOns/`, restart WoW, import Forever gathering data through GatherMate2, then open `/recolte`. Both French and English interfaces are included in the same package.

Known-location alerts are predictions from stored positions. The experimental proximity mode uses the native interaction target and does not read yellow minimap dots. The direction arrow is shown only when usable position data is available. The banner stays for at least six seconds and can remain visible while its target is followed nearby.

## Projet

Récolte est indépendant d'Atelier. GatherMate2, ses bibliothèques et ses données ne sont pas redistribués dans ce dépôt. Les versions publiées et le [journal des modifications](CHANGELOG.md) sont conservés pour suivre l'évolution de la bêta.
