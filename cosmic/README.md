# hpm: `cosmic`

Pakiet HPM dla **COSMIC** — środowiska graficznego System76 (projekt „Epoch"), budowanego ze źródeł
[`pop-os/cosmic-epoch`](https://github.com/pop-os/cosmic-epoch). To pełne środowisko (kompozytor,
panel, launcher, ustawienia, pliki, …), nie pojedyncza aplikacja.

```sh
hpm dev ./cosmic            # lokalnie, bez rejestracji w indeksie
hpm install cosmic          # po wypchnięciu katalogu jako własnego repo i wpisie w repo.json
```

## Wersja

Pakiet buduje tag **`epoch-1.0.15`** (zweryfikowany w upstreamie) i ma `version 1.0.15` w `info.hk` —
README wcześniej mówił o `epoch-1.4.0`, co nie zgadzało się z `build.toml`. Upstream ma już nowsze
tagi (m.in. `epoch-1.12.0`). Podbicie: `COSMIC_TAG` w `scripts/build-cosmic.sh` + `version` w `info.hk`
(nowszego tagu nie testowano).

## Co zostało naprawione w tej wersji

1. **Hooki w Wren.** Stare `hooks/*.sh` hpm odrzuca (hooki są tylko `.wren`). Poza tym pisały do
   `~/.local/share/wayland-sessions`, czego sandbox hooków nie dopuszcza (zapis tylko w store, `/tmp`
   i literalnych ścieżkach z `sandbox.filesystem`). Nowy `post-install.wren` generuje w store:
   `bin/start-cosmic` (ustawia `PATH` i `XDG_DATA_DIRS` na store — bez tego `cosmic-session` nie
   znalazłby swoich komponentów) i `share/wayland-sessions/cosmic.desktop`.
2. **`build.toml` parsowalny przez hpm.** Parser jest płaski: wieloliniowe tablice, `[env]` i
   `\"` w poleceniach nie działały. Logika jest w `scripts/build-cosmic.sh`; zależności zostały
   tylko w `info.hk` (hpm bierze je stamtąd).
3. **Poprawne wywołanie `just`.** Było `just rootdir=... install`, a w justfile upstreamu
   `rootdir` i `prefix` to parametry *pozycyjne* recepty `install` (`just install <rootdir> <prefix>`).
   Wynik instalowany jest z `prefix=/usr` i przenoszony do `bin/` + `share/` w korzeniu stagingu,
   bo tego oczekuje `info.hk` (`bins.*` → `bin/...`).
4. `CARGO_NET_GIT_FETCH_WITH_CLI=true` jest eksportowane w skrypcie (sekcja `[env]` była ignorowana).

## Integracja z ekranem logowania

hpm nie dotyka ścieżek systemowych. Po instalacji hook wypisuje gotową komendę:

```sh
sudo cp ~/.hackeros/hpm/store/cosmic/<wersja>/share/wayland-sessions/cosmic.desktop /usr/share/wayland-sessions/
```

albo uruchom z TTY: `~/.hackeros/hpm/store/cosmic/<wersja>/bin/start-cosmic`.
`pre-remove.wren` tylko ostrzega (aktywna sesja COSMIC, ręczna kopia w `/usr/share`).

## Sandbox wyłączony

`sandbox.disabled => true` — COSMIC jest kompozytorem Wayland (potrzebuje `/dev/dri`, logind/seatd,
gniazd Wayland/DBus). `sandbox.network => true` jest potrzebne do `git clone` submodułów i crate'ów.
Budowa: 30–90+ min i kilka GB.

## Ograniczenia

Nie zbudowano tu COSMIC (brak GPU/zasobów w środowisku, w którym przygotowano zmiany). Sprawdzono:
format `info.hk`/`build.toml` względem kodu hpm, tag i recepty `just` w upstreamie, składnię i logikę
hooków (atrapa `hpm`, `tests/hook-harness`) oraz składnię wygenerowanego launchera. Przed użyciem
produkcyjnym: `hpm dev ./cosmic` na docelowej maszynie.
