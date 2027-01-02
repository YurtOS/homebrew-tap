class Yurt < Formula
  desc "Linux sandboxes on WebAssembly, from the command-line"
  homepage "https://play.yurtos.com"
  url "https://github.com/YurtOS/yurt-playground/releases/download/desktop-playground-2027.01.02-1938215.2/yurt-aarch64-apple-darwin.tar.xz"
  version "2027.01.02-1938215.2"
  sha256 "4669b232cd2388d2db188345ac53557c2fbc3198fed8c05c13ec75aee2aeba02"

  depends_on arch: :arm64
  depends_on :macos

  def install
    # yurt finds the runtime and the kernel beside its own binary.
    lib.install "lib/yurt"
    bin.install_symlink lib/"yurt/yurt"
    man1.install "share/man/man1/yurt.1"
  end

  def caveats
    <<~EOS
      Fetch the Linux image and start a shell in it:
        yurt pull playground
        yurt run -it playground
      After an upgrade, `yurt daemon stop` makes yurt use the new version
      (this ends running sandboxes).
    EOS
  end

  test do
    assert_match version.to_s.split("-").first, (lib/"yurt/VERSION").read
    system bin/"yurt", "--version"
  end
end
