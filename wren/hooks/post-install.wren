import "hpm" for Hpm

var wren = Hpm.join(Hpm.storePath, "bin/wren")
if (!Hpm.isFile(wren)) {
  Hpm.warn("brak %(wren) - instalacja wygląda na niekompletną (hpm doctor)")
} else {
  var r = Hpm.capture(wren, ["-e", "System.print(\"ok\")"])
  if (r[0] == 0 && r[1].trim() == "ok") {
    var v = Hpm.capture(wren, ["-v"])
    Hpm.log("%(v[1].trim()) działa")
  } else {
    Hpm.warn("%(wren) nie przeszedł testu uruchomienia (kod %(r[0]))")
  }
}

var path = Hpm.env("PATH")
var localBin = Hpm.join(Hpm.home, ".local/bin")
if (path != null && !path.contains(localBin)) {
  Hpm.warn("%(localBin) nie ma w PATH - dodaj go, żeby `wren` był widoczny w powłoce")
}
