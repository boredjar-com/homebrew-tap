cask "splix-macos" do
  version "2.0.1-macos5"
  sha256 "7e4770da6488f16908c5698b57da619dd84176da92361c6468d61381eacadeec"

  url "https://github.com/boredjar-com/splix-macos/releases/download/v#{version}/SpliX-macOS-#{version}.pkg"
  name "SpliX for macOS"
  desc "Samsung, Xerox and Dell SPL/QPDL laser printer driver (SpliX)"
  homepage "https://github.com/boredjar-com/splix-macos"

  livecheck do
    url :url
    strategy :github_latest
    regex(/^v?(\d+(?:\.\d+)+-macos\d+)$/i)
  end

  depends_on macos: :monterey

  pkg "SpliX-macOS-#{version}.pkg"

  # The AirPrint bridge's service goes first: Homebrew stops launchd jobs before it runs the
  # script below, which removes the print queues. Its settings (which printers are shared and
  # the port each one keeps) live in /Library/Application Support/SpliX and are not removed
  # here on purpose: "brew upgrade" runs this stanza before installing the new version, and the
  # installer turns AirPrint back on only if it finds them. "brew uninstall --zap" removes them.
  uninstall launchctl: "com.boredjar.splix-macos.airprint",
            script:    {
              executable: "/bin/bash",
              args:       [
                "-c",
                "for p in /etc/cups/ppd/*.ppd; do grep -qs Printers/SpliX/rastertoqpdl \"$p\" && " \
                "lpadmin -x \"$(basename \"$p\" .ppd)\"; done; true",
              ],
              sudo:       true,
            },
            pkgutil:   "com.boredjar.splix-macos",
            delete:    [
              "/Library/LaunchDaemons/com.boredjar.splix-macos.airprint.plist",
              "/Library/Printers/PPDs/Contents/Resources/SpliX-*.ppd.gz",
              "/Library/Printers/SpliX",
            ]

  zap delete: "/Library/Application Support/SpliX"

  caveats <<~EOS
    The installer adds any connected Samsung SPL printer automatically. If yours was
    off, run later:  sudo /Library/Printers/SpliX/splix-autosetup.sh

    To print from iPhone and iPad (AirPrint, off by default):
      sudo /Library/Printers/SpliX/splix-airprint on
  EOS
end
