#!/bin/sh
# Instalator ADS-B Dash (https://github.com/SP0DZ/adsb-dash).
#   sudo sh install.sh            # instalacja albo aktualizacja
#   sudo sh install.sh uninstall  # odinstalowanie
# Zmienne: ADSB_PORT (domyslnie 80), ADSB_VERSION (domyslnie latest), ADSB_DB=1 (dodaj baze samolotow bez pytania),
# ADSB_URL (inny adres plikow wydania).
set -eu

REPO="SP0DZ/adsb-dash"
BIN="/usr/local/bin/adsb-dash"
CFGDIR="/etc/adsb-dash"
UNITS="/etc/systemd/system"
HELPER="/usr/local/sbin/adsb-dash-position"
READSB="/etc/default/readsb"
DB="/usr/local/share/readsb-db/aircraft.csv.gz"
CRON="/etc/cron.weekly/readsb-db"
PORT="${ADSB_PORT:-80}"
VER="${ADSB_VERSION:-latest}"
CMD="${1:-install}"

say() { printf '%s\n' "$*"; }
die() { printf 'BLAD: %s\n' "$*" >&2; exit 1; }
ask() { # tak/nie, domyslnie nie; bez terminala zwraca nie
  [ -t 0 ] || return 1
  printf '%s [t/N] ' "$1"; read -r a || return 1
  case "$a" in [tTyY]*) return 0 ;; *) return 1 ;; esac
}

[ "$(id -u)" = 0 ] || die "uruchom jako root: sudo sh install.sh"
case "$PORT" in ''|*[!0-9]*) die "ADSB_PORT musi byc liczba" ;; esac

if [ "$CMD" = uninstall ]; then
  systemctl disable --now adsb-dash adsb-dash-position.path 2>/dev/null || true
  rm -f "$BIN" "$HELPER" "$UNITS/adsb-dash.service" "$UNITS/adsb-dash-position.path" "$UNITS/adsb-dash-position.service"
  systemctl daemon-reload 2>/dev/null || true
  say "Usunieto program i uslugi. Ustawien readsb nie zmieniam."
  [ ! -e "$CRON" ] || say "Baza samolotow dla readsb zostaje i dalej sie odswieza: $CRON"
  if ask "Usunac takze ustawienia i zebrane dane ($CFGDIR, /var/lib/adsb-dash)?"; then
    rm -rf "$CFGDIR" /var/lib/adsb-dash /var/lib/private/adsb-dash; userdel adsb-dash 2>/dev/null || true; say "Usunieto."
  else say "Zostawiono $CFGDIR i /var/lib/adsb-dash."; fi
  exit 0
fi
[ "$CMD" = install ] || die "nieznane polecenie: $CMD (install albo uninstall)"

for c in curl sha256sum systemctl awk sed; do command -v "$c" >/dev/null || die "potrzebny jest $c"; done

if [ -n "${ADSB_URL:-}" ]; then U="$ADSB_URL"
elif [ "$VER" = latest ]; then U="https://github.com/$REPO/releases/latest/download"
else U="https://github.com/$REPO/releases/download/$VER"; fi
fetch() { curl -fsSL "$U/$1" -o "$tmp/$1" || die "nie udalo sie pobrac: $U/$1"; }

case "$(uname -m)" in
  aarch64|arm64) A=linux-arm64 ;;
  armv6l|armv7l|arm) A=linux-armv6 ;;
  x86_64|amd64) A=linux-amd64 ;;
  *) die "nieznany procesor: $(uname -m)" ;;
esac

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
say "Pobieram wersje $VER dla $A ..."
fetch SHA256SUMS
for f in "adsb-dash-$A" adsb-dash.service adsb-dash-position adsb-dash-position.path adsb-dash-position.service readsb-db.cron config.example.toml; do
  fetch "$f"
  want="$(awk -v f="$f" '$2=="*"f||$2==f{print $1}' "$tmp/SHA256SUMS")"
  [ -n "$want" ] || die "brak sumy dla $f w SHA256SUMS"
  [ "$(sha256sum "$tmp/$f" | awk '{print $1}')" = "$want" ] || die "suma SHA-256 dla $f sie nie zgadza - pobranie odrzucone"
done

if [ -e "$BIN" ] && [ -e "$CFGDIR/config.toml" ]; then
  say "Aktualizacja, ustawienia z $CFGDIR/config.toml zostaja."
else
  if [ ! -e /run/readsb/aircraft.json ]; then
    say "Uwaga: nie ma pliku /run/readsb/aircraft.json. Dashboard czyta dane z readsb, wiec readsb musi dzialac."
    say "Gdy Twoje dane sa gdzie indziej, wpisz katalog w $CFGDIR/config.toml, pole source."
  fi
  if command -v ss >/dev/null 2>&1 && ss -ltn 2>/dev/null | grep -q ":$PORT "; then
    say "Uwaga: cos juz nasluchuje na porcie $PORT, np. lighttpd z tar1090."
    ask "Instalowac mimo to na porcie $PORT?" || die "Przerwano. Wybierz inny port: sudo ADSB_PORT=8080 sh install.sh"
  fi
fi

install -d "$CFGDIR"
FRESH=0
if [ ! -e "$CFGDIR/config.toml" ]; then
  FRESH=1
  sed "s/^listen = \":80\"/listen = \":$PORT\"/" "$tmp/config.example.toml" > "$CFGDIR/config.toml"
fi
# Wlasny uzytkownik bez logowania. Moze zapisac tylko config.toml (ekran Ustawienia) i swoje dane.
systemctl stop adsb-dash 2>/dev/null || true
grep -q '^adsb-dash:' /etc/passwd || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin adsb-dash
# Haslo do Ustawien: gdy nie ma go w pliku, losujemy i pokazujemy na koncu.
PASS=""
if ! grep -Eq '^[[:space:]]*password[[:space:]]*=' "$CFGDIR/config.toml"; then
  grep -Eq '^[[:space:]]*\[control\]' "$CFGDIR/config.toml" || printf '\n[control]\n' >> "$CFGDIR/config.toml"
  PASS=new; sed -i '/^[[:space:]]*\[control\]/a password = ""' "$CFGDIR/config.toml"
elif [ "$FRESH" = 1 ]; then PASS=new; fi
if [ -n "$PASS" ]; then
  PASS="$(tr -dc 'a-hjkmnp-z2-9' < /dev/urandom | head -c 12)"
  sed -i "s/^\([[:space:]]*password[[:space:]]*=[[:space:]]*\)\"\"/\1\"$PASS\"/" "$CFGDIR/config.toml"
fi
chown -R adsb-dash:adsb-dash "$CFGDIR"
chmod 750 "$CFGDIR"; chmod 640 "$CFGDIR/config.toml"
install -m 755 "$tmp/adsb-dash-$A" "$BIN"
install -m 644 "$tmp/adsb-dash.service" "$UNITS/adsb-dash.service"
# Polozenie z Ustawien wpisuje do readsb osobny skrypt roota, bo dashboard nie ma do tego praw.
if [ -e "$READSB" ]; then
  install -m 755 "$tmp/adsb-dash-position" "$HELPER"
  install -m 644 "$tmp/adsb-dash-position.path" "$tmp/adsb-dash-position.service" "$UNITS/"
fi
systemctl daemon-reload
[ ! -e "$READSB" ] || systemctl enable -q --now adsb-dash-position.path
# Rejestracje, typy i wlasciciele samolotow: readsb zna je dopiero z baza.
if [ -e "$READSB" ] && ! grep -v '^[[:space:]]*#' "$READSB" | grep -q -e '--db-file' && grep -q '^DECODER_OPTIONS="' "$READSB"; then
  if [ "${ADSB_DB:-}" = 1 ] || ask "Dodac do readsb baze samolotow (typ, rejestracja, wlasciciel)? readsb uruchomi sie od nowa."; then
    say "Pobieram baze samolotow ..."
    if sh "$tmp/readsb-db.cron" && [ -s "$DB" ]; then
      [ ! -d /etc/cron.weekly ] || install -m 755 "$tmp/readsb-db.cron" "$CRON"
      cp -p "$READSB" "$READSB.przed-adsb-dash"
      sed -i "s|^DECODER_OPTIONS=\"|DECODER_OPTIONS=\"--db-file $DB --db-file-lt |" "$READSB"
      systemctl restart readsb || true; sleep 3
      if systemctl is-active --quiet readsb; then say "readsb ma baze samolotow."
      else cp -p "$READSB.przed-adsb-dash" "$READSB"; systemctl restart readsb || true; say "readsb nie przyjal bazy, wrocily stare ustawienia."; fi
    else say "Nie udalo sie pobrac bazy, readsb bez zmian."; fi
  fi
fi
systemctl enable -q adsb-dash
systemctl restart adsb-dash
sleep 3
systemctl is-active --quiet adsb-dash || die "usluga nie wstala. Sprawdz: journalctl -u adsb-dash"

ip="$(hostname -I 2>/dev/null | tr ' ' '\n' | awk '/^[0-9.]+$/ { if ($0 !~ /^100\./) { print; exit } }')"; [ -n "$ip" ] || ip="ADRES-STACJI" # adres domowy, a nie Tailscale
port="$(sed -n 's/^listen = ".*:\([0-9]*\)".*/\1/p' "$CFGDIR/config.toml")"
host="http://$ip"; [ "${port:-80}" = 80 ] || host="$host:$port"
say "Gotowe, wersja $("$BIN" -version). Dashboard dziala na: $host"
if [ -n "$PASS" ]; then say "Ustawienia: $host/login, haslo: $PASS (zmienisz je na tym ekranie)"; fi
