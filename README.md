# Whiteboard za Android — priprema kandidata 0.8.1

> [Devet završnih celina](docs/RELEASE-READINESS.md): **6/9 završeno, 3 otvoreno**. Opseg je offline 0.8.0/code 17, bez F07 razvoja. Ručni TalkBack/kontrast, fizičko profilisanje i nezavisna kopija ključa ostaju otvoreni; Play objava nije izvršena.

Radni kod je [0.8.1/code 18](docs/DIALOG-SYSTEM-BARS.md), source 19f8216 / [CI 46331150384](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46331150384), na codex/release-candidate-insets. Poslednji c77ed04 pokušaj završava 2/6 poslova: API 30 prolazi 144 app + 13 data; API 26 telefon takođe prolazi native inventar, ali kasniji fizički Apply u R8 proveri promašuje dijalog. Preostali nalazi su smer skrolovanja do People na API 33/36 i promašena potvrda foldera na tabletu. Novi QA kod koristi odgovarajući smer liste i postojeće connected akcije za potvrde, uz iste podatkovne asercije. Dodatna kvalifikacija pokreće se eksplicitno posle pune matrice i usklađenih pinova, da izmene pomoćnih skripti ne pokrenu stari source 36cd15a. Lokalni compile/style/architecture i tri pogođene host provere prolaze. Puna 519/144/13 + dve dijagnostike matrica i dodatni profili ostaju uslov pakovanja. 0.8.0 je poslednja kvalifikovana distribucija.

Kvalifikovani lokalni paket je [0.8.0/source 36cd15a](docs/LOCAL-0.8.0-CANDIDATE.md). [CI 43008205011](https://github.com/cmarko-gits/Whiteboard-/actions/runs/43008205011) prolazi svih šest poslova bez retry-ja: 519 JVM, pet profila po 140 app + 13 data, dve odvojene dijagnostike, tri R8/jezička/runtime toka, stvarna binarna nadogradnja i adaptive/split-screen. Preview APK i vlasnički potpisani AAB su sačuvani i provereni. [F06 editor čvorova i semantički šablon](docs/MIND-MAP-EDITOR.md) je zatvoren u softverskom/emulatorskom opsegu. Širi backlog: **14/47 završeno, 33 otvoreno**; Z08, hardverski rad i buduće opcije ostaju u planu. Prethodni paketi i neuspešni pokušaji ostaju sačuvani.

Dopuna 15. novembra: puna standardna matrica ponovo prolazi svih šest poslova, a pravi TalkBack servis prolazi dva zasebna slučaja. [Dodatne provere](docs/ADDITIONAL-QUALIFICATION.md) beleže i otvorene nalaze novog API 35/16 KB dijagnostičkog okruženja i ponovnog otvaranja table / ponašanja tastature na dodatnim Google Play slikama. Ciljani prolazi ne brišu neuspešne pune grupe. Kompletan kontrast/govorni pregled, razjašnjenje tih nalaza, fizičko profilisanje i nezavisna kopija ključa ostaju u završnom planu.

Native Android aplikacija u Kotlin-u za lokalne bele table. Trenutni obim su editor, biblioteka, oporavak, mediji i prenosivi backup. Priprema se stabilno lokalno izdanje za kasniju Play predaju; objava nije izvršena. AI, backend, nalozi i cloud ostaju van opsega. Lokalni paket nema INTERNET ni ACCESS_NETWORK_STATE dozvolu.

Rekonstrukcija uvodi novo aplikaciono jezgro, Hilt graf, lokalnu navigaciju, bibliotečki ViewModel i Use Case sloj. Postojeći renderer, komande, format i Room migracije se zadržavaju radi kontinuiteta dokumenata i regresione provere. Ovo nije tvrdnja da je svaki red koda ponovo napisan.

## Razvoj

Na ovom računaru, dok važi limit od 3,4 GB dodatnog prostora, teške build/device provere izvršavaju se na GitHub CI-ju. Komande ispod su uputstvo za reprodukciju na odgovarajuće opremljenom razvojnom okruženju; ne pokretati lokalni Gradle i emulator istovremeno niti preuzimati nove system image-e u aktuelnoj sesiji.

Otvoriti projekat u Android Studio-u, sa SDK 36 i JDK-om koji odgovara Gradle wrapper-u (ovde Android Studio JBR). Minimum je Android 8 / API 26, target API 36. SDK putanja ostaje u ignorisanom local.properties.

```powershell
$env:JAVA_HOME='C:\Program Files\Android\Android Studio\jbr'
.\gradlew.bat checkKotlinStyle checkArchitecture :core:test :format:test :data:testDebugUnitTest :app:testDebugUnitTest :app:lintDebug :app:lintRelease :app:assembleDebug :app:assembleDebugAndroidTest :data:assembleDebugAndroidTest :app:assembleRelease :app:bundleRelease exportRuntimeDependencies '-Pwhiteboard.leakDetection=false' '-Pkotlin.compiler.execution.strategy=in-process' --offline --no-daemon --max-workers=1 --no-parallel '-Dorg.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8'
.\tools\Test-Android.ps1 -Suite all
.\tools\Test-DependencySecurity.ps1
.\tools\Get-DependencyLicenses.ps1 -FetchMissing
.\tools\Build-LicenseNotices.ps1 -Verify
```

Device skripta podrazumeva emulator-5554. Za drugi ciljni uređaj eksplicitno zadati DeviceSerial. U okruženju sa ograničenim resursima build i emulator rade naizmenično. Ne preuzimati novi emulator image bez potrebe; ograničenje dodatnog prostora je 3,4 GB.

`tools/Smoke-Test.ps1` proverava optimizovani paket, recovery i rasporede. Zatim `tools/Test-WindowModes.ps1` proverava stvarni split-screen preko WindowManager-a, `tools/Test-Adaptive.ps1 -VersionName 0.8.0` font/prozore, a `tools/Test-Locales.ps1` sr-Latn i stvarnu RTL konfiguraciju. Te skripte koriste engleski početni interfejs, otvaraju sopstvenu Recovery_check test tablu i vraćaju izmenjenu konfiguraciju. CI za R8 UI komande zasebno gradi opt-in androidTest klijent sa `-Pwhiteboard.releaseUiClient=true`, uz isključene qualification/leakDetection opcije; taj jedan pomoćni metod nije regularnih 140 app testova. Izabrani emulator nije fizička kvalifikacija svih uređaja.

Verzija 0.4 dodaje pristupačne objekte platna, kompletan Objects navigator i alternative gestovima. Za zasebne testove sa LeakCanary/Shark i stvarnim TalkBack servisom koristiti uputstvo u [kvalifikacionom izveštaju](docs/LOCAL-QUALIFICATION.md). Redovni CI testovi ostaju bez tih eksplicitnih dijagnostičkih klasa.

## Moduli

- `core`: čist Kotlin, modeli, istorija/komande, repository portovi i Use Case-ovi.
- `format`: verzionisani JSON i ZIP backup, validacija neprijateljskog ulaza.
- `data`: Room transakcije, oporavak, pretraga, folderi i lokalna podešavanja.
- `canvas`: Android unos, geometrija prikaza, renderer i izvoz.
- `core:ui`: tema, deljene kontrole, EN i sr-Latn resursi.
- `feature:workspace`: Compose biblioteka/editor i ViewModel-i koji koriste Use Case-ove.
- `platform`: privatne datoteke, sistemski URI-ji, slike/PDF i kamere.
- `app`: Application, Activity, lokalna navigacija i Hilt composition root.

Server, sync i feature/cloud nisu u aktivnom Gradle grafu. Istorijski online kod i odluke ostaju arhivirani; Room schema 4 i njegove stare tabele ostaju radi nedestruktivnog upgrade-a, bez mrežne funkcije. checkArchitecture proverava granice modula/importa i zabranu blokiranja produkcionih korutina.

Manual Save čuva uhvaćenu reviziju. Izmene tokom upisa ostaju dirty; recovery je odvojen i debounced 700 ms. Prekid procesa pre uspešnog recovery upisa može izgubiti najnovije izmene ili nedovršen gest. Recovery nije backup. Automatski Android backup/transfer je isključen; korisnik pravi ZIP backup sa prilozima. Deinstalacija briše privatne podatke.

## Plan i dokazi

- [Aktuelni plan i kriterijumi](docs/LOCAL-REBUILD-PLAN.md)
- [Preostali rad, lokalne funkcije iz vizije i odložene stavke](docs/LOCAL-REMAINING-TASKS.md)
- [Aktuelna arhitektura](docs/LOCAL-ARCHITECTURE.md)
- [Aktuelni lokalni QA status](docs/LOCAL-STATUS.md)
- [Aktuelne bezbednosne provere](docs/LOCAL-SECURITY.md)
- [Pristupačnost, memorija i profili](docs/LOCAL-QUALIFICATION.md)
- [Dodatna 16 KB i TalkBack kvalifikacija kandidata](docs/ADDITIONAL-QUALIFICATION.md)
- [Arhivirani online kod](legacy/README.md)

Optimizovani APK i AAB služe lokalnoj proveri i pripremi. Preview koristi razvojni potpis; zaseban AAB ima provereni vlasnički upload potpis. Nezavisna prenosiva kopija ključa i Play Console objava nisu završeni. Podrška svim fizičkim telefonima, stylus uređajima i foldable konfiguracijama nije proglašena na osnovu emulatora.

Repozitorijum: [cmarko-gits/Whiteboard-](https://github.com/cmarko-gits/Whiteboard-).
