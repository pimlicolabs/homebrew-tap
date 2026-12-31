class Tend < Formula
  desc "Manage Linux hosts and Macs with declarative HCL configuration"
  homepage "https://tendctl.dev/"
  url "https://github.com/pimlicolabs/tendctl/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "b85c7aef1ce3251c6faba7bff6e0ecf253d01f8871338ecb671782e3cb5c0c6b"
  license "MIT"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The CLI also runs as an agent on hosts with a different libc.
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}"), "./cmd/tend"
    generate_completions_from_executable(bin/"tend", shell_parameter_format: :cobra)
  end

  test do
    assert_equal "tend version v#{version}", shell_output("#{bin}/tend --version").strip
    (testpath/"main.hcl").write 'directory "data" { path = "/srv/data" }'
    system bin/"tend", "validate"
  end
end
