class Voxtype < Formula
  desc "Push-to-talk voice-to-text for macOS and Linux"
  homepage "https://voxtype.io/"
  url "https://github.com/peteonrails/voxtype/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "1e163f59911b68683d769ba8869860c5ca6467122a7a95aeb4c4f2fe0d33303d"
  license "MIT"
  head "https://github.com/peteonrails/voxtype.git", branch: "feature/macos-release"

  depends_on "cmake" => :build
  depends_on "pkg-config" => :build
  depends_on "rust" => :build

  # macOS dependencies
  on_macos do
    depends_on "portaudio"
  end

  # Linux dependencies
  on_linux do
    depends_on "alsa-lib"
    depends_on "libxkbcommon"
  end

  def install
    # Build release binary with parakeet support on macOS
    if OS.mac?
      system "cargo", "install", *std_cargo_args, "--features", "parakeet"
    else
      system "cargo", "install", *std_cargo_args
    end
  end

  post_install_steps do
    # Create config directory
    mkdir_p "voxtype", base: :var

    # Create app bundle for macOS permissions. The bundle lives in the Homebrew
    # prefix because that is writable by Homebrew, and is symlinked into
    # ~/Applications so the user can grant permissions to a stable path.
    on_macos do
      mkdir_p "Voxtype.app/Contents/MacOS", base: :prefix
      mkdir_p "Voxtype.app/Contents/Resources", base: :prefix

      # Copy binary to app bundle (named voxtype-bin to match CFBundleExecutable)
      copy "voxtype", "Voxtype.app/Contents/MacOS/voxtype-bin",
           source_base: :bin, target_base: :prefix

      write_file "Voxtype.app/Contents/Info.plist", <<~PLIST, base: :prefix
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
            <key>CFBundleExecutable</key>
            <string>voxtype-bin</string>
            <key>CFBundleIdentifier</key>
            <string>io.voxtype.daemon</string>
            <key>CFBundleName</key>
            <string>Voxtype</string>
            <key>CFBundleDisplayName</key>
            <string>Voxtype</string>
            <key>CFBundlePackageType</key>
            <string>APPL</string>
            <key>CFBundleShortVersionString</key>
            <string>#{version}</string>
            <key>CFBundleVersion</key>
            <string>#{version}</string>
            <key>LSMinimumSystemVersion</key>
            <string>13.0</string>
            <key>LSUIElement</key>
            <true/>
            <key>NSHighResolutionCapable</key>
            <true/>
            <key>NSMicrophoneUsageDescription</key>
            <string>Voxtype needs microphone access for speech-to-text transcription.</string>
            <key>NSAppleEventsUsageDescription</key>
            <string>Voxtype needs accessibility access to type transcribed text.</string>
            <key>NSInputMonitoringUsageDescription</key>
            <string>Voxtype monitors keyboard input to detect your push-to-talk hotkey.</string>
        </dict>
        </plist>
      PLIST

      # Sign the app bundle
      run "/usr/bin/codesign", args:  ["--force", "--deep", "--sign", "-", "Voxtype.app"],
                               chdir: "{{prefix}}"

      # Link into ~/Applications for easy access
      mkdir_p "Applications", base: :home
      symlink "Voxtype.app", "Applications/Voxtype.app",
              source_base: :prefix, target_base: :home, overwrite: true
    end
  end

  def caveats
    <<~EOS
      Voxtype.app has been installed and linked to ~/Applications.

      To get started, open Voxtype.app:
        open ~/Applications/Voxtype.app

      Voxtype will automatically:
        - Download a speech model on first launch
        - Prompt for Microphone and Accessibility permissions

      Default hotkey: fn (Globe key)
      More info: voxtype --help
    EOS
  end

  service do
    # Use app bundle path for proper macOS permissions
    run [opt_prefix/"Voxtype.app/Contents/MacOS/voxtype-bin", "daemon"]
    keep_alive true
    log_path var/"log/voxtype.log"
    error_log_path var/"log/voxtype.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/voxtype --version")
  end
end
