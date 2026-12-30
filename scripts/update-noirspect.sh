#!/usr/bin/env bash
# Point Formula/noirspect.rb at a noirspect release (default: the latest) and
# fill in the checksums published with it.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=Liam-G/noirspect
tag="${1:-$(gh release view -R "$repo" --json tagName --jq .tagName)}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "not a release tag: $tag" >&2; exit 1; }

files="$(mktemp -d)"
trap 'rm -r "$files"' EXIT
gh release download "$tag" -R "$repo" --dir "$files"
# The checksum of the file that was downloaded, after comparing it with the published one.
checksum() {
  local name="noirspect-$tag-$1.tar.gz"
  (cd "$files" && sha256sum --check --quiet "$name.sha256" && sha256sum "$name" | cut -d' ' -f1)
}
macos_arm="$(checksum aarch64-apple-darwin)"
linux_arm="$(checksum aarch64-unknown-linux-gnu)"
linux_intel="$(checksum x86_64-unknown-linux-gnu)"

cat > Formula/noirspect.rb <<RUBY
class Noirspect < Formula
  desc "Static analyzer for under-constrained values in Noir zero-knowledge circuits"
  homepage "https://github.com/$repo"
  version "${tag#v}"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    on_arm do
      url "https://github.com/$repo/releases/download/$tag/noirspect-$tag-aarch64-apple-darwin.tar.gz"
      sha256 "$macos_arm"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/$repo/releases/download/$tag/noirspect-$tag-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "$linux_arm"
    end
    on_intel do
      url "https://github.com/$repo/releases/download/$tag/noirspect-$tag-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "$linux_intel"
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
RUBY
echo "Formula/noirspect.rb: $tag"
