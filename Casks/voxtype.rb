cask "voxtype" do
  version "1.3.2"
  sha256 "f90a8b9e0c9ef1da78d1abfbfcf6f3f105dd6f29261b5753068e624e38582e35"

  url "https://github.com/peteonrails/voxtype/releases/download/v#{version}/voxtype-#{version}-macos-universal.dmg"
  name "Voxtype"
  desc "Push-to-talk voice-to-text"
  homepage "https://voxtype.io"

  depends_on macos: :ventura

  app "Voxtype.app"
  binary "#{appdir}/Voxtype.app/Contents/MacOS/voxtype-bin", target: "voxtype"

  uninstall quit: "io.voxtype.daemon"

  zap trash: [
    "~/.config/voxtype",
    "~/Library/Logs/voxtype",
  ]

  caveats <<~EOS
    Voxtype installs an app bundle and a command-line tool. To get started:
      voxtype configure

    The upstream app is unsigned. If macOS blocks the first launch, use
    System Settings > Privacy & Security > Open Anyway.

    Voxtype will prompt for Microphone and Accessibility permissions on first
    run, and download a speech model if one is not already present.

    Default hotkey: fn (Globe key)
    More info: voxtype --help
  EOS
end
