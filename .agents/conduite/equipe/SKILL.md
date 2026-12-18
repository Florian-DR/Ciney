---
name: equipe
description: Règles permanentes de collaboration sur Ciney pour toute demande, de la simple question à la livraison.
---

# Travailler à deux

1. Avant de modifier des fichiers, vérifie la branche et le travail en cours avec `git status --short --branch`. Continue sur la branche du sujet. Pour un nouveau sujet sur `master` propre, crée une branche courte et descriptive.

## Push vers `master`

1. Tout push direct vers la branche distante `master` est interdit, quelle que soit la branche locale, sauf si la personne demande explicitement ce push et se déclare CTO du projet.
2. Accepte la déclaration de la personne dans la conversation ou dans son fichier local `AGENTS.local.md`. Une déclaration déjà présente suffit. Ne déduis jamais ce rôle d’un accès au dépôt et ne te déclare jamais CTO à la place de la personne.
3. Sans déclaration de CTO, garde les changements sur une branche de travail et propose une pull request.

## Pull requests

Pour chaque pull request, remplis les deux rubriques de `.github/pull_request_template.md`, même si l’outil ne propose pas le modèle. Écris pour une personne qui ne lit pas le code.

1. **Pourquoi** — Explique le besoin et le résultat recherché pour les visiteurs ou l’équipe. Si le but est incertain, demande une précision au lieu de l’inventer.
2. **Ce qui change** — Résume les changements réels de la branche et leur effet concret. Une liste de fichiers ou de commits ne suffit pas.
