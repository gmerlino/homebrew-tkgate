class Tkgate < Formula
  desc "Digital circuit editor and event-driven simulator using X11"
  homepage "https://sourceforge.net/projects/tkgate/"
  url "https://deb.debian.org/debian/pool/main/t/tkgate/tkgate_2.1+repack.orig.tar.xz"
  version "2.1"
  sha256 "5bf4efe9cc6b9718f44d84d163b7bfbc0185f00c03688c46b27172fa4d9c2455"
  license "GPL-2.0-or-later"

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "bison" => :build
  depends_on "flex" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "gmerlino/tcl-tk/tcl-tk-x11"
  depends_on "gmerlino/tkgate/pango-xft"
  depends_on "libx11"
  depends_on "libxft"

  uses_from_macos "libiconv"

  def install
    system "patch", "-p1", "-i", tap.path/"patches/tkgate-2.1-macos-tcl9.patch"
    tcltk = Formula["gmerlino/tcl-tk/tcl-tk-x11"]
    pango = Formula["gmerlino/tkgate/pango-xft"]
    ENV["TCLTK_PREFIX"] = tcltk.opt_prefix
    ENV.prepend_path "PKG_CONFIG_PATH", pango.opt_lib/"pkgconfig"
    ENV.prepend "LDFLAGS", "-L#{tcltk.opt_lib}"
    ENV.append "CFLAGS", "-std=gnu17"
    system "autoreconf", "-fi"
    system "./configure", "--disable-dependency-tracking", "--prefix=#{prefix}"
    system "make", "install"
  end

  def caveats
    <<~EOS
      TkGate uses X11. Start XQuartz on macOS and use a terminal with DISPLAY set.
      Tcl/Tk X11 and Pango/Xft coexist with the Aqua/core installations.
    EOS
  end

  test do
    (testpath/"logic.v").write <<~VERILOG
      module top;
        reg a, b;
        wire y;
        assign y = a ^ b;
        initial begin
          a = 0; b = 0; #1 $display("xor=%b", y);
          a = 1; b = 0; #1 $display("xor=%b", y);
          a = 1; b = 1; #1 $display("xor=%b", y);
          $display("%d", 1652762343623232);
          $finish;
        end
      endmodule
    VERILOG
    output = shell_output("#{bin}/verga -q #{testpath}/logic.v")
    assert_match "xor=0\nxor=1\nxor=0\n1652762343623232", output
  end
end
