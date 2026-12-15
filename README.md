# fhir-shorthand

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/kardapp/fhir-shorthand)

Repo for health-informaticians to develop workflows with FHIR Shorthand instead of Forge FHIR

---

## Om FHIR Shorthand

FHIR Shorthand (FSH) är ett domänspecifikt språk för att definiera FHIR-artefakter i Implementation Guides. Målet är att göra det enklare och mer strukturerat att arbeta med FHIR-profiler, extensions och IG:n jämfört med att redigera JSON direkt.

---

## Förutsättningar – program som måste installeras

För normal utveckling i teamet räcker det att kunna redigera FSH och köra SUSHI lokalt.
Själva fullbygget (IG Publisher + Jekyll + QA) körs i GitHub Actions.

| Program | Varför det behövs |
|---|---|
| **Node.js + npm** | Krävs för att installera och köra SUSHI. |
| **SUSHI** | Kompilerar `.fsh`-filer till FHIR JSON-resurser för commit/PR. |
| **FHIR Shorthand VS Code-extension** | Bättre redigeringsstöd, validering och snabbare onboarding. |

### Installationsordning (Windows)
1. Installera [Node.js](https://nodejs.org/) (version 18 eller högre).
2. Installera SUSHI: `npm install -g fsh-sushi`
3. Installera [FHIR Shorthand VS Code-extension](https://marketplace.visualstudio.com/items?itemName=FHIR-Shorthand.vscode-fsh).

### Snabbstart för ny kollega (utan IG Publisher)
Kör detta i `GDRFirstRelease/`:

```powershell
Set-Location "C:\Users\fz71\github\fhir-shorthand\GDRFirstRelease"
sushi .
```

Detta verifierar FSH lokalt och genererar JSON i `fsh-generated/resources/`.
Full validering och HTML-bygg sker sedan i GitHub Actions när du öppnar PR.

### Valfritt: full lokal IG-bygg
Behövs endast om man aktivt vill felsöka IG Publisher lokalt.

1. Installera [Eclipse Adoptium JDK](https://adoptium.net/) (version 17 eller högre).
2. Installera [Ruby+Devkit](https://rubyinstaller.org/downloads/) via RubyInstaller för Windows.
3. Installera Jekyll: `gem install jekyll bundler`
4. Ladda ner `publisher.jar` via skriptet `_updatePublisher.bat` i `GDRFirstRelease/`.

> **Alternativ:** Öppna repot i GitHub Codespaces (knappen högst upp) – Node.js och SUSHI är förkonfigurerade där.

---

## Arbetsflöde

### 1. Versionshantering (GitHub & VS Code)
- All kod och konfiguration (FSH-filer, `sushi-config.yaml` m.m.) lagras i detta GitHub-repo.
- Ändringar committas och pushas regelbundet för spårbarhet och samarbete.

### 2. Modellering och konvertering (Forge/Simplifier → GoFSH → FSH)
- Profiler från Forge/Simplifier laddas ner som JSON och läggs i `simplifier-json/`.
- JSON-filerna flyttas till `GoFSH-input/` och konverteras till FSH:
  ```bash
  gofsh "GDRFirstRelease/GoFSH-input" -o "GDRFirstRelease/input/fsh"
  ```
- Enskild fil: högerklicka i VS Code → *FHIR to FSH*.

### 3. FSH-utveckling och SUSHI
- FSH-filer redigeras i VS Code under `input/fsh/`.
- `sushi-config.yaml` konfigurerar IG:t och deklarerar beroenden till externa IG:n.
- SUSHI körs automatiskt av IG Publisher, men kan även köras manuellt: `sushi .`

### 4. Bygga och validera
- Lokal standard: kör endast `sushi .` för snabb återkoppling.
- Fullbygge: körs i GitHub Actions på PR/merge.
- Lokal IG Publisher-körning används bara vid riktad felsökning.

### 5. Best practices
- `simplifier-json/` används bara för nedladdade originalfiler – konvertera alltid vidare till FSH.
- All aktiv utveckling sker i FSH-filer, aldrig direkt i `fsh-generated/`.
- Dependencies deklareras i `sushi-config.yaml`.

---

## IG Publisher – körning och felsökning

### Vad som händer i kedjan
1. **SUSHI** läser FSH-filerna och genererar FHIR-resurser (JSON) i `fsh-generated/`.
2. **IG Publisher** tar resurserna, validerar dem och bygger HTML via Jekyll.
3. Resultat hamnar i `output/` – IG:t på `index.html`, felen i `qa.html`.

### Köra IG Publisher

**Rekommenderat (med terminologivalidering, kräver internet):**
```powershell
Set-Location "C:\Users\fz71\github\fhir-shorthand\GDRFirstRelease"
java -jar input-cache\publisher.jar -ig .
```

**Lokal iteration (snabbare, utan terminologivalidering):**
```powershell
java -jar input-cache\publisher.jar -ig . -tx n/a
```

> Alternativt: kör `.\_genonce.bat` direkt – det skriptet väljer automatiskt rätt läge baserat på om du är online eller offline. Bygget tar ca 10–12 minuter.

### Titta på resultatet
```
output\index.html      ← själva IG:t
output\qa.html         ← fullständig QA-rapport (fel, varningar, trasiga länkar)
output\qa.min.html     ← bara felen (renare vy)
```
Längst upp i `qa.html` visas sammanfattningen: `errors = X, warn = X, broken links = X`.

### Om `-tx n/a` – när och varför

Flaggan gör att Publisher *hoppar över* terminologivalidering mot `tx.fhir.org`.

| Situation | Rekommendation |
|---|---|
| Snabb lokal iteration / felsökning | `-tx n/a` är OK |
| `tx.fhir.org` tajmar ut (se nedan) | `-tx n/a` som nödlösning |
| Lokal build med full validering | Utan flaggan |
| CI/CD-pipeline / driftsättning | **Aldrig `-tx n/a`** |

**Varför fick vi timeout-fel i juni 2026?**  
`.\_genonce.bat` detekterade att vi var online och körde Publisher utan `-tx n/a`. Publisher försökte då ansluta till `tx.fhir.org` men fick inget svar och kraschade helt:
```
Error fetching the server's capability statement: Read timed out
Publishing Content Failed: Kan inte ansluta till terminologiserver vid http://tx.fhir.org
```
`-tx n/a` var en nödlösning för att överhuvudtaget få ett bygge och QA-rapport. Möjliga orsaker: tillfälligt problem hos `tx.fhir.org`, eller nätverksbegränsningar (proxy/brandvägg) i Region Stockholms miljö.

**Om `tx.fhir.org` fortsätter att tajma ut** – kör en lokal terminologiserver:
```bash
docker run -p 8080:8080 hl7fhir/fhir-terminology-server
java -jar input-cache\publisher.jar -ig . -tx http://localhost:8080/fhir
```

**Varning: "Unable to start a terminology cache ... caching disabled"**  
Om du ser detta meddelande i loggen:
```
Unable to start a terminology cache on https://tx.fhir.org/r4 via $cache-control
(Error: $cache-control requires a 'mode' of 'start' or 'end' (got 'START_CACHE'))
caching disabled for this server
```
Det är **inte ett blockerande fel** – bygget slutförs ändå och terminologivalidering körs. Det betyder att `publisher.jar` är inaktuell och skickar fel API-parameter till `tx.fhir.org`. Konsekvens: terminologicache inaktiveras, bygget blir lite långsammare.  
**Fix:** Uppdatera Publisher till senaste versionen:
```powershell
.\_updatePublisher.bat
```

---

## CI/CD – GitHub Actions

IG:t byggs automatiskt av GitHub Actions med samma kedja som lokalt (SUSHI → IG Publisher → Jekyll). Ingenting behöver installeras lokalt för att få ett bygge.

### Teamets riktlinje
- Alla gör lokal utveckling med SUSHI.
- Ingen behöver köra IG Publisher lokalt i vardagsflödet.
- PR ska passera `IG build (CI)` innan merge.

### Workflows

| Fil | Trigger | Vad den gör |
|---|---|---|
| `.github/workflows/ig-ci.yml` | pull requests som rör `GDRFirstRelease/**`, samt manuellt | Bygger IG:t och laddar upp resultatet som en workflow-artefakt |
| `.github/workflows/ig-release.yml` | merge till `main`, push av tagg `v*`, samt manuellt | Bygger IG:t och publicerar HTML-IG:t som en GitHub release |
| `.github/workflows/ig-publisher-build.yml` | – | Återanvändbart bygge (`workflow_call`) som de två ovan anropar |
| `.github/scripts/qa-summary.sh` | – | Läser ut `errors / warn / broken links` ur `qa.html` och skriver dem i jobbsammanfattningen |

Runnern sätter upp Java 17 (Temurin), Node 20 + SUSHI, Ruby 3.3 + Jekyll, hämtar senaste `publisher.jar` från HL7 och kör `java -jar input-cache/publisher.jar -ig .`. Både `publisher.jar` och FHIR-paketcachen (`~/.fhir/packages`) cachas mellan körningar.

En merge till `main` bygger bara *en* gång: `ig-ci.yml` körs på pull requests, `ig-release.yml` på `main`.

### Resultat av ett bygge

Varje körning laddar upp en artefakt som innehåller:

- `RegionStockholm-<version>-ig-html.zip` – hela det browsbara IG:t (packa upp och öppna `index.html`)
- `RegionStockholm-<version>-package.tgz` – FHIR npm-paketet för andra IG:n att bero på
- `qa.html` / `qa.min.html` / `qa.txt` – QA-rapporterna

QA-siffrorna visas direkt i jobbsammanfattningen i Actions-fliken. Misslyckas bygget laddas QA-rapporterna och `publisher-ci.log` upp ändå, så att felen kan läsas utan att köra om.

### Releaser

Det finns tre vägar till en release, alla via *IG release*:

**1. Merge till `main` – rullande release.** Varje merge som rör IG:t bygger om och publicerar en release taggad `<status>-<version>` läst ur `sushi-config.yaml`. Med `status: draft` och `version: 0.1.2` blir taggen `draft-0.1.2`. Taggen och releasen *flyttas* vid varje merge, så de alltid pekar på huvudet av `main`. Bra som alltid-aktuell nedladdningslänk – men inte en permanent referens.

> Versionen läses ur `sushi-config.yaml`, inte ur texten i `input/pagecontent/index.md`. Det är `sushi-config.yaml` som styr vad som hamnar i ImplementationGuide-resursen och FHIR-paketet – håll `index.md` i synk med den (eller ta bort de hårdkodade raderna där).

**2. Push av en tagg `v*` – permanent release.** Den flyttas aldrig och är det som ska användas som citerbar version, t.ex. vid publicering till `pub.regionstockholm.se`:

```bash
git tag v0.1.2
git push origin v0.1.2
```

**3. Manuellt** från Actions-fliken (*IG release* → *Run workflow*), där tagg, prerelease och draft kan anges; utan tagg används `v<ig-version>-build.<körningsnummer>`.

Releaser märks som *prerelease* när IG:t inte är `status: active` (rullande releaser) respektive för `0.x`- och `alpha`/`beta`/`rc`-versioner (taggade releaser).

> Nästa steg (inte implementerat än): en workflow som tar HTML-IG:t från releasen och publicerar det till ett publikt repo. Release-assetsen är avsedda som överlämningspunkt för det.

### Terminologiserver i CI

Release-bygget kör **alltid** med full terminologivalidering mot `tx.fhir.org` – `-tx n/a` kan inte sättas där. CI-bygget kan vid manuell körning få en annan terminologiserver via `tx`-inputen (t.ex. `n/a` för att felsöka ett bygge när `tx.fhir.org` ligger nere).

### QA-fel som blockerande

Båda workflowsen tar en input `fail-on-qa-errors` (default `false`). Sätt den till `true` – i inputen vid manuell körning, eller som default i `ig-ci.yml` / `ig-release.yml` – när IG:t är nere på noll fel och vi vill hålla det där.

---

## Samarbete och kunskapsdelning
- Dokumentation, arbetsflöden och lärdomar sparas i denna README eller i `docs/`.
- Fellistor och to-do sparas i `arbetsdokument/TODO.md`.
- Regelbundna kodgranskningar för att sprida kunskap i teamet.

### Handbok för onboarding och presentation
- Samlad handbok för arbetssätt, FSH-grunder, verktyg och teamprocesser finns i `arbetsdokument/fsh-handbok/FSH-HANDBOK.md`.

### Jira och FSH-arbetsflöde
- Se `GDRFirstRelease/docs/FSH-JIRA-WORKFLOW.md` för setup av Jira-synk mot GitHub och arbetssätt för branch/commit/PR kopplat till Jira.
- Guiden innehåller även ett praktiskt flöde för att lyfta uppgifter från `arbetsdokument/TODO.md` till Jira tickets och följa dem till merge.

> Denna README kan kopieras till Confluence för vidare kunskapsdelning.
