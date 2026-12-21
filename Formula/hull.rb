class Hull < Formula
  desc "Run Claude Code on one task, sealed in containers, and get a tested branch"
  homepage "https://github.com/nik27/hull"
  url "https://github.com/nik27/hull/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "daeb02c6d6fccebf815a45820c4785b9d2e4c7cf5a7623d62a3b4d77b05b62ad"
  license "Apache-2.0"

  depends_on "git"
  depends_on "node"

  def install
    libexec.install "package.json", "src", "image"
    (bin/"hull").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/src/cli/main.ts" "$@"
    SH
  end

  def caveats
    <<~EOS
      hull needs Docker Engine 28 or later with buildx, running.
      Runs need ANTHROPIC_API_KEY, or a Claude subscription:
        https://github.com/nik27/hull#auth

      Check this machine with:
        hull doctor
    EOS
  end

  test do
    assert_equal "hull #{version}\n", shell_output("#{bin}/hull --version")
  end
end
