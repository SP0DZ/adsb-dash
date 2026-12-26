# ADS-B Dash

**Dashboard dla odbiornika ADS-B z readsb: jeden program w Go, bez serwera WWW, PHP i npm.**
_Dashboard for an ADS-B receiver running readsb: a single Go program, no web server, PHP or npm._

![Radar](docs/radar.png)

> **PL:** Projekt w budowie. Pierwsze wydanie do pobrania pojawi się w zakładce [Releases](https://github.com/SP0DZ/adsb-dash/releases).
> **EN:** Work in progress. The first download will appear under [Releases](https://github.com/SP0DZ/adsb-dash/releases).

## Co to jest / What it is

**PL:**

- **Radar** z samolotami, które słyszy Twoja antena, ze śladami lotu i zasięgiem z ostatniej doby. Kolor mówi, czy samolot się wznosi, zniża, czy leci poziomo.
- **Najbliższy samolot** zawsze na górze, z kompasem i wysokością nad horyzontem: wiadomo, gdzie patrzeć.
- **Okno samolotu:** skąd i dokąd leci, zdjęcie, typ, rejestracja, przebieg wysokości. Mapa może śledzić wybrany samolot.
- **Alarm** przy kodach 7500, 7600 i 7700.
- **Statystyki** od doby do roku: samoloty, wiadomości, zasięg w 16 kierunkach, linie lotnicze, kraje oraz stan odbiornika z podpowiedzią do wzmocnienia.
- Działa na telefonie i dużym ekranie. Cztery języki: polski, angielski, niemiecki, szwedzki.

**EN:**

- **Radar** with the aircraft your antenna hears, their tracks and the range of the last 24 hours. The colour shows whether an aircraft is climbing, descending or level.
- **The nearest aircraft** is always at the top, with a compass and elevation, so you know where to look.
- **Aircraft window:** origin and destination, photo, type, registration, altitude profile. The map can follow a chosen aircraft.
- **Alert** for squawks 7500, 7600 and 7700.
- **Statistics** from a day to a year: aircraft, messages, range in 16 directions, airlines, countries, and the receiver state with advice on gain.
- Works on a phone and on a large screen. Four languages: Polish, English, German, Swedish.

| Samoloty / Aircraft | Statystyki / Statistics |
|---|---|
| ![Samoloty](docs/aircraft.png) | ![Statystyki](docs/state.png) |

| Okno samolotu / Aircraft window | Mapa OSM / OSM map |
|---|---|
| ![Okno](docs/plane.png) | ![Mapa OSM](docs/osm.png) |

<img src="docs/phone.png" width="260" alt="Telefon / Phone">

_Zrzuty pochodzą z trybu demo, loty są zmyślone. Mapy: © OpenStreetMap. / Screenshots come from the demo mode, the flights are made up. Maps: © OpenStreetMap._

## Wymagania / Requirements

- Linux (arm64, armv6/armv7, amd64), `systemd`
- [readsb](https://github.com/wiedehopf/readsb)

## Klawisze / Keys

`R` radar · `N` samoloty / aircraft · `S` statystyki / statistics · `O` credits · `+` `-` zoom · `←` `→` okres / period · `M` mapa / map · `C` powrót do stacji / back to the station

## Licencja / License

Program darmowy do użytku na własnej stacji; bez rozpowszechniania i przeróbek. Zobacz [LICENSE](LICENSE).
Free to use on your own station; no redistribution or modification. See [LICENSE](LICENSE).

---

Autor / author: SP0DZ, **[FM Poland](https://fm-poland.pl)**
