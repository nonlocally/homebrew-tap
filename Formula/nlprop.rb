class Nlprop < Formula
  include Language::Python::Shebang

  desc "Ephemeral GPU and CPU compute CLI for Nonlocally Propagator"
  homepage "https://docs.nonlocally.org/propagator/"
  url "https://github.com/nonlocally/agent-plugins/archive/refs/tags/v0.10.0.tar.gz"
  # Pending v0.10.0 tag on nonlocally/agent-plugins.
  # Run `scripts/update-nlprop-formula.sh v0.10.0` once tagged to fill the exact SHA256.
  sha256 "PENDING_V0_10_0_RELEASE_TAG_RUN_SCRIPTS_UPDATE_NLPROP_FORMULA_SH"
  # nonlocally/agent-plugins does not currently declare an SPDX LICENSE file;
  # update this to the SPDX identifier (e.g. "MIT") if/when one is added upstream.
  license :cannot_represent
  head "https://github.com/nonlocally/agent-plugins.git", branch: "main"

  depends_on "python@3.12"

  uses_from_macos "curl"

  def install
    scripts = %w[nlprop nlprop-api save-compute-key]
    scripts.each do |script|
      bin.install "skills/compute/scripts/#{script}"
      chmod 0755, bin/script
    end
    rewrite_shebang detected_python_shebang, bin/"nlprop"
  end

  def caveats
    <<~EOS
      Create a self-serve Propagator compute API key (nlprop_...) at:
        https://propagator.nonlocally.org

      Save your key from stdin (stored mode 0600 at ~/.config/nonlocally/propagator-key):
        pbpaste | save-compute-key
        # or interactively (hidden prompt):
        nlprop login --url https://propagator.nonlocally.org

      Verify your key and inspect live fleet capacity:
        nlprop-api GET /v1/whoami
        nlprop fleet
        nlprop images

      Documentation:
        https://docs.nonlocally.org/propagator/
    EOS
  end

  test do
    version_out = shell_output("#{bin}/nlprop --version")
    if build.head?
      assert_match(/\bnlprop\s+\d+\.\d+\.\d+/, version_out)
    else
      assert_match "nlprop #{version}", version_out
    end

    help_out = shell_output("#{bin}/nlprop --help")
    assert_match "fleet", help_out
    assert_match "submit", help_out

    assert_match "/v1/", shell_output("#{bin}/nlprop-api GET /invalid 2>&1", 2)

    ENV["XDG_CONFIG_HOME"] = testpath/"xdg"
    save_out = pipe_output(bin/"save-compute-key", "nlprop_test_key_0123456789abcdef\n", 0)
    assert_match "mode 0600", save_out
    key_file = testpath/"xdg/nonlocally/propagator-key"
    assert_path_exists key_file
    assert_equal "nlprop_test_key_0123456789abcdef", key_file.read.strip
    assert_equal 0600, key_file.stat.mode & 0777
    assert_equal 0700, key_file.dirname.stat.mode & 0777
  end
end
