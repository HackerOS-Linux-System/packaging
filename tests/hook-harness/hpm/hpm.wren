import "std/sys" for Sys
import "std/fs" for Fs
import "std/path" for Path

class Hpm {
  static pkgName { Sys.getenv("HOOK_PKG_NAME", "pkg") }
  static pkgVersion { Sys.getenv("HOOK_PKG_VERSION", "0.0.0") }
  static oldVersion { Sys.getenv("HOOK_OLD_VERSION") }
  static storePath { Sys.getenv("HOOK_STORE", "/tmp/hook-store") }
  static hookType { Sys.getenv("HOOK_TYPE", "post-install") }
  static hasNetwork { false }
  static home { Sys.getenv("HOME", "/root") }
  static arch { Sys.output(["uname", "-m"]).trim() }
  static env(name) { Sys.getenv(name) }
  static now { Sys.time() }
  static sleep(ms) { Sys.sleep(ms / 1000) }

  static log(x) { System.print("[hook] %(x)") }
  static warn(x) { System.print("[hook][warn] %(x)") }
  static fail(x) {
    System.print("[hook][fail] %(x)")
    Sys.exit(1)
  }
  static exit(code) { Sys.exit(code) }

  static exists(p) { Fs.exists(p) }
  static isFile(p) { Fs.isFile(p) }
  static isDir(p) { Fs.isDir(p) }
  static isLink(p) { Fs.isLink(p) }
  static size(p) { Fs.size(p) }
  static read(p) { Fs.read(p) }
  static write(p, t) { Fs.write(p, t) }
  static append(p, t) { Fs.append(p, t) }
  static mkdir(p) { Fs.mkdirp(p) }
  static remove(p) { Fs.remove(p) }
  static removeAll(p) { Fs.removeAll(p) }
  static copy(a, b) { Fs.copy(a, b) }
  static move(a, b) { Fs.move(a, b) }
  static symlink(a, b) { Fs.symlink(a, b) }
  static chmod(p, mode) { Sys.chmod(p, mode) }
  static list(p) { Fs.list(p) }
  static realpath(p) { Fs.realpath(p) }
  static which(n) { Sys.which(n) }
  static join(a, b) { Path.join(a, b) }

  // jak w hpm: argv, bez powłoki; exec -> kod, capture -> [kod, stdout], run przerywa przy != 0
  static exec(prog, args) { Sys.run([prog] + args, 0, false, false)[0] }
  static capture(prog, args) { Sys.run([prog] + args, 0, true, false) }
  static run(prog, args) {
    var c = exec(prog, args)
    if (c != 0) Fiber.abort("Hpm.run: %(prog) zakończył się kodem %(c)")
    return c
  }
}
