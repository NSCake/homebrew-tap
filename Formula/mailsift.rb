class Mailsift < Formula
  desc "Privacy-filtered, agent-friendly search for Apple Mail"
  homepage "https://github.com/NSExceptional/mailsift"
  # Private release asset — GitHub assets API + token from the environment.
  # (A HEAD git clone can't work: Homebrew's fetch sandbox denies reading ~, so git
  # never reaches its credential helper.) The repo's release.sh stamps these three.
  url "https://api.github.com/repos/NSExceptional/mailsift/releases/assets/652609802",
      headers: [
        "Accept: application/octet-stream",
        "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", "")}",
      ]
  version "0.1.1"
  sha256 "fb8d60523d455d8c51af2e5ffc106372d6c8baa3240a021263eba9ad0913e5db"

  depends_on :macos
  # Runs the TypeScript sources directly (type stripping, node:sqlite): no build, no npm deps.
  depends_on "node"

  def install
    libexec.install "src", "schema", "templates", "skill", "package.json"
    (bin/"mailsift").write <<~SH
      #!/bin/bash
      exec "#{Formula["node"].opt_bin}/node" "#{libexec}/src/main.ts" "$@"
    SH
    (bin/"mailsift").chmod 0755
  end

  def caveats
    <<~EOS
      Create your privacy policy, then check access:
        mailsift config init
        mailsift doctor

      Whatever runs mailsift (Terminal, VS Code, an agent harness) needs Full Disk
      Access to read ~/Library/Mail.

      Agent skill (optional):
        mkdir -p ~/.agents/skills/mailsift
        cp #{opt_libexec}/skill/SKILL.md ~/.agents/skills/mailsift/

      Upgrades download a private release asset and need HOMEBREW_GITHUB_API_TOKEN.
    EOS
  end

  test do
    assert_match "privacy-filtered", shell_output("#{bin}/mailsift --help")
  end
end
