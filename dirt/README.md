# hpm: `dirt` — menedżer pakietów dla Wren (wren-package)

**Dirt** to [`wren-package`](https://github.com/joshgoebel/wren-package) Josha Goebela („Dirt simple
package management" dla projektów wren-console), zapakowany dla hpm razem z cienkim launcherem `dirt`.
Pakiet pobiera upstream z przypiętego tagu **v0.2.0** (`scripts/build-dirt.sh`; zmiana: `WREN_PACKAGE_TAG`
i `VERSION`), nie zawiera własnej reimplementacji.

```sh
hpm install wren dirt
dirt init                 # package.wren z zależnością od std
dirt install              # klonuje zależności do wren_modules/
dirt list                 # pokazuje zależności
```

## Jak to działa

Projekt opisuje zależności w `package.wren`:

```wren
import "wren-package" for WrenPackage, Dependency

class Package is WrenPackage {
  construct new() {}
  name { "moj-projekt" }
  dependencies {
    return [
      Dependency.new("std", "v1.0.0", "https://github.com/HackerOS-Linux-System/wren-std.git")
    ]
  }
}

Package.new().default()
```

`dirt install` = `wren package.wren install`: dla każdej zależności `git clone <url> wren_modules/<nazwa>` i
`git checkout --detach <ref>` (ref = tag, `HEAD` albo sha). wren-console ładuje potem
`import "std/sys"` z `wren_modules/std/sys.wren`.

Launcher robi dodatkowo trzy rzeczy: znajduje interpreter (`$DIRT_WREN`, `wren` z PATH, `/usr/local/bin`,
`~/.local/bin`), podpina wren-package symlinkiem do `./wren_modules/wren-package` (upstream zaleca klon
do `~/wren_modules`, co nie działa dla projektów poza `$HOME`, np. w kontenerach CI) i uruchamia
`package.wren`.

## Ograniczenia upstreamu (v0.2.0), które dziedziczymy

* brak lockfile — „przypięciem” jest tylko ref w `Dependency` (używaj tagów albo sha),
* brak zależności przechodnich i rozwiązywania konfliktów,
* zainstalowany pakiet jest pomijany („already installed”): by zmienić wersję, usuń `wren_modules/<nazwa>`,
* po nieudanej instalacji (np. nieistniejący tag) zostaje sklonowany katalog — usuń go przed ponowną próbą.

## Bez hpm

```sh
sh scripts/build-dirt.sh --prefix /usr/local     # git; instaluje bin/dirt i lib/dirt/
```

## Testy

`tests/e2e.sh` — składa pakiet i przechodzi cały scenariusz na prawdziwym wren-package z lokalnymi
repozytoriami git (init, install, tagi, pomijanie zainstalowanych, zmiana wersji, błędy).
Offline: `WREN_PACKAGE_URL=/lokalny/klon-wren-package tests/e2e.sh`.

## Sandbox wyłączony

`sandbox.disabled => true`: Dirt zapisuje w katalogu projektu użytkownika i woła `git`.
