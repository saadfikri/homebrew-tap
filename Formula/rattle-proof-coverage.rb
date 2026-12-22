class RattleProofCoverage < Formula
  desc "Proof coverage badges and reports for Rattle projects"
  homepage "https://github.com/saadfikri/rattle-proof-coverage"
  url "https://github.com/saadfikri/rattle-proof-coverage/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "9cb44a18cf3f2f82ef4fdf7910057c9a6400a1eed22180f4ce9ab465a63a17f4"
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
    assert_match "0.1.2", shell_output("#{bin}/rattle-proof-coverage --version 2>&1")

    (testpath/"hello.rt").write <<~RT
      fn add(a: u32, b: u32) -> u32
          requires { a <= 0xFFFF_FFFF - b }
          ensures { result == a + b }
      {
          a + b
      }
    RT

    output = shell_output("#{bin}/rattle-proof-coverage scan --no-verify --dir #{testpath} 2>&1")
    assert_match "1 function with contracts", output
  end
end
