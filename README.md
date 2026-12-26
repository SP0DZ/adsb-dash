# ADS-B Dash

**Dashboard dla odbiornika ADS-B z readsb: jeden program w Go, bez serwera WWW, PHP i npm.**
_Dashboard for an ADS-B receiver running readsb: a single Go program, no web server, PHP or npm._

![Radar](docs/radar.png)

## Co to jest / What it is

**PL:**

- **Radar** z samolotami, które słyszy Twoja antena, ze śladami lotu i zasięgiem z ostatniej doby. Kolor mówi, czy samolot się wznosi, zniża, czy leci poziomo.
- **Najbliższy samolot** zawsze na górze, z kompasem i wysokością nad horyzontem: wiadomo, gdzie patrzeć.
- **Okno samolotu:** skąd i dokąd leci, typ, rejestracja, przebieg wysokości. Mapa może śledzić wybrany samolot.
- **Trasy z 24 h:** wszystkie przeloty z ostatniej doby na jednej mapie, kolor to wysokość.
- **Alarm** przy kodach 7500, 7600 i 7700.
- **Statystyki** od doby do roku: samoloty, wiadomości, zasięg w 16 kierunkach, linie lotnicze, kraje oraz stan odbiornika z podpowiedzią do wzmocnienia.
- **Ustawienia na hasło:** znak, miejscowość i położenie stacji z celownikiem na mapie. Położenie przechodzi też do readsb.
- **Pomoc** na stronie, do wydrukowania. Działa na telefonie i dużym ekranie. Cztery języki: polski, angielski, niemiecki, szwedzki.

**EN:**

- **Radar** with the aircraft your antenna hears, their tracks and the range of the last 24 hours. The colour shows whether an aircraft is climbing, descending or level.
- **The nearest aircraft** is always at the top, with a compass and elevation, so you know where to look.
- **Aircraft window:** origin and destination, type, registration, altitude profile. The map can follow a chosen aircraft.
- **24 h tracks:** every flight of the last day on one map, coloured by altitude.
- **Alert** for squawks 7500, 7600 and 7700.
- **Statistics** from a day to a year: aircraft, messages, range in 16 directions, airlines, countries, and the receiver state with advice on gain.
- **Settings behind a password:** callsign, town and station position with a crosshair on a map. The position is passed on to readsb.
- **Help** built in and printable. Works on a phone and on a large screen. Four languages: Polish, English, German, Swedish.

| Samoloty / Aircraft | Statystyki / Statistics |
|---|---|
| ![Samoloty](docs/aircraft.png) | ![Statystyki](docs/state.png) |

| Okno samolotu / Aircraft window | Mapa OSM / OSM map |
|---|---|
| ![Okno](docs/plane.png) | ![Mapa OSM](docs/osm.png) |

| Trasy z 24 h / 24 h tracks | Położenie stacji / Station position |
|---|---|
| ![Trasy](docs/trails.png) | ![Położenie](docs/set-place.png) |

| Pomoc / Help |
|---|
| ![Pomoc](docs/help-topic.png) |

<img src="docs/phone.png" width="260" alt="Telefon / Phone">

_Zrzuty pochodzą z trybu demo, loty są zmyślone. Mapy: © OpenStreetMap. / Screenshots come from the demo mode, the flights are made up. Maps: © OpenStreetMap._

## Wymagania / Requirements

