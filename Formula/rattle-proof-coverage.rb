class RattleProofCoverage < Formula
  desc "Proof coverage badges and reports for Rattle projects"
  homepage "https://github.com/saadfikri/rattle-proof-coverage"
  url "https://github.com/saadfikri/rattle-proof-coverage/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "2eafd25390c53f3a9e825a329e227a1f1b650e2b254a558079cd3691e8fe07e8"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  def install
    # Install everything under libexec so SCRIPT_DIR resolves correctly
    libexec.install "bin", "lib"

    # Wrapper in bin/ that delegates to the real script in libexec
    (bin/"rattle-proof-coverage").write <<~SH
      #!/bin/bash
      exec "#{libexec}/bin/rattle-proof-coverage" "$@"
    SH
    chmod 0755, bin/"rattle-proof-coverage"
  end

  test do
    assert_match "0.1.0", shell_output("#{bin}/rattle-proof-coverage --version 2>&1")

    (testpath/"hello.rt").write <<~RT
      fn add(a: u32, b: u32) -> u32
          requires { a <= 0xFFFF_FFFF - b }
          ensures { result == a + b }
      {
          a + b
      }
    RT

    output = shell_output("#{bin}/rattle-proof-coverage scan --no-verify --dir #{testpath} 2>&1")
    assert_match "1 functions with contracts", output
  end
end
