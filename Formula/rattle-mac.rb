class RattleMac < Formula
  desc "Run Rattle on macOS Apple Silicon. Native ARM64, pre-compiled stdlib, 1s builds"
  homepage "https://github.com/saadfikri/rattle-mac"
  version "0.1.0"
  license "Apache-2.0"

  depends_on :macos
  depends_on arch: :arm64

  resource "rattle-binary" do
    url "https://github.com/punnerud/rattle/releases/download/rattle-native-aarch64-macos-2026-12-19/rattle-aarch64-macos"
    sha256 "5da56f7c9996c94252cd9f5ccade00d9616ee70af63f1884f33bdabcf7bb8e5b"
  end

  resource "toolchain" do
    url "https://github.com/saadfikri/rattle-mac/releases/download/v0.1.0/rattle-mac-toolchain.tar.gz"
    sha256 "577611fb4c12de2865c22f91e60828d121c9ac44f89f52c89c6c1d263b6fe026"
  end

  def install
    rattle_home = prefix/"rattle-mac"

    # Install rattle ARM64 binary
    resource("rattle-binary").stage do
      (rattle_home/"bin").mkpath
      cp "rattle-aarch64-macos", rattle_home/"bin/rattle"
      chmod 0755, rattle_home/"bin/rattle"
    end

    # Install pre-compiled toolchain
    resource("toolchain").stage do
      cp_r Dir["*"], rattle_home
    end

    # Install CLI wrapper
    (rattle_home/"bin").mkpath
    bin_url = "https://raw.githubusercontent.com/saadfikri/rattle-mac/v#{version}/bin/rattle-mac"
    curl_download(bin_url, to: rattle_home/"bin/rattle-mac")
    chmod 0755, rattle_home/"bin/rattle-mac"

    # Symlink the CLI to bin
    bin.install_symlink rattle_home/"bin/rattle-mac"

    # Write env file for the CLI
    (rattle_home/"env").write "RATTLE_MAC_HOME=#{rattle_home}\n"
  end

  def caveats
    <<~EOS
      rattle-mac has been installed to:
        #{opt_prefix}/rattle-mac

      Run `rattle-mac doctor` to verify your setup.
      Run `rattle-mac build hello.rt -o hello` to compile a Rattle program.
    EOS
  end

  test do
    assert_match "rattle-mac", shell_output("#{bin}/rattle-mac version 2>&1", 0)
  end
end
