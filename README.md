# Gemeente Zuiddrecht

Een demo-omgeving van de gemeente Zuiddrecht. Die gemeente bestaat niet. U start een eigen Nextcloud-werkplek in de huisstijl van Zuiddrecht, met medewerkers, groepen en startpagina's al ingevuld. Zo probeert u zelf hoe een gemeentelijke werkplek op Nextcloud werkt.

De omgeving bevat:

- **Nextcloud 34**, de werkplek zelf.
- **[Thematiq](https://github.com/ConductionNL/thematiq)**, met het thema Zuiddrecht: kleuren, lettertype, logo en de driekleurige streep.
- **[Launchpad](https://github.com/ConductionNL/launchpad)**, de startpagina. Elke medewerker landt op een eigen dashboard.

## Waarom zo

Dit idee is niet nieuw. [MijnBureau](https://github.com/MinBZK/mijn-bureau) van het ministerie van BZK onderzoekt open source samenwerksoftware voor, door en met overheden. Het zet de onderdelen van het Duitse [openDesk](https://www.opendesk.eu/) en het Franse [La Suite numérique](https://lasuite.numerique.gouv.fr/) samen in één omgeving. Daar zijn we door geïnspireerd.

Die omgevingen hebben allebei een startpagina boven de losse programma's. openDesk heeft een portaal met tegels. Een klik op een tegel opent het programma in een nieuw tabblad. MijnBureau gaat verder met [Bureaublad](https://minbzk.github.io/mijn-bureau-infra/docs/components/bureaublad). Dat is een aparte applicatie die gegevens uit de onderdelen ophaalt en op één scherm toont.

Wij kozen voor een dashboard in Nextcloud zelf. Drie redenen:

- **Minder bewegende delen.** Launchpad is een app in Nextcloud. Er draait geen aparte portaaldienst met een eigen database, eigen login en eigen updates. Deze demo bestaat uit drie containers.
- **Meer functionaliteit.** Bestanden, agenda, contacten en de hele Nextcloud App Store zitten er meteen bij. Het dashboard hoeft die niet na te bouwen.
- **Widgets uit de apps zelf.** Elke Nextcloud-app kan een widget aanbieden. Launchpad zet die op het dashboard. Een nieuwe app brengt zo zijn eigen widget mee. Niemand hoeft per app een koppeling te bouwen.

## Wat u nodig heeft

- Een computer met Windows, macOS of Linux. Apple Silicon (M1 en later) werkt ook.
- [Docker Desktop](https://docs.docker.com/get-docker/), of Docker Engine met de Compose-plugin.
- Ongeveer 3 GB vrije schijfruimte en 1 GB vrij geheugen. Gemeten: de images zijn samen 2,2 GB, de draaiende demo gebruikt ongeveer 350 MB.
- Poort 8080 vrij. Is die bezet, kies dan een andere poort (zie stap 3).
- Internet voor de eerste download.

## Stap voor stap

### 1. Installeer Docker

Installeer [Docker Desktop](https://docs.docker.com/get-docker/) en start het. Controleer in een terminal of het werkt:

```bash
docker compose version
```

U ziet een versienummer. Krijgt u een foutmelding, start dan Docker Desktop en probeer het opnieuw.

### 2. Haal de demo op

```bash
git clone https://github.com/ConductionNL/zuiddrecht.git
cd zuiddrecht
```

Heeft u geen Git, download dan de [zip](https://github.com/ConductionNL/zuiddrecht/archive/refs/heads/main.zip), pak die uit en open een terminal in die map.

### 3. Start de demo

```bash
docker compose up -d
```

De eerste keer downloadt Docker ongeveer 2 GB. Dat duurt een paar minuten. Daarna start de werkplek binnen enkele seconden. De images bevatten een Nextcloud die al is geïnstalleerd, met thema en demo erin.

Is poort 8080 bezet? Start dan op een andere poort:

```bash
PORT=8090 docker compose up -d
```

Op Windows in PowerShell maakt u eerst een bestand `.env` met de regel `PORT=8090`, en start dan gewoon met `docker compose up -d`.

### 4. Controleer of het draait

```bash
docker compose ps
```

Bij `nextcloud` en `db` staat `healthy`. Staat er `starting`, wacht dan een paar seconden.

### 5. Log in

Open <http://localhost:8080> (of uw eigen poort) en log in als `pieter` met wachtwoord `Zuiddrecht-demo-2026!`. U landt op het dashboard Vandaag.

De eerste pagina na het starten laadt soms een halve minuut. Daarna gaat het vlot.

## Inloggen

Alle demo-medewerkers hebben het wachtwoord `Zuiddrecht-demo-2026!`.

| Gebruiker | Wie | Wat u ziet |
|---|---|---|
| `pieter` | Pieter Jansen, vergunningen | Vandaag, Mijn werkplek, Intranet, Team Vergunningen, Managementinformatie |
| `marieke` | Marieke Jansen, teamleider vergunningen | Beheert het dashboard van Team Vergunningen |
| `sanne` | Sanne de Vries, vergunningen | Team Vergunningen, mag widgets toevoegen |
| `hanneke` | Hanneke Visser, directie | Managementinformatie |
| `communicatie` | Team Communicatie | Beheert het Intranet Zuiddrecht |
| `beheer` | Functioneel beheerder | De beheerpagina's |
| `nieuw` | Noor Nieuw, net in dienst | Het eerste bezoek, nog zonder dashboard |

De beheerder is `admin` met wachtwoord `admin`. De volledige lijst staat in de [documentatie van Launchpad](https://github.com/ConductionNL/launchpad/blob/development/docs/features/demo-seed.md).

Gebruik deze omgeving alleen als demo. De wachtwoorden zijn openbaar.

## Instellen

Kopieer `.env.example` naar `.env` en pas aan wat u wilt. Zonder `.env` gelden de standaardwaarden.

| Instelling | Standaard | Betekenis |
|---|---|---|
| `PORT` | `8080` | Poort op uw computer |
| `ADMIN_PASSWORD` | `admin` | Wachtwoord van de beheerder |
| `DEMO_PASSWORD` | leeg | Ander wachtwoord voor de demo-medewerkers |
| `DEMO_LANGUAGE` | `nl` | Taal van de dashboards: `nl` of `en` |
| `ZUIDDRECHT_TAG` | `latest` | Versie van de image |

Deze instellingen werken bij de eerste start van de werkplek. Wijzigt u ze later, begin dan opnieuw. Met `DEMO_LANGUAGE=en` laadt de eerste start de dashboards opnieuw in het Engels. Dat kost ongeveer twintig seconden extra.

## Stoppen en opnieuw beginnen

Pauzeren zonder iets kwijt te raken:

```bash
docker compose stop
docker compose start
```

Opnieuw beginnen met een schone demo:

```bash
docker compose down
docker compose up -d
```

De demo leeft in de containers, niet in volumes. `down` wist dus alle wijzigingen. De volgende start zet de demo weer schoon neer.

Bijwerken naar de nieuwste versie:

```bash
docker compose pull
docker compose up -d
```

## Op een server zetten

Zet de werkplek achter een reverse proxy met HTTPS en vul in `.env` uw domein in:

```bash
TRUSTED_DOMAINS=localhost zuiddrecht.example.nl
OVERWRITE_PROTOCOL=https
OVERWRITE_CLI_URL=https://zuiddrecht.example.nl
```

Kies dan ook een eigen `ADMIN_PASSWORD` en `DEMO_PASSWORD`.

Elke kopie van de images bevat dezelfde installatie. Twee waarden zijn daardoor overal gelijk: de `instanceid` van Nextcloud en het wachtwoord waarmee Nextcloud de database gebruikt. De database is alleen bereikbaar binnen het Docker-netwerk van de demo. De geheime sleutel (`secret`) en de `passwordsalt` zijn wel uniek. Een nieuwe container maakt die bij de eerste start zelf aan.

## Problemen oplossen

| Wat u ziet | Wat u doet |
|---|---|
| `port is already allocated` | Een ander programma gebruikt de poort. Start met een andere poort, zie stap 3. |
| `Cannot connect to the Docker daemon` | Docker draait niet. Start Docker Desktop. |
| `denied` bij het downloaden van een image | U bent met een verlopen account aangemeld bij ghcr.io. Draai `docker logout ghcr.io` en probeer opnieuw. |
| `all predefined address pools have been fully subnetted` | Docker heeft geen vrije netwerken meer. Ruim ongebruikte op met `docker network prune`. |
| `Access through untrusted domain` | U opent de werkplek via een adres dat niet in `TRUSTED_DOMAINS` staat. Voeg het toe en begin opnieuw. |
| Een witte pagina na het inloggen | De eerste pagina na het starten kan een halve minuut laden. Wacht even en ververs. |
| Het weerbericht laadt niet | De werkplek heeft geen internettoegang. De rest werkt gewoon. |
| Widgets met zaken blijven leeg | Die komen uit apps die niet in deze demo zitten. Dat is verwacht. |

Logboeken bekijkt u met `docker compose logs nextcloud`.

## Hoe het werkt

De demo bestaat uit twee images. `ghcr.io/conductionnl/zuiddrecht` is de officiële Nextcloud-image met Thematiq en Launchpad, al geïnstalleerd en gevuld. `ghcr.io/conductionnl/zuiddrecht-db` is PostgreSQL met de bijbehorende database. Er wordt bij het starten dus niets gedownload of geïnstalleerd.

Die installatie maakt [`snapshot/build.sh`](snapshot/build.sh). Het script start Nextcloud één keer met een lege database en draait [`snapshot/seed.sh`](snapshot/seed.sh). Dat zet de apps aan, kiest het thema en laadt de demo. Het resultaat is een SQL-dump en de map met gegevens. Die werken op elke processor, dus dezelfde snapshot dient amd64 en arm64.

De versies van de apps staan in de [`Dockerfile`](Dockerfile). Een wijziging op `main` bouwt en publiceert nieuwe images. Wilt u zelf bouwen:

```bash
snapshot/build.sh
docker build --target db -t ghcr.io/conductionnl/zuiddrecht-db .
docker build -t ghcr.io/conductionnl/zuiddrecht .
docker compose up -d --pull missing
```

## Licentie

[EUPL-1.2](LICENSE). Gemaakt door [Conduction](https://conduction.nl).
