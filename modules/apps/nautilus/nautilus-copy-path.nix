{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation {
  pname = "nautilus-copy-path";
  version = "unstable-2026-09-03";

  src = fetchFromGitHub {
    owner = "chr314";
    repo = "nautilus-copy-path";
    rev = "1.10.3";
    hash = "sha256-DvBwqko45tcjfoBWpuas8pLGmkw2Gibwt5BtrN7gF0k=";
  };

  # Nothing to build — this is interpreted Python loaded by nautilus-python.
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # System-wide extension dir that nautilus-python scans
    extdir=$out/share/nautilus-python/extensions
    mkdir -p $extdir/nautilus-copy-path

    # Same layout the Makefile uses for user installs
    cp nautilus-copy-path.py                         $extdir/
    cp nautilus_copy_path.py translation.py config.json $extdir/nautilus-copy-path/
    cp -r translations                               $extdir/nautilus-copy-path/

    runHook postInstall
  '';

  # no wrapping needed: the .py files are imported by nautilus' embedded interpreter,
  # which comes with python3-nautilus (PyGObject included)

  meta = with lib; {
    description = "Configurable Nautilus extension to copy path, URI, name or file content";
    homepage = "https://github.com/chr314/nautilus-copy-path";
    license = licenses.mit;
    platforms = platforms.linux;
    maintainers = [];
  };
}
