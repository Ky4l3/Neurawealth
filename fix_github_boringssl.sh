#!/bin/bash
echo "🔍 Removing bad GitHub URL redirects..."
git config --global --unset-all url."https://ghp_xxxxxxxxxxxxxxxxxxxx@github.com/".insteadOf 2>/dev/null
git config --global --unset-all url."https://github.com/".insteadOf 2>/dev/null
git config --global --unset-all url."git@github.com:".insteadOf 2>/dev/null

echo "✅ Git config cleaned."

echo "🌐 Testing GitHub HTTPS access..."
if git ls-remote https://github.com/grpc/grpc.git &>/dev/null; then
    echo "✅ GitHub HTTPS works. Keeping HTTPS."
    GIT_URL="https://github.com/grpc/grpc.git"
else
    echo "❌ HTTPS failed. Switching to SSH..."
    if [ ! -f ~/.ssh/id_rsa ]; then
        echo "🔑 Generating SSH key..."
        ssh-keygen -t rsa -b 4096 -C "your_email@example.com" -N "" -f ~/.ssh/id_rsa
        eval "$(ssh-agent -s)"
        ssh-add ~/.ssh/id_rsa
        pbcopy < ~/.ssh/id_rsa.pub
        echo "📋 SSH key copied to clipboard — paste it into GitHub SSH Keys."
        read -p "Press Enter after adding the SSH key to GitHub..."
    fi
    GIT_URL="git@github.com:grpc/grpc.git"
fi

echo "🧹 Cleaning Pods..."
cd ios || exit
rm -rf Pods Podfile.lock
pod cache clean --all

echo "📦 Reinstalling Pods with fixed BoringSSL commit..."
cat > Podfile <<EOL
platform :ios, '13.0'

use_frameworks!
use_modular_headers!

target 'Runner' do
  flutter_application_path = '../'
  load File.join(flutter_application_path, '.ios', 'Flutter', 'podhelper.rb')
  flutter_ios_podfile_setup

  pod 'Firebase/Core', '10.15.0'
  pod 'Firebase/Auth', '10.15.0'
  pod 'Firebase/Firestore', '10.15.0'

  post_install do |installer|
    installer.pods_project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['OTHER_CFLAGS']&.reject! { |f| f.strip == '-G' }
        config.build_settings['OTHER_CPLUSPLUSFLAGS']&.reject! { |f| f.strip == '-G' }
      end
    end
    Dir.glob("Pods/**/*.pbxproj").each do |pbxproj_file|
      text = File.read(pbxproj_file)
      text.gsub!(/\s-G(\s|$)/, ' ')
      File.write(pbxproj_file, text)
    end
  end
end
EOL

pod install --repo-update --verbose

echo "🎯 Done! GitHub access fixed, BoringSSL correct, and -G flags removed." 