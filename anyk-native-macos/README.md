# ÁNYK (abevjava) natívan Apple Silicon Macen, 2026

Ez a leírás az ÁNYK-t Wine és Rosetta nélkül, natív arm64-es Java 8-on futtatja. Kipróbálva: macOS 27, ÁNYK 3.50.0, Oracle Java 8u503, nyomtatványletöltéssel, keretprogram-frissítéssel és éles elektronikus beküldéssel együtt (2026. november).

> **Határidő:** a 322/2024. (XI. 6.) Korm. rendelet 152. § (13) bekezdése szerint az ÁNYK-s elektronikus ügyintézés 2026. december 31-ig biztosítható. A NAV 2026. október 15-én fokozatos kivezetést javasolt (pl. szja- és tao-bevallás 2027-ben még ÁNYK-ból), de ez a leírás írásakor még nem jelent meg jogszabályként. A telepítés nélküli alternatíva az [ONYA](https://onya.nav.gov.hu/).

## Miért nem működnek a régi módszerek

- **Wine:** a `brew install wine-crossover` már nem működik. A gcenx tap 2026. április 16-án törölte a csomagot, a Homebrew pedig 2026. szeptember 1-jén letiltotta a saját Wine-csomagjait. Minden Wine-változathoz Rosetta is kell.
- **Régi ÁNYK:** 2024. március 21. óta csak a 3.33.0-s vagy újabb keretprogramból lehet beküldeni (ECC-tanúsítvány). Az Ügyfélkapu+ a 3.22.0-s, a DÁP a 3.36.0-s verzióval jött.
- **A NAV Mac-es csomagja:** a telepítő által létrehozott `abevjava.app` üres váz, nincs benne futtatható fájl. Az `abevjava_start` szkript csak Terminalból, a saját mappájából indítva működik.
- **Java 11 vagy újabb:** a NAV indítószkriptjei `--add-modules=java.se.ee` kapcsolóval futnak, ezzel Java 11-től el sem indul a program. A NAV csak Java 8-at támogat.

## 1. Java 8 telepítése

Töltsd le az Oracle Java 8-at a [java.com](https://www.java.com/download/) oldalról (macOS, ARM64). Ez:
- natív arm64-es,
- a 8u491-es verziótól újra tartalmazza a JavaFX-et is (a 8u451-es és a 8u491 előtti verziókból hiányzott),
- ide települ: `/Library/Internet Plug-Ins/JavaAppletPlugin.plugin/Contents/Home`.

A Java 8 frissítései néhány havonta lejárnak. Ha a Java jelez, frissíts a java.com-ról; az útvonal nem változik.

## 2. ÁNYK telepítése vagy frissítése

Töltsd le a keretprogramot (`abevjava_install.jar`) a [NAV oldaláról](https://nav.gov.hu/nyomtatvanyok/letoltesek/nyomtatvanykitolto_programok/nyomtatvany_apeh/keretprogramok/AbevJava).

**Meglévő telepítés frissítése** (ezt próbáltam ki): a telepítő a `~/.abevjava/abevjavapath.cfg` fájlból tudja, hol van a program, és a bevallásokat, beállításokat nem bántja. Előtte érdemes menteni a telepítési mappát.

```bash
cd ~ && "/Library/Internet Plug-Ins/JavaAppletPlugin.plugin/Contents/Home/bin/java" -jar ~/Downloads/abevjava_install.jar -s
```

**Új telepítés** (a NAV Linuxos leírása szerint): indítsd grafikus módban, `-s` nélkül.

```bash
cd ~ && "/Library/Internet Plug-Ins/JavaAppletPlugin.plugin/Contents/Home/bin/java" -jar ~/Downloads/abevjava_install.jar
```

- A felajánlott `/usr/share/abevjava` helyett adj meg egy saját mappát, pl. `/Users/<felhasználónév>/abevjava`. A `/usr/share` macOS-en nem írható.
- Pipáld be a „Felhasználói beállítások elvégzése” lehetőséget.

## 3. Indító app létrehozása

A [`make-anyk-app.sh`](make-anyk-app.sh) létrehozza az `/Applications/ÁNYK.app`-ot:

```bash
bash make-anyk-app.sh
```

Az app Finderből, Spotlightból és a Dockról is indítható. Ugyanazt csinálja, mint a NAV `abevjava_start` szkriptje, de:
- a telepítés helyét a `~/.abevjava/abevjavapath.cfg` fájlból olvassa, és abba a mappába lép;
- mindig a Java 8-at használja, akkor is, ha később újabb Java kerül a gépre;
- előbb lefuttatja a `boot.jar`-t, ami feltelepíti az ÁNYK által letöltött keretprogram-frissítéseket;
- a Dockban „ÁNYK” néven, a NAV ikonjával jelenik meg;
- a kimenetet a `~/Library/Logs/ANYK-launcher.log` fájlba írja, és hibaablakot mutat, ha nem talál Javát vagy ÁNYK-t.

## 4. Nyomtatványok és beküldés

- Nyomtatványok és súgók: az ÁNYK-ban **Szerviz → Frissítések**.
- Bejelentkezési mód: **Szerviz → Beállítások → Működés**, és válaszd ezek egyikét: „DÁP mobilalkalmazással”, „Ügyfélkapu+ hitelesítő alkalmazással” vagy „Ügyfélkapu+ e-mailes kóddal”. Ezekhez nem kell JavaFX. A „KAÜ portál használatával” módot a NAV szerint 8u451-es Java óta nem lehet használni.
- Éles beküldés előtt próbáld ki a **09TESZT** nyomtatvánnyal. Arra mindig elutasító nyugta jön, ez így normális.

## Hibaelhárítás

- Ha az app nem indul, nézd meg a `~/Library/Logs/ANYK-launcher.log` fájlt. Az elején látszik a Java és az ÁNYK verziója.
- A telepítési mappában lévő `abevjava.app`-ot ne használd, az a NAV üres váza.
