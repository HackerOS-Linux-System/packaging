import "hpm" for Hpm

var store = Hpm.storePath
var binDir = Hpm.join(store, "bin")
var sessionDir = Hpm.join(store, "share/wayland-sessions")
var launcher = Hpm.join(binDir, "start-cosmic")
var desktop = Hpm.join(sessionDir, "cosmic.desktop")

if (!Hpm.isFile(Hpm.join(binDir, "cosmic-session"))) {
  Hpm.warn("brak %(binDir)/cosmic-session - instalacja wygląda na niekompletną (hpm doctor)")
}

Hpm.mkdir(binDir)
Hpm.mkdir(sessionDir)

var script = "#!/bin/sh\n" +
  "# Wygenerowane przez hook post-install pakietu cosmic %(Hpm.pkgVersion) (hpm).\n" +
  "STORE=\"%(store)\"\n" +
  "export PATH=\"$STORE/bin:$PATH\"\n" +
  "export XDG_DATA_DIRS=\"$STORE/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}\"\n" +
  "export XDG_SESSION_TYPE=wayland\n" +
  "export XDG_CURRENT_DESKTOP=COSMIC\n" +
  "export XDG_SESSION_DESKTOP=COSMIC\n" +
  "exec \"$STORE/bin/cosmic-session\" \"$@\"\n"
Hpm.write(launcher, script)
Hpm.chmod(launcher, 493)   // 0755

var entry = "[Desktop Entry]\n" +
  "Name=COSMIC\n" +
  "Comment=COSMIC Desktop Environment (Epoch %(Hpm.pkgVersion)) - installed via hpm\n" +
  "Exec=%(launcher)\n" +
  "Type=Application\n" +
  "DesktopNames=COSMIC\n"
Hpm.write(desktop, entry)

Hpm.log("COSMIC %(Hpm.pkgVersion) zainstalowany w %(store)")
Hpm.log("Aby sesja pojawiła się na ekranie logowania, skopiuj wpis jednorazowo:")
Hpm.log("  sudo cp %(desktop) /usr/share/wayland-sessions/")
Hpm.log("Albo uruchom ręcznie z TTY:  %(launcher)")
