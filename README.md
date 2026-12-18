# Lancer le site en local avec Docker

Ce guide explique comment faire tourner le site sur votre poste avec Docker, dans WSL (Ubuntu). Vous n’avez besoin d’installer ni Ruby ni PostgreSQL sur Windows.

Lancez toutes les commandes dans un terminal Ubuntu (WSL), depuis le dossier du projet. Exemple :

```bash
cd /mnt/c/Users/<vous>/potateur/Ciney
```

## 1. Avant le premier lancement

1. Vérifiez que Docker fonctionne dans WSL :

   ```bash
   docker --version
   docker compose version
   ```

2. Si une ancienne installation de Docker Desktop a laissé une ligne `credsStore` dans `~/.docker/config.json`, le build échoue avec l’erreur `docker-credential-desktop.exe`. Videz alors ce fichier :

   ```bash
   echo '{}' > ~/.docker/config.json
   ```

3. Placez le fichier `.env` à la racine du projet. Il contient les clés AWS et Gmail. Demandez-le à l’équipe. Ne le commitez jamais : Git l’ignore.

## 2. Premier lancement

```bash
docker compose up --build
```

1. Le premier build prend environ 10 à 15 minutes. Docker télécharge Ruby et PostgreSQL, puis compile les gems (surtout `sassc`).
2. Au démarrage, le conteneur lance `bin/rails db:prepare`. Si la base n’existe pas encore, cette commande la crée, charge le schéma et exécute `db/seeds.rb`.
3. Quand le terminal affiche `Listening on http://0.0.0.0:3000`, ouvrez http://localhost:3000.

## 3. Au quotidien

| Besoin | Commande |
| --- | --- |
| Démarrer le site | `docker compose up` |
| Démarrer en arrière-plan | `docker compose up -d` |
| Voir les logs (mode arrière-plan) | `docker compose logs -f web` |
| Arrêter le site | `Ctrl+C`, ou `docker compose down` en mode arrière-plan |
| Redémarrer Rails seul | `docker compose restart web` |

1. Le dossier du projet est monté dans le conteneur. Une modification d’une vue, d’un style, d’un fichier JS ou d’un contrôleur apparaît dès que vous rechargez la page.
2. Après une modification dans `config/` ou dans un initializer, redémarrez Rails avec `docker compose restart web`.
3. Les données de la base restent dans le volume `db_data` entre deux lancements.

## 4. Commandes Rails

Préfixez les commandes Rails habituelles par `docker compose exec web` quand le site tourne :

| Besoin | Commande |
| --- | --- |
| Console Rails | `docker compose exec web bin/rails console` |
| Migrations | `docker compose exec web bin/rails db:migrate` |
| Tests | `docker compose exec web bin/rails test` |
| Un fichier de test | `docker compose exec web bin/rails test test/models/gite_test.rb` |
| Shell dans le conteneur | `docker compose exec web bash` |

Si le site ne tourne pas, remplacez `exec` par `run --rm`. Exemple : `docker compose run --rm web bin/rails console`.

## 5. Quand faut-il reconstruire ?

1. Après une modification de `Gemfile` ou `Gemfile.lock` :

   ```bash
   docker compose run --rm web bundle install
   ```

2. Après une modification de `Dockerfile.dev` :

   ```bash
   docker compose build
   ```

Dans les autres cas, `docker compose up` suffit.

## 6. Repartir d’une base vide

Cette commande supprime toutes les données locales de la base et le cache des gems. Elle ne touche pas au site en production.

```bash
docker compose down -v
docker compose up --build
```

## 7. Performances

Docker lit les fichiers de `C:\` lentement depuis WSL. Si les pages se rechargent lentement, clonez le dépôt dans le système de fichiers d’Ubuntu, par exemple `~/Ciney`, et lancez Docker depuis ce dossier.