- Linux (arm64, armv6/armv7, amd64), `systemd`, `curl`.
- [readsb](https://github.com/wiedehopf/readsb) zapisujący dane w `/run/readsb`. / writing its data to `/run/readsb`.
- Mapa RADAR (sam zarys) obejmuje Polskę i okolice; mapa OSM działa wszędzie. / The RADAR map (outline only) covers Poland and its surroundings; the OSM map works everywhere.

## Instalacja / Install

```sh
curl -fsSLO https://github.com/SP0DZ/adsb-dash/releases/latest/download/install.sh
less install.sh          # przejrzyj zanim uruchomisz / review before running
sudo sh install.sh
```

Inny port, np. gdy na 80 działa tar1090 / a different port, e.g. when tar1090 uses 80: `sudo ADSB_PORT=8080 sh install.sh`

**PL:** Instalator rozpoznaje procesor, sprawdza sumy SHA-256 i nie nadpisuje istniejącego `config.toml`. Jeśli readsb nie ma bazy samolotów (typ, rejestracja, właściciel), pyta, czy ją dodać. Na końcu wypisuje wylosowane hasło do Ustawień.

**EN:** The installer detects the CPU, verifies the SHA-256 sums and never overwrites an existing `config.toml`. If readsb has no aircraft database (type, registration, owner), it asks whether to add one. At the end it prints a random password for Settings.

**PL:** Podgląd widzi każdy, kto otworzy stronę, razem z położeniem stacji. Ustawienia wymagają hasła i domyślnie działają tylko z sieci lokalnej (oraz przez Tailscale). Bez logowania adres stacji otwiera podgląd (`/public`). Aby się zalogować, dopisz do adresu `/login`; tę nazwę możesz zmienić w Ustawieniach. Program działa jako osobny użytkownik bez praw roota. Gdy zapiszesz nowe położenie, mały skrypt systemowy wpisuje je do `/etc/default/readsb` i uruchamia readsb od nowa. Strona używa HTTP bez szyfrowania.

**EN:** Anyone who opens the page can view it, including the station position. Settings need a password and by default work only from the local network (and over Tailscale). Without signing in, the station address opens the view (`/public`). To sign in, add `/login` to the address; you can change this name in Settings. The program runs as its own user without root rights. When you save a new position, a small system script writes it to `/etc/default/readsb` and restarts readsb. The page uses plain HTTP.

### Zdjęcia samolotów / Aircraft photos

**PL:** Program umie pokazać zdjęcie samolotu z [Planespotters.net](https://www.planespotters.net/photo/api), ale domyślnie jest to wyłączone: ich API chwilowo nie przyjmuje nowych użytkowników. Włącz zdjęcia w Ustawieniach tylko wtedy, gdy już z niego korzystasz i akceptujesz jego zasady.

**EN:** The program can show an aircraft photo from [Planespotters.net](https://www.planespotters.net/photo/api), but this is off by default: their API is temporarily not available to new users. Turn photos on in Settings only if you already use the API and accept its terms.

## Klawisze / Keys

`R` radar · `N` samoloty / aircraft · `S` statystyki / statistics · `U` ustawienia / settings · `H` pomoc / help · `O` credits · `+` `-` zoom · `←` `→` okres / period · `M` mapa / map · `T` trasy z 24 h / 24 h tracks · `C` powrót do stacji / back to the station

## Aktualizacja i odinstalowanie / Update and uninstall

Pobierz `install.sh` jeszcze raz, jak wyżej. / Download `install.sh` again, as above.

```sh
sudo sh install.sh            # aktualizuje, zachowuje config.toml / updates, keeps config.toml
sudo sh install.sh uninstall  # usuwa program; pyta o ustawienia i dane / removes the program; asks about settings and data
```

## Demo

- **Windows:** pobierz `adsb-dash-windows-amd64.exe` z [wydań](https://github.com/SP0DZ/adsb-dash/releases/latest) i uruchom w terminalu / download it from the releases and run in a terminal: `.\adsb-dash-windows-amd64.exe -demo`
- **Linux:** `./adsb-dash-linux-amd64 -demo`

Otwórz / open `http://localhost:8080`. Dane są zmyślone / the data is made up.

## Licencja / License

Program darmowy do użytku na własnej stacji; bez rozpowszechniania i przeróbek. Zobacz [LICENSE](LICENSE).
Free to use on your own station; no redistribution or modification. See [LICENSE](LICENSE).

---

Autor / author: SP0DZ, **[FM Poland](https://fm-poland.pl)**
