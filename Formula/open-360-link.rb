class Open360Link < Formula
  desc "USB controller for Insta360 Link webcams"
  homepage "https://github.com/lucasoskorep/open-360-link"
  url "https://github.com/lucasoskorep/open-360-link/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "ab18fb93eee93d37fb1f206364964aaa0ef2bd07fd18cead1f3ab42a4c63ea6b"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "rust" => :build
  depends_on "ffmpeg"
  depends_on :macos

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Upstream stamps the workspace version when packaging a release.
    inreplace "Cargo.toml", 'version = "0.0.0"', "version = \"#{version}\""
    inreplace "Cargo.lock", /^(name = "open-360-link-(?:cli|gui|protocol|server)"\n)version = "0\.0\.0"$/,
                            "\\1version = \"#{version}\""
    %w[cli gui server].each do |crate|
      system "cargo", "install", *std_cargo_args(path: "crates/open-360-link-#{crate}")
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/open-360-link-ctl --version")
    assert_equal 100, JSON.parse(shell_output("#{bin}/open-360-link-ctl --mock link --json ptz get")).fetch("zoom")
  end
end
