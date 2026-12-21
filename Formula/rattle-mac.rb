class RattleMac < Formula
  desc "Native ARM64 Rattle toolchain for macOS Apple Silicon"
  homepage "https://github.com/saadfikri/rattle-mac"
  url "https://github.com/saadfikri/rattle-mac/releases/download/v0.1.0/rattle-mac-toolchain.tar.gz"
  sha256 "577611fb4c12de2865c22f91e60828d121c9ac44f89f52c89c6c1d263b6fe026"
  version "0.1.1"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on arch: :arm64

  resource "rattle-binary" do
    url "https://github.com/punnerud/rattle/releases/download/rattle-native-aarch64-macos-2026-12-19/rattle-aarch64-macos",
        using: :nounzip
    sha256 "5da56f7c9996c94252cd9f5ccade00d9616ee70af63f1884f33bdabcf7bb8e5b"
  end

  resource "rattle-mac-cli" do
    url "https://raw.githubusercontent.com/saadfikri/rattle-mac/v0.1.1/bin/rattle-mac",
        using: :nounzip
    sha256 "cc8b30ef58f895198ab7354e99fd7018ec4508ba93bdc14c86e166159207c79c"
  end

  def install
    rattle_home = libexec

    # Install pre-compiled toolchain (primary URL: contains toolchain/ and shim/)
    odie "Missing toolchain directory in archive" unless File.directory?("toolchain")
    odie "Missing shim directory in archive" unless File.directory?("shim")
    libexec.install "toolchain"
    libexec.install "shim"

    # Install rattle ARM64 binary
    (rattle_home/"bin").mkpath
    resource("rattle-binary").stage do
      cp "rattle-aarch64-macos", rattle_home/"bin/rattle"
      chmod 0755, rattle_home/"bin/rattle"
    end

    # Install CLI wrapper script
    resource("rattle-mac-cli").stage do
      cp "rattle-mac", rattle_home/"bin/rattle-mac"
      chmod 0755, rattle_home/"bin/rattle-mac"
    end

    # Create a wrapper that sets RATTLE_MAC_HOME and redirects cache outside the Cellar
    (bin/"rattle-mac").write <<~SH
      #!/bin/bash
      export RATTLE_MAC_HOME="#{rattle_home}"
      export RATTLE_MAC_CACHE="${RATTLE_MAC_CACHE:-${HOME}/.cache/rattle-mac}"
      exec "#{rattle_home}/bin/rattle-mac" "$@"
    SH
    chmod 0755, bin/"rattle-mac"
  end

  def caveats
    <<~EOS
      rattle-mac has been installed to:
        #{opt_libexec}

      Run `rattle-mac doctor` to verify your setup.
      Run `rattle-mac build hello.rt -o hello` to compile a Rattle program.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rattle-mac version 2>&1")
    assert_predicate libexec/"bin/rattle", :executable?
    assert_predicate libexec/"bin/rattle-mac", :executable?
    assert_predicate libexec/"toolchain/core/core.interface", :exist?
    assert_predicate libexec/"toolchain/std/std.interface", :exist?
    assert_predicate libexec/"shim/shim.o", :exist?
    assert_predicate libexec/"shim/threads.o", :exist?

    output = shell_output("#{bin}/rattle-mac doctor 2>&1", 1)
    assert_match "rattle-mac", output
  end
end
