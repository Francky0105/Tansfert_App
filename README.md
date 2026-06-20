# MiniTransfer — Test technique stage fullstack junior

Réf. TGB-TT-STG-FSJ-2026-001

C'est une petite appli de transfert d'argent, en version simplifiée. Le but du test : montrer que je sais faire communiquer un mobile Flutter, une API Spring Boot, et une base MongoDB, sans que ça parte en vrille à la première erreur.

## Ce que l'appli fait

Un utilisateur peut s'inscrire, voir son solde, envoyer de l'argent à quelqu'un d'autre (par email ou numéro de téléphone), et consulter l'historique de ses transactions. Rien de plus, mais ça doit marcher sans accroc.

## Pourquoi j'ai fait ces choix

**Provider pour la gestion d'état côté Flutter.** Honnêtement, c'est surtout parce que c'est le plus simple à comprendre pour un premier vrai projet Flutter avec API. Riverpod ou Bloc auraient peut-être été plus "propres" sur le papier, mais je préférais être sûr de comprendre exactement ce qui se passe plutôt que de copier un pattern que je maîtrise mal.

**Le solde dans le document `User` directement**, pas dans une collection séparée. J'ai hésité, mais comme chaque utilisateur n'a qu'un seul portefeuille, séparer ça en deux collections aurait juste ajouté une jointure applicative pour rien.

**Les montants en entiers (FCFA), jamais en flottant.** Ça, ce n'est pas un choix discutable — avec de l'argent, un flottant peut introduire des erreurs d'arrondi, donc entier directement.

**JWT avec Spring Security, en mode stateless.** Pas de session côté serveur, le token suffit à chaque requête.

**`flutter_secure_storage` pour garder le token sur le téléphone.** `shared_preferences` aurait été plus simple à utiliser mais ce n'est pas chiffré, donc pas adapté pour un token d'authentification.

## Prérequis

| Outil | Version utilisée |
|---|---|
| Java (JDK) | 17 (testé aussi avec JDK 25, ça compile sans souci) |
| Maven | via le wrapper `mvnw`, pas besoin de l'installer |
| Flutter SDK | 3.44.2 |
| MongoDB | 7 (via Docker) |
| Docker / Docker Compose | pour le lancement en un coup |
| Android Studio | pour le SDK Android et l'émulateur |

## Comment lancer le projet

### Avec Docker (le plus simple)

À la racine :

```bash
docker compose up -d --build
```

Ça lance MongoDB et le backend ensemble. L'API répond sur `http://localhost:8081`.

Pour arrêter :
```bash
docker compose down
```

### Sans Docker, à la main

Mongo quand même via Docker (ou installé en local si vous préférez) :
```bash
docker run -d --name minitransfer-mongo -p 27017:27017 mongo:7
```

Puis le backend :
```bash
cd backend
./mvnw spring-boot:run
```

### L'appli mobile

```bash
cd mobile/money_transfer
flutter pub get
flutter run
```

Un truc auquel j'ai mis du temps à penser : sur l'**émulateur Android**, `localhost` ne pointe pas vers le PC mais vers l'émulateur lui-même. L'appli est donc configurée pour appeler `http://10.0.2.2:8081`, l'adresse spéciale qui redirige vers le PC hôte. Sur un vrai téléphone branché en USB, il faut remplacer ça par l'adresse IP locale de la machine (genre `192.168.x.x`) dans `lib/services/api_service.dart`.

## Les endpoints

Toutes les routes sauf `/api/auth/**` demandent un header `Authorization: Bearer <token>`.

### `POST /api/auth/register`

```json
{
  "name": "Francky Test",
  "email": "francky@test.com",
  "phone": "699000000",
  "password": "motdepasse123"
}
```

Réponse (201) :
```json
{
  "token": "eyJhbGciOiJIUzM4NCJ9...",
  "userId": "6a36ae1e0ba9a0865553c126",
  "name": "Francky Test",
  "email": "francky@test.com",
  "balance": 10000
}
```

### `POST /api/auth/login`

```json
{
  "email": "francky@test.com",
  "password": "motdepasse123"
}
```

Même format de réponse que `/register`.

### `GET /api/wallet/balance`

```json
{ "balance": 10000 }
```

### `POST /api/transfers`

```json
{
  "recipient": "alice@test.com",
  "amount": 2000
}
```

Réponse (201) :
```json
{
  "id": "6a36b04b0e187426f8cf545b",
  "senderId": "6a36ae1e0ba9a0865553c126",
  "receiverId": "6a36b03a0e187426f8cf545a",
  "amount": 2000,
  "date": "2026-06-20T16:22:51.386",
  "status": "SUCCESS"
}
```

Si le solde est insuffisant, le destinataire n'existe pas, ou que c'est un transfert vers soi-même, l'API renvoie une erreur 400 avec un message clair.

### `GET /api/transfers/history`

Renvoie un tableau des transactions (envoyées et reçues), triées de la plus récente à la plus ancienne — même structure que la réponse de `/transfers`.

## Ce qui n'est pas fini, ou pas parfait

Le backend, je l'ai testé dans tous les sens — inscription, connexion, transfert, les cas d'erreur (solde insuffisant, transfert à soi-même, destinataire inconnu), et via Docker de bout en bout. Ça tient.

Le mobile couvre les 5 écrans demandés (inscription, connexion, accueil avec solde, formulaire de transfert, historique), mais je n'ai pas eu le temps de le tester sur autant de cas que le backend, faute de temps. Pas de gestion fine de l'expiration du token (si le token expire, l'utilisateur aura une erreur plutôt qu'une redirection propre vers la connexion).

Pas de tests automatisés sur le backend — testé manuellement, pas de JUnit, faute de temps.

iOS non testé, uniquement Android (autorisé par le sujet).

Pas de collection Postman fournie (bonus non traité par manque de temps), mais tous les exemples de requêtes/réponses sont dans ce README.

## Temps passé

Reçu le sujet hier vers 18h40, et à rendre aujourd'hui avant 20h — donc moins de 24h au total. Une bonne partie de ce temps est passée sur la configuration de l'environnement (Flutter SDK, Android Studio, Docker) à cause d'une manque de connexion internet et très instable qui a fortement ralenti les téléchargements.