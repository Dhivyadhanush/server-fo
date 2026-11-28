cask "server-fo" do
  version "__VERSION__"
  sha256 "__SHA__"

  url "https://github.com/Dhivyadhanush/server-fo/releases/download/v#{version}/Server-Fo.zip"
  name "Server-Fo"
  desc "Menu bar Docker and server monitor with 30-day history and apt upgrades"
  homepage "https://github.com/Dhivyadhanush/server-fo"

  depends_on macos: :sonoma

  app "Server-Fo.app"

  uninstall quit: "dev.dhanuz.server-fo"

  zap trash: [
    "~/Library/Application Support/Server-Fo",
    "~/Library/LaunchAgents/dev.dhanuz.server-fo.plist",
    "~/Library/Preferences/dev.dhanuz.server-fo.plist",
  ]

  caveats do
    <<~EOS
      Server-Fo is ad-hoc signed, not notarized, so macOS Gatekeeper will
      block the first launch. Homebrew does not clear the download quarantine
      flag for this cask.

      To skip quarantine when installing, opt in explicitly:
        brew install --cask --no-quarantine server-fo

      If Server-Fo is already installed, approve it once instead:
        System Settings → Privacy & Security → Open Anyway

      Details: https://github.com/Dhivyadhanush/server-fo
    EOS
  end
end
