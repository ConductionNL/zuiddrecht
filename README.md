# Gemeente Zuiddrecht

> **Deze repository is vervangen door [ConductionNL/workspace-demo](https://github.com/ConductionNL/workspace-demo).** Daar start u Gemeente Zuiddrecht met `./demo up zuiddrecht`, naast de andere voorbeeldorganisaties. Deze repository blijft alleen ter naslag en wordt niet meer bijgewerkt.


Een demo-omgeving van de gemeente Zuiddrecht. Die gemeente bestaat niet. U start een eigen Nextcloud-werkplek in de huisstijl van Zuiddrecht, met medewerkers, groepen en startpagina's al ingevuld. Zo probeert u zelf hoe een gemeentelijke werkplek op Nextcloud werkt.

De omgeving bevat:

- **Nextcloud 34**, de werkplek zelf.
- **[Thematiq](https://github.com/ConductionNL/thematiq)**, met het thema Zuiddrecht: kleuren, lettertype, logo en de driekleurige streep.
- **[Launchpad](https://github.com/ConductionNL/launchpad)**, de startpagina. Elke medewerker landt op een eigen dashboard.
- **[OpenRegister](https://github.com/ConductionNL/openregister)**, de registers waarin de apps hieronder hun gegevens bewaren.
- **[OpenCatalogi](https://github.com/ConductionNL/opencatalogi)**, waar de gemeente Woo-besluiten en andere stukken publiceert.
- **[dossiq](https://github.com/ConductionNL/dossiq)**, voor zaakgericht werken: vergunningen, klachten, meldingen en subsidies.
- **[pipelinq](https://github.com/ConductionNL/pipelinq)**, voor klantcontact: klanten, contactpersonen en leads.
- **[Keycloak](https://www.keycloak.org/)**, waar de demo-medewerkers wonen. Nextcloud logt via Keycloak in met OpenID Connect.
- **[Agenda](https://apps.nextcloud.com/apps/calendar)** en **[Mail](https://apps.nextcloud.com/apps/mail)**, de agenda en de mail van Nextcloud. Mail, Agenda, Dossiq en Pipelinq staan voor iedereen vast in de bovenbalk.
- **[OpenProject](https://www.openproject.org/)**, voor projecten en werkpakketten. Het is gekoppeld aan Nextcloud met de officiële app [OpenProject Integration](https://apps.nextcloud.com/apps/integration_openproject). De werkpakketten op de dashboards komen daaruit.

De demo start in het Engels. Elke medewerker kan zelf naar het Nederlands overstappen, zie [Taal](#taal).

## Waarom zo

Dit idee is niet nieuw. [MijnBureau](https://github.com/MinBZK/mijn-bureau) van het ministerie van BZK onderzoekt open source samenwerksoftware voor, door en met overheden. Het zet de onderdelen van het Duitse [openDesk](https://www.opendesk.eu/) en het Franse [La Suite numérique](https://lasuite.numerique.gouv.fr/) samen in één omgeving. Daar zijn we door geïnspireerd.

Die omgevingen hebben allebei een startpagina boven de losse programma's. openDesk heeft een portaal met tegels. Een klik op een tegel opent het programma in een nieuw tabblad. MijnBureau gaat verder met [Bureaublad](https://minbzk.github.io/mijn-bureau-infra/docs/components/bureaublad). Dat is een aparte applicatie die gegevens uit de onderdelen ophaalt en op één scherm toont.

Wij kozen voor een dashboard in Nextcloud zelf. Drie redenen:

- **Minder bewegende delen.** Launchpad is een app in Nextcloud. Er draait geen aparte portaaldienst met een eigen database, eigen login en eigen updates. Nextcloud zelf draait in drie containers. OpenProject is de vierde.
- **Meer functionaliteit.** Bestanden, agenda, contacten en de hele Nextcloud App Store zitten er meteen bij. Het dashboard hoeft die niet na te bouwen.
- **Widgets uit de apps zelf.** Elke Nextcloud-app kan een widget aanbieden. Launchpad zet die op het dashboard. Een nieuwe app brengt zo zijn eigen widget mee. Niemand hoeft per app een koppeling te bouwen.

## Wat u nodig heeft

- Een computer met Windows, macOS of Linux. Apple Silicon (M1 en later) werkt ook.
- [Docker Desktop](https://docs.docker.com/get-docker/), of Docker Engine met de Compose-plugin.
- Ongeveer 7 GB vrije schijfruimte en 3 GB vrij geheugen. Gemeten: de images zijn samen 4,4 GB, de draaiende demo gebruikt ongeveer 1,4 GB. OpenProject en Keycloak nemen daarvan elk ongeveer 600 MB.
- Poort 8080, 8081 en 8082 vrij. Is een ervan bezet, kies dan een andere poort (zie stap 3).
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

De eerste keer downloadt Docker ongeveer 2,5 GB. Dat duurt een paar minuten. Daarna start de werkplek binnen enkele seconden. De images bevatten een Nextcloud die al is geïnstalleerd, met thema en demo erin. OpenProject en Keycloak hebben meer tijd nodig: gemeten tussen een en vijf minuten, afhankelijk van hoe druk uw computer is. Tot die tijd tonen de widgets met werkpakketten nog niets en werkt inloggen via Keycloak nog niet.

Is poort 8080, 8081 of 8082 bezet? Start dan op andere poorten:

```bash
PORT=8090 OPENPROJECT_PORT=8091 KEYCLOAK_PORT=8092 docker compose up -d
```

Op Windows in PowerShell maakt u eerst een bestand `.env` met de regels `PORT=8090`, `OPENPROJECT_PORT=8091` en `KEYCLOAK_PORT=8092`, en start dan gewoon met `docker compose up -d`.

### 4. Controleer of het draait

```bash
docker compose ps
```

Bij `nextcloud` en `db` staat `healthy`. Staat er `starting`, wacht dan een paar seconden. Bij `openproject` en `keycloak` duurt dat enkele minuten.

### 5. Log in

Open <http://localhost:8080> (of uw eigen poort) en log in als `pieter` met wachtwoord `Zuiddrecht-demo-2026!`. Dat kan op twee manieren: typ de gebruikersnaam en het wachtwoord op de inlogpagina, of klik op **Sign in with your municipal account** (in het Nederlands: **Inloggen met uw gemeenteaccount**) en log in bij Keycloak. Beide brengen u in hetzelfde account. Keycloak kent dezelfde gebruikers, en Nextcloud koppelt ze op de gebruikersnaam. U landt op het dashboard Today.

De eerste pagina na het starten laadt soms een halve minuut. Daarna gaat het vlot.

OpenProject staat op <http://localhost:8081>. U logt daar in met dezelfde gebruiker en hetzelfde wachtwoord. Pieter vindt er het project Gemeente Zuiddrecht met zijn werkpakketten. In Nextcloud ziet hij die op het dashboard, in de widget van OpenProject en in de zoekfunctie. OpenProject logt niet via Keycloak in: in de gratis Community-versie werkt OpenID Connect alleen met een Enterprise-licentie. Het wachtwoord is daarom in beide gelijk.

Keycloak zelf beheert u op <http://localhost:8082/admin>, gebruiker `admin`, wachtwoord `admin`.

## Taal

De demo start in het Engels. Zo stapt een medewerker over naar het Nederlands:

1. Klik rechtsboven op uw naam en kies **Settings**.
2. Kies bij **Personal info** onder **Language** voor **Nederlands**.
3. Ververs de pagina.

De werkplek staat dan in het Nederlands, en de dashboards ook: titels, widgets, teksten, de mededeling bovenaan met haar bevestigingsvraag en de nieuwsberichten. In de lijst met dashboards heet het dashboard Today dan **Vandaag**. De taal geldt alleen voor die medewerker. Een beheerder kan het ook voor iemand instellen:

```bash
docker compose exec -u www-data nextcloud php occ user:setting pieter core lang nl
```

OpenProject heeft een eigen taalinstelling. Die vindt u in OpenProject onder **My account**.

Een beheerder bewerkt de mededelingen per taal in het mededelingenformulier van Launchpad. Daar kiest u een taal, voegt u er een toe of haalt u er een weg. Ontbreekt een vertaling, dan ziet de lezer de tekst in de hoofdtaal.

Nog niet alles volgt de taal:

- De categorie van een nieuwsbericht, zoals **Information**, blijft Engels.
- De statussen van werkpakketten komen uit OpenProject en volgen de taal die u daar kiest.
- Datums volgen de landinstelling (**Locale**), niet de taal: de datum in de begroeting en bij het nieuws. Kies daar ook Nederland voor Nederlandse datums.
- De voorbeeldgegevens van dossiq en pipelinq zijn Nederlands en Engels door elkaar, zoals de apps ze meeleveren. Bij **Mijn zaken** staan daardoor statussen als **In behandeling** naast **In progress** en **Decision**.

## Inloggen

Alle demo-medewerkers hebben het wachtwoord `Zuiddrecht-demo-2026!`.

| Gebruiker | Wie | Wat u ziet |
|---|---|---|
| `pieter` | Pieter Jansen, vergunningen | Vandaag, Mijn werkplek, Intranet, Team Vergunningen, Managementinformatie. In dossiq drie vergunningzaken, in pipelinq de klanten en leads |
| `marieke` | Marieke Jansen, teamleider vergunningen | Beheert het dashboard van Team Vergunningen |
| `sanne` | Sanne de Vries, vergunningen | Team Vergunningen, mag widgets toevoegen |
| `hanneke` | Hanneke Visser, directie | Managementinformatie |
| `communicatie` | Team Communicatie | Beheert het Intranet Zuiddrecht |
| `beheer` | Functioneel beheerder | De beheerpagina's |
| `nieuw` | Noor Nieuw, net in dienst | Het eerste bezoek, nog zonder dashboard |

De zaken in dossiq en de klanten en leads in pipelinq zijn de voorbeeldgegevens die die apps zelf meeleveren. Pieter, Marieke, Sanne, Thomas, Yasmina en Hanneke hebben elk een paar zaken. Pieter, Marieke en Sanne zien in pipelinq alle klanten en leads.

Dezelfde gebruikers bestaan in OpenProject. Pieter, Marieke, Sanne en Hanneke hebben daar werkpakketten.

De beheerder is `admin` met wachtwoord `admin`, in Nextcloud en in OpenProject. De volledige lijst staat in de [documentatie van Launchpad](https://github.com/ConductionNL/launchpad/blob/development/docs/features/demo-seed.md).

Gebruik deze omgeving alleen als demo. De wachtwoorden zijn openbaar.

## Instellen

Kopieer `.env.example` naar `.env` en pas aan wat u wilt. Zonder `.env` gelden de standaardwaarden.

| Instelling | Standaard | Betekenis |
|---|---|---|
| `PORT` | `8080` | Poort van Nextcloud op uw computer |
| `OPENPROJECT_PORT` | `8081` | Poort van OpenProject op uw computer |
| `KEYCLOAK_PORT` | `8082` | Poort van Keycloak op uw computer |
| `ADMIN_PASSWORD` | `admin` | Wachtwoord van de beheerder, in Nextcloud en OpenProject |
| `DEMO_PASSWORD` | leeg | Ander wachtwoord voor de demo-medewerkers, in Nextcloud en OpenProject |
| `DEMO_LANGUAGE` | `en` | Standaardtaal voor wie zelf geen taal kiest: `en` of `nl` |
| `ZUIDDRECHT_TAG` | `latest` | Versie van de image |

Deze instellingen werken bij de eerste start van de werkplek. Wijzigt u ze later, begin dan opnieuw. Met `DEMO_LANGUAGE=nl` start de demo in het Nederlands. De dashboards hebben beide talen al, er wordt niets opnieuw geladen.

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

Zet de werkplek en OpenProject achter een reverse proxy met HTTPS, elk op een eigen domein. Vul die in `.env` in:

```bash
TRUSTED_DOMAINS=localhost zuiddrecht.example.nl
OVERWRITE_PROTOCOL=https
OVERWRITE_CLI_URL=https://zuiddrecht.example.nl
NEXTCLOUD_URL=https://zuiddrecht.example.nl
OPENPROJECT_URL=https://openproject.zuiddrecht.example.nl
OPENPROJECT_HOST=openproject.zuiddrecht.example.nl
OPENPROJECT_HTTPS=true
KEYCLOAK_URL=https://login.zuiddrecht.example.nl
KEYCLOAK_CLIENT_SECRET=een-eigen-lang-geheim
```

De proxy stuurt het eerste domein naar poort `PORT`, het tweede naar `OPENPROJECT_PORT` en het derde naar `KEYCLOAK_PORT`. Nextcloud en OpenProject roepen elkaar aan op deze adressen. De server moet die domeinen dus zelf ook kunnen bereiken. De eerste start zet de nieuwe adressen in beide programma's.

Kies dan ook een eigen `ADMIN_PASSWORD` en `DEMO_PASSWORD`.

Elke kopie van de images bevat dezelfde installatie. Een paar waarden zijn daardoor overal gelijk: de `instanceid` van Nextcloud, de wachtwoorden waarmee Nextcloud en OpenProject de database gebruiken, en de OAuth-sleutels waarmee Nextcloud en OpenProject elkaar vertrouwen. Ook de tokens waarmee de demo-medewerkers al aan OpenProject gekoppeld zijn, staan in de image. De database is alleen bereikbaar binnen het Docker-netwerk van de demo. De geheime sleutel (`secret`) en de `passwordsalt` van Nextcloud zijn wel uniek, net als de `SECRET_KEY_BASE` van OpenProject. Een nieuwe container maakt die bij de start zelf aan. Gebruik deze omgeving dus niet voor echte gegevens.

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
| Widgets met zaken blijven leeg | Alleen de medewerker aan wie een zaak is toegewezen ziet die zaak. Log in als `pieter` om zaken te zien. |
| Werkpakketten blijven leeg | OpenProject start nog. Kijk met `docker compose ps` of `openproject` al `healthy` is. |
| `openproject` blijft `starting` | OpenProject heeft ongeveer 1 GB geheugen nodig. Geef Docker Desktop meer geheugen. |
| **Sign in with your municipal account** geeft een foutmelding | Keycloak start nog. Kijk met `docker compose ps` of `keycloak` al `healthy` is. |

Logboeken bekijkt u met `docker compose logs nextcloud`, `docker compose logs openproject` of `docker compose logs keycloak`.

## Demoregisters

De zaken en klantcontacten verwijzen naar inwoners en bedrijven. Die staan in twee demoregisters in OpenRegister:

- **BRP**, de Basisregistratie Personen: fictieve inwoners met een burgerservicenummer, zoals Sanne de Vries (999994001).
- **KVK**, het Handelsregister: fictieve bedrijven en vestigingen met een KVK-nummer, zoals Slagerij Van der Berg (00001001).

Het zijn nepregisters. Alle personen, bedrijven en nummers zijn verzonnen; de burgerservicenummers liggen in de testreeks die nooit aan echte mensen wordt uitgegeven. Ze komen mee met de voorbeeldset Zuiddrecht van OpenRegister, samen met de medewerkers, zaken, klantcontacten en publicaties van het verhaal. Een app die een BSN of KVK-nummer opzoekt, vindt hier dus altijd een antwoord.

## Hoe het werkt

De demo bestaat uit twee eigen images en de officiële image van OpenProject. `ghcr.io/conductionnl/zuiddrecht` is de officiële Nextcloud-image met Thematiq, Launchpad, OpenRegister, OpenCatalogi, dossiq, pipelinq en de OpenProject-app, al geïnstalleerd en gevuld. `ghcr.io/conductionnl/zuiddrecht-db` is PostgreSQL met twee databases: die van Nextcloud en die van OpenProject. Er wordt bij het starten dus niets gedownload of geïnstalleerd.

Die installatie maakt [`snapshot/build.sh`](snapshot/build.sh). Het script start Nextcloud en OpenProject één keer met een lege database. [`snapshot/seed.sh`](snapshot/seed.sh) zet de apps aan, kiest het thema en installeert de voorbeeldset Zuiddrecht met `occ openregister:example-set:install zuiddrecht`. Daarna laadt Launchpad de startpagina's. Daarna vult [`snapshot/openproject`](snapshot/openproject) OpenProject met dezelfde gebruikers en een project, koppelt de twee programma's en verbindt elke medewerker alvast met OpenProject. Het resultaat is een SQL-dump en de map met gegevens. Die werken op elke processor, dus dezelfde snapshot dient amd64 en arm64.

OpenProject deelt het netwerk van de Nextcloud-container. Daardoor bereiken de twee elkaar op dezelfde adressen als uw browser, ook op `localhost`. De werkpakketten in de demo krijgen bij de eerste start datums vanaf vandaag.

Keycloak leest bij het starten [`keycloak/zuiddrecht-realm.json`](keycloak/zuiddrecht-realm.json). Dat bestand bevat dezelfde medewerkers als de demo van Launchpad. Bij de eerste start meldt Nextcloud Keycloak aan als OpenID Connect-provider.

De versies van de apps staan in de [`Dockerfile`](Dockerfile). Standaard komt elke app uit een release. Een pin als `LAUNCHPAD_REF` bouwt de app in plaats daarvan uit de broncode van één commit, net zoals de release dat doet. Zo krijgt de demo een gemergde wijziging voordat de app een nieuwe release heeft. Launchpad staat nu zo vastgezet, voor de mededelingen in de taal van de lezer. Maak `LAUNCHPAD_REF` leeg en de demo gebruikt weer de release uit `LAUNCHPAD_VERSION`.

De images bouwt en publiceert u door de workflow `Image` met de hand te starten (Actions, Run workflow). Een push of pull request start hem niet: GitHub Actions is nu voor de releases van de apps. Wilt u zelf bouwen:

```bash
snapshot/build.sh
docker build --target db -t ghcr.io/conductionnl/zuiddrecht-db .
docker build -t ghcr.io/conductionnl/zuiddrecht .
docker compose up -d --pull missing
```

## Pixelmeting

Na de smoketest meet de workflow de borden van de werkplek uit de
[design-system](https://github.com/ConductionNL/design-system) tegen de draaiende demo, per onderdeel, met
`scripts/screens/compdiff`: de bovenbalk, de zijbalk, het appmenu, de inlogpagina en de startpagina's per rol. De borden
en de gebruikers staan in [.github/compdiff/zuiddrecht.tsv](.github/compdiff/zuiddrecht.tsv). De samenvatting van de run
toont per bord het aantal vlaggen: hoog (onderdelen die afwijken, ontbreken of te veel zijn) en midden (knoppen, velden
en rijen). Het artefact `compdiff-zuiddrecht` bevat per bord een rapport (`.md`, `.json`) en de twee schermafdrukken.

De stap faalt als een bord meer vlaggen heeft dan in [.github/compdiff/baseline.json](.github/compdiff/baseline.json).
Zo kan een wijziging voor een andere huisstijl Zuiddrecht niet verslechteren. Daalt een aantal, zet dan de nieuwe
aantallen uit `counts.json` in het artefact in een pull request in de baseline.

Zo meet u een eigen branch: start de workflow `Image` met de hand (Run workflow) en vul de pin van uw app in, bijvoorbeeld
`thematiq_ref: feat/mijn-wijziging`. Leeg houdt wat de Dockerfile vastlegt. Lees daarna de samenvatting en het artefact
`compdiff-zuiddrecht`. Een pull request start de meting niet.

## Licentie

[EUPL-1.2](LICENSE). Gemaakt door [Conduction](https://conduction.nl).
