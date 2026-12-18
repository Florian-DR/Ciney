---
name: site
description: Règles de cohérence pour les contenus, les traductions et la présentation de La Ferme d’Auwez à Ciney.
---

# Garder le site cohérent

1. Écris avec le ton chaleureux et concret des pages voisines. En français, vouvoie les visiteurs. Respecte les noms des gîtes. Ne devine jamais un tarif, une capacité, une disponibilité ou une condition de séjour.
2. Pour un changement de fond, garde les mêmes informations dans les langues proposées sur la page (FR, NL, EN). Respecte une demande limitée à une langue. Pour une coquille, corrige uniquement la version concernée. Vérifie les clés modifiées, les variables et les liens sans te fier à la langue de secours.
3. Distingue le contenu d’une fiche (`config/locales/gite_pages.*.yml`) des blocs communs (`gites.*.yml`). Pour un bandeau, conserve les autres messages de `config/site_announcements.yml`. Si le contenu est administrable, respecte sa source au lieu de le figer dans la vue.
4. Reprends la typographie, les couleurs et les espacements existants. Garde « À propos » et « Contact et accès » dans le pied de page, hors des menus principal et mobile. Pour une retouche visuelle, vérifie le rendu à la largeur et dans la langue concernées. Montre le résultat si possible.
5. Pour un recadrage, garde la photo en place. Pour un ajout ou un remplacement, utilise la photo fournie ou uniquement un visuel temporaire de `app/.agents/assets`, quitte à répéter `no-image.webp`. Si ces fichiers locaux manquent, conserve les visuels existants et signale les emplacements à compléter. Ne pioche pas ailleurs dans le site.
6. Vérifie les variantes mobiles et les textes alternatifs des photos modifiées. Pour les galeries, consulte `app/helpers/gallery_alt_helper.rb`. Dans le bilan, donne un nom descriptif et un emplacement pour chaque photo définitive encore nécessaire.
