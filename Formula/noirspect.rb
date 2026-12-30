class Noirspect < Formula
  desc "Static analyzer for under-constrained values in Noir zero-knowledge circuits"
  homepage "https://github.com/Liam-G/noirspect"
  version "0.4.1"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/Liam-G/noirspect/releases/download/v0.4.1/noirspect-v0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "efd0887cf2991808de21a23e7e90cba241d27588a760e2e8a931824bbb7b84d5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Liam-G/noirspect/releases/download/v0.4.1/noirspect-v0.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ba910d8fc90cfb0c81c72db2698c7d09c97079b13014101fdb09100be912334b"
    end
    on_intel do
      url "https://github.com/Liam-G/noirspect/releases/download/v0.4.1/noirspect-v0.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c64a783d7db13933d6f99707ee0e7b06698f74bd1b5ef30c0f3c8404a8049581"
    end
  end

  def install
    bin.install "noirspect"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/noirspect --version")
    (testpath/"Nargo.toml").write <<~TOML
      [package]
      name = "demo"
      type = "bin"
      authors = [""]

      [dependencies]
    TOML
    (testpath/"src/main.nr").write <<~NOIR
      unconstrained fn div_hint(n: u32, d: u32) -> (u32, u32) {
          (n / d, n % d)
      }

      fn main(n: u32, d: u32) -> pub u32 {
          // Safety: the remainder is not bounded
          let (q, r) = unsafe { div_hint(n, d) };
          assert(q * d + r == n);
          q
      }
    NOIR
    # Exit code 2: findings were reported.
    assert_match "NUC-002", shell_output("#{bin}/noirspect lint --program-dir #{testpath}", 2)
  end
end
