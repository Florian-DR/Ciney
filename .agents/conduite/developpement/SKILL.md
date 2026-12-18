---
name: developpement
description: Règles de développement et de vérification applicables à toute modification du projet Rails Ciney.
---

# Modifier le projet Rails

1. Repère d’abord comment le même besoin est traité sur une page voisine. Corrige le problème à sa source et limite le changement au périmètre demandé. Évite les renommages, le reformatage et les nouvelles dépendances sans lien direct avec le besoin.
2. Respecte les conventions en place. Utilise les vues et partiels ERB pour la structure, les traductions Rails pour les textes, les styles SCSS de la page ou du composant pour la présentation et les contrôleurs Stimulus pour les interactions. Avant de modifier un élément partagé, vérifie quelles pages en dépendent.
3. Pour une nouvelle page ou un changement d’adresse, garde `config/routes.rb` et `app/helpers/locale_helper.rb` cohérents. Vérifie les liens de langue, les URL canoniques et le plan du site. Adapte les règles d’indexation si le changement l’exige.
4. Conserve les destinations de réservation et le consentement Analytics. Pour les actions importantes dont le suivi est utile, passe par `analytics-consent` après acceptation. Utilise `reservation_click` pour réserver et `cta_click` avec un `emplacement` stable pour les autres actions suivies.
5. Vérifie le comportement modifié sans provoquer d’envoi réel, de réservation ou de changement en production. Pour un correctif serveur, privilégie le test ciblé du comportement concerné. N’ajoute ni ne supprime de tests frontend sans demande explicite.
