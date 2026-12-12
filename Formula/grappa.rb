class Grappa < Formula
  include Language::Python::Virtualenv

  desc "Telegram client CLI"
  homepage "https://github.com/hmepas/grappa"
  url "https://github.com/hmepas/grappa/archive/refs/tags/v0.2.5.tar.gz"
  sha256 "9ab31cd40229dec29aa30ec1644a050b4dc3c5a81ac9a9976c0c2cfd7c16b726"

  head "https://github.com/hmepas/grappa.git", branch: "main"

  depends_on "python@3.13"

  def install
    virtualenv_create(libexec, "python3.13")
    # Install grappa and let pip resolve its dependencies from PyPI
    system libexec/"bin/python", "-m", "pip", "install", "--no-cache-dir", buildpath.to_s
    bin.install_symlink libexec/"bin/grappa"
  end

  def caveats
    <<~EOS
      grappa needs Telegram API credentials (https://my.telegram.org/apps).
      On first run it will ask for them and save the answers to
      ~/.config/grappa/config.env. Environment variables and a ./.env file
      in the working directory take priority over the global config.

      Session, cache and downloaded media live in ~/.grappa/data/
      (override with GRAPPA_DATA_DIR, GRAPPA_SESSION_DIR, GRAPPA_DOWNLOADS_DIR).
    EOS
  end

  test do
    # Substring matches help output both before and after the rebranding
    assert_match "Telegram client", shell_output("#{bin}/grappa --help")
  end
end
