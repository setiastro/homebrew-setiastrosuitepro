class Saspro < Formula
  desc "SetiAstro Suite Pro astrophotography image processing platform"
  homepage "https://setiastro.com"
  url "https://github.com/setiastro/setiastrosuitepro/archive/refs/tags/V2.3.10.tar.gz"
  sha256 "d012ee038f214d14aa31e5a7bebcd8a00915d1037bd6a858078b822502451864"
  license "GPL-3.0-only"

  # Apple Silicon and macOS 14+ only: on Python 3.14, onnxruntime is only
  # published for Apple Silicon on macOS 14 and later (and has no source
  # package), and rawpy and numba no longer publish Intel builds. Intel Macs
  # and older macOS versions should use the cask.
  depends_on arch: :arm64
  depends_on "libomp"
  depends_on macos: :sonoma
  # Pinned on purpose: SASpro is tested against this Python. Bump together with
  # PYTHON_VERSION below. The venv lives in libexec and never touches any other
  # Python installation on the system.
  depends_on "python@3.14"

  PYTHON_VERSION = "3.14".freeze

  def python3
    Formula["python@#{PYTHON_VERSION}"].opt_bin/"python#{PYTHON_VERSION}"
  end

  def install
    # Keep pip's download cache in Homebrew's cache so upgrades reuse the
    # dependency wheels that did not change instead of downloading them again.
    ENV["PIP_CACHE_DIR"] = (HOMEBREW_CACHE/"saspro-pip").to_s
    ENV["PIP_DISABLE_PIP_VERSION_CHECK"] = "1"

    system python3, "-m", "venv", libexec
    venv_python = libexec/"bin/python"
    system venv_python, "-m", "pip", "install", "--upgrade", "pip"

    # Install SASpro from the release source downloaded above (buildpath), so the
    # installed version always matches this formula's version. Dependencies come
    # from PyPI.
    system venv_python, "-m", "pip", "install", "--no-warn-script-location", buildpath

    libomp_lib = Formula["libomp"].opt_lib

    # Worker processes (ProcessPoolExecutor, spawn) can start with a stripped
    # environment, so set the same defaults inside the venv as well.
    site_packages = libexec/"lib/python#{PYTHON_VERSION}/site-packages"
    (site_packages/"sitecustomize.py").write <<~PY
      import os
      os.environ.setdefault("NUMBA_THREADING_LAYER", "omp")
      os.environ.setdefault("NUMBA_NUM_THREADS", "4")
      libomp_lib = "#{libomp_lib}"
      current = os.environ.get("DYLD_LIBRARY_PATH", "")
      if libomp_lib not in current.split(":"):
          os.environ["DYLD_LIBRARY_PATH"] = (
              f"{libomp_lib}:{current}" if current else libomp_lib
          )
    PY

    # Wrapper instead of a symlink so the Numba/OpenMP settings are always applied.
    # Values already set in the user's environment win.
    (bin/"setiastrosuitepro").write <<~EOS
      #!/bin/bash
      export NUMBA_THREADING_LAYER="${NUMBA_THREADING_LAYER:-omp}"
      export NUMBA_NUM_THREADS="${NUMBA_NUM_THREADS:-4}"
      export PATH="#{libexec}/bin:${PATH}"
      export DYLD_LIBRARY_PATH="#{libomp_lib}${DYLD_LIBRARY_PATH:+:${DYLD_LIBRARY_PATH}}"
      exec "#{libexec}/bin/setiastrosuitepro" "$@"
    EOS
    chmod 0755, bin/"setiastrosuitepro"
  end

  def caveats
    <<~EOS
      SASpro runs in its own Python #{PYTHON_VERSION} environment in:
        #{opt_libexec}
      It does not change any other Python installation or its packages.

      If installing python@#{PYTHON_VERSION} changed what `python3` runs in your
      shell, you can undo that without affecting SASpro:
        brew unlink python@#{PYTHON_VERSION}
    EOS
  end

  test do
    system libexec/"bin/python", "-c", <<~PY
      import importlib.metadata as m
      assert m.version("setiastrosuitepro") == "#{version}", m.version("setiastrosuitepro")
    PY
    system libexec/"bin/python", "-c", "import numba, sep, numpy"
  end
end
