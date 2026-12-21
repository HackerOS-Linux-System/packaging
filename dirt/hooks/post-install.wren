import "hpm" for Hpm

var store = Hpm.storePath
var needed = ["bin/dirt", "lib/dirt/VERSION", "lib/dirt/wren-package/wren-package.wren"]
var missing = needed.where {|f| !Hpm.isFile(Hpm.join(store, f)) }.toList
if (!missing.isEmpty) {
  Hpm.warn("brakuje plików pakietu: %(missing.join(", ")) (hpm doctor / hpm repair)")
} else {
  Hpm.log("dirt %(Hpm.pkgVersion) (wren-package) zainstalowany")
}

if (Hpm.which("wren") == null) {
  Hpm.warn("nie znaleziono `wren` w PATH - zainstaluj: hpm install wren (zależność pakietu)")
}
if (Hpm.which("git") == null) {
  Hpm.warn("nie znaleziono `git` - Dirt pobiera pakiety przez git")
}
Hpm.log("Start:  dirt init  &&  dirt install")
