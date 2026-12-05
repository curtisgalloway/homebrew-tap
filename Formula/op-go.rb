# SPDX-FileCopyrightText: 2026 Curtis Galloway
# SPDX-License-Identifier: Apache-2.0

class OpGo < Formula
  desc "Launch applications with secrets from 1Password"
  homepage "https://github.com/curtisgalloway/op-go"
  version "0.1.1"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/curtisgalloway/op-go/releases/download/v0.1.1"
    sha256 cellar: :any_skip_relocation, all:          "bf433d4d3f3710a29f39f89d740073d5b5899ac4171d6a498689ef558acda0be"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "9df37ea39094be03c886ee4b56b275201bee668b48f25f1774b9a9b91f4a72aa"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "eafca5e0b26a3ba331635a0bc19e3059219ae2d0cd83ee3ba63d2a3235c63a78"
  end

  on_macos do
    on_arm do
      url "https://github.com/curtisgalloway/op-go/releases/download/v0.1.1/op-go-v0.1.1-darwin-universal.tar.gz"
      sha256 "736f4517ae4b54b3707e925ad4142106b8351d97032e2de7a83be3b9c3b4a3c9"
    end
    on_intel do
      url "https://github.com/curtisgalloway/op-go/releases/download/v0.1.1/op-go-v0.1.1-darwin-universal.tar.gz"
      sha256 "736f4517ae4b54b3707e925ad4142106b8351d97032e2de7a83be3b9c3b4a3c9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/curtisgalloway/op-go/releases/download/v0.1.1/op-go-v0.1.1-linux-arm64.tar.gz"
      sha256 "0b2fb9fd7ffeae5289d1dd5b706003f5d0d5b333e54dc9f23d1ad0de941f0f19"
    end
    on_intel do
      url "https://github.com/curtisgalloway/op-go/releases/download/v0.1.1/op-go-v0.1.1-linux-amd64.tar.gz"
      sha256 "c38c110e2fc64b75d5b0d59f79d42b3e91622e9b1e50a9653cf089927be44b66"
    end
  end

  def install
    bin.install "op-go"
    doc.install "README.md", "LICENSE"
  end

  def caveats
    <<~EOS
      Enroll your service-account token with `op-go enroll` from a terminal.
      Start that shell without OP_SERVICE_ACCOUNT_TOKEN in its environment.
      macOS uses Keychain; Linux uses the desktop Secret Service by default.
    EOS
  end

  test do
    ENV.delete("OP_SERVICE_ACCOUNT_TOKEN")
    assert_match version.to_s, shell_output("#{bin}/op-go --version")
    assert_match "op-go", shell_output("#{bin}/op-go --skill")
    output = shell_output("#{bin}/op-go doctor --backend file --token-file #{testpath}/missing --json", 3)
    assert_equal false, JSON.parse(output).fetch("ok")
    (testpath/"app.env").write("EXAMPLE=op://fake-vault/fake-item/key\n")
    output = shell_output("#{bin}/op-go dry-run --backend file --token-file #{testpath}/missing " \
                          "--env-file #{testpath}/app.env --json -- /usr/bin/true")
    assert_equal true, JSON.parse(output).fetch("ok")
  end
end
