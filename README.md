# packaging — pakiety hpm dla HackerOS

Trzy pakiety [hpm](https://github.com/HackerOS-Linux-System/HackerOS-Package-Manager), każdy w
swoim katalogu (= jeden pakiet, `info.hk` w korzeniu katalogu):

| katalog | pakiet | co to jest |
|---|---|---|
| [`cosmic/`](cosmic/README.md) | `cosmic` | środowisko COSMIC (System76), budowane ze źródeł `cosmic-epoch` |
| [`wren/`](wren/README.md) | `wren` | interpreter Wren (wren-console, pinowany commit) — następca `HackerOS/tools/wren/install-wren.sh` |
| [`dirt/`](dirt/README.md) | `dirt` | **Dirt** = [wren-package](https://github.com/joshgoebel/wren-package) (menedżer pakietów dla Wren: `package.wren`, `wren_modules/`) + launcher `dirt` |

`hpm install` pobiera **repozytorium git pakietu**, więc żeby `hpm install wren dirt cosmic`
działało, każdy katalog musi trafić do własnego repozytorium (np. `HackerOS-Linux-System/wren`,
`.../dirt`, `.../cosmic`) i być wpisany do `repo/repo.json` w repozytorium hpm
(w tym archiwum wpisy dla `wren` i `dirt` są już dodane). Do tego czasu każdy pakiet można
testować lokalnie: `hpm dev ./wren`, `hpm dev ./dirt`, `hpm dev ./cosmic`.

```sh
hpm install wren dirt      # interpreter + menedżer pakietów
dirt install               # w projekcie z package.wren: klonuje std do wren_modules/
```

## Bez hpm (CI, kontenery)

Skrypty pakietów działają samodzielnie — hpm uruchamia dokładnie te same:

```sh
git clone --depth 1 https://github.com/HackerOS-Linux-System/packaging.git
sh packaging/wren/scripts/build-wren.sh --prefix /usr/local   # git + make + gcc, ~10 s
sh packaging/dirt/scripts/build-dirt.sh --prefix /usr/local
```

## Format pakietu — ograniczenia, które tu uwzględniono

Wynikają z kodu hpm (`source-code/`), a nie z domysłów:

* **Hooki tylko w Wren** (`hooks/*.wren`, moduł `hpm`; pliki `.sh` są odrzucane) i bez dostępu do
  powłoki/`io`/`os`. Mogą pisać wyłącznie w katalogu pakietu (store), `/tmp` i ścieżkach z
  `sandbox.filesystem` (literalnych — bez `~`/`$HOME`).
* **`build.toml` ma płaski parser**: tablice w jednej linii, polecenia bez przecinków i bez
  zagnieżdżonych cudzysłowów, brak obsługi sekcji `[env]`. Dlatego logika budowania siedzi w
  `scripts/*.sh`, a `commands` to jedno proste polecenie.
* `type = "build"`: polecenia idą w katalogu sklonowanego repo pakietu; `output` to katalog,
  który trafia do `contents/`.

## Testy

```sh
packaging/dirt/tests/e2e.sh                                   # prawdziwy wren-package + lokalne repo git
WREN_STD=../wren-std packaging/tests/hook-harness/run-hook.sh cosmic post-install  # hook z atrapą `hpm` (potrzebuje klonu wren-std)
packaging/tests/hook-harness/run-hook.sh wren post-install <store>
```

Atrapa `hpm` (`tests/hook-harness/hpm/hpm.wren`) sprawdza składnię i logikę hooków; **nie** jest
piaskownicą — politykę ścieżek egzekwuje dopiero prawdziwy hpm.

## Co zmieniono względem poprzedniej wersji tego archiwum

Pakiet `cosmic` leżał w korzeniu — teraz jest w `cosmic/` i został naprawiony (szczegóły w
[cosmic/README.md](cosmic/README.md)): hooki w Wren zamiast `.sh`, poprawny `build.toml`,
poprawne wywołanie `just install`, spójna wersja. Dodano `wren/`, `dirt/` (opakowanie wren-package) i `tests/`.
