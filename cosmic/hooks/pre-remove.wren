import "hpm" for Hpm

if (Hpm.env("XDG_SESSION_DESKTOP") == "COSMIC" || Hpm.env("XDG_CURRENT_DESKTOP") == "COSMIC") {
  Hpm.warn("wygląda na to, że usuwasz cosmic z wnętrza aktywnej sesji COSMIC - wyloguj się najpierw")
}

if (Hpm.exists("/usr/share/wayland-sessions/cosmic.desktop")) {
  Hpm.warn("/usr/share/wayland-sessions/cosmic.desktop nadal istnieje (kopia ręczna)")
  Hpm.warn("hpm nie dotyka ścieżek systemowych - usuń go sam:  sudo rm -f /usr/share/wayland-sessions/cosmic.desktop")
}
