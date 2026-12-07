class PangoXft < Formula
  desc "Framework for layout and rendering of i18n text"
  homepage "https://www.gtk.org/docs/architecture/pango"
  url "https://download.gnome.org/sources/pango/1.59/pango-1.59.0.tar.xz"
  sha256 "83e24a8cb7fa42c7a679789bd9793179c9f1777524f25e301b77efd7d1f2bbc0"
  license "LGPL-2.0-or-later"
  compatibility_version 1
  head "https://gitlab.gnome.org/GNOME/pango.git", branch: "main"

  # Pango doesn't follow GNOME's "even-numbered minor is stable" version
  # scheme but they do appear to use 90+ minor/patch versions, which may
  # indicate unstable versions (e.g., 1.90, etc.).
  livecheck do
    url "https://download.gnome.org/sources/pango/cache.json"
    regex(/pango[._-]v?(\d+(?:(?!\.9\d)\.\d+)+)\.t/i)
  end

  keg_only "provides the Pango Xft backend required by TkGate"

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "cairo"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "fribidi"
  depends_on "glib"
  depends_on "harfbuzz"
  depends_on "libthai"
  depends_on "libxft"

  deny_network_access!

  def install
    args = %w[
      -Ddefault_library=both
      -Dintrospection=disabled
      -Dxft=enabled
      -Dfontconfig=enabled
      -Dcairo=enabled
      -Dfreetype=enabled
      -Dlibthai=enabled
    ]

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    ENV.prepend_path "PKG_CONFIG_PATH", lib/"pkgconfig"
    system bin/"pango-view", "--version"
    (testpath/"test.c").write <<~C
      #include <pango/pangoxft.h>
      int main(void) {
        return pango_xft_font_map_get_type() == 0;
      }
    C
    flags = shell_output("pkgconf --cflags --libs #{lib}/pkgconfig/pangoxft.pc").split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
