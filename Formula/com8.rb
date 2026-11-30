class Com8 < Formula
  desc "Persistent agent identities, messaging, and execution"
  homepage "https://github.com/nonlocally/com8"
  url "https://github.com/nonlocally/com8/releases/download/v0.7.0/com8-0.7.0.tar.gz"
  sha256 "22344ab7b8876076c24b615efdabae042ecdbc7a5db6effc9885b5039905e5ef"
  license "MIT"

  depends_on "bash"
  depends_on "node"
  depends_on "python@3.14"

  # Every runtime file is checksummed; wrappers provide the dependency PATH.
  # Homebrew's shebang rewrite would invalidate the installed archive.
  skip_clean "libexec"

  def skip_clean?(path)
    # Reinstall can expose prefix through opt while Cleaner walks its real
    # Cellar path. Protect either spelling of the immutable runtime directory.
    return true if path == libexec || (libexec.directory? && path == libexec.realpath)

    super
  end

  def install
    libexec.install Dir["*"]
    # Homebrew moves metafiles out of libexec when the prefix has none.
    # Expose the license at the prefix while retaining the immutable runtime.
    prefix.install_symlink libexec/"LICENSE"
    (bin/"com8").write_env_script libexec/"bin/com8",
      PATH: "#{Formula["node"].opt_bin}:#{Formula["python@3.14"].opt_bin}:#{Formula["bash"].opt_bin}:$PATH"
    (bin/"communicate").write_env_script libexec/"bin/communicate",
      PATH: "#{Formula["node"].opt_bin}:#{Formula["python@3.14"].opt_bin}:#{Formula["bash"].opt_bin}:$PATH"
  end

  def caveats
    <<~EOS
      Choose your clients and optional workstation tools:
        com8 setup
        com8 doctor

      Preview an explicit selection, including missing dependencies:
        com8 setup --install-missing --claude --codex --terminal --mesh --dry-run
      Replace --dry-run with --yes to apply it. Add --ghostty on macOS if wanted.

      To enable the persistent local daemon:
        com8 setup --service

      Terminal and mesh profiles are optional. Preview before applying:
        com8 profile preview --terminal --mesh

      Guided setup offers missing selected tools and clients. Login is a separate choice.
      Selected clients include tmux for agent seats; terminal configuration remains optional.
      Terminal shortcuts work from zsh or Bash; your interactive and login shells stay unchanged.
      Existing clients are not implicitly upgraded; COM8 uninstall keeps third-party packages.
      Installing or upgrading this formula does not replace your terminal configuration.
    EOS
  end

  test do
    require "json"
    require "digest"
    JSON.parse((libexec/"release.json").read).fetch("files").each do |name, sha|
      assert_equal sha, Digest::SHA256.file(libexec/name).hexdigest
    end
    assert_match "0.7.0", shell_output("#{bin}/com8 version")
    assert_match "bus", shell_output("#{bin}/com8 --help")
    ENV["HOME"] = testpath
    ENV["COMMUNICATE_DATA"] = testpath/"data"
    ENV["COMM_STATE"] = testpath/"state"
    system bin/"com8", "setup", "--no-clients", "--dry-run"
    refute_path_exists testpath/"data"
  end
end
