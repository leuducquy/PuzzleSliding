minimum_ios_version = '16.0'
platform :ios, minimum_ios_version

target 'PuzzleSliding' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!
 pod 'Google-Mobile-Ads-SDK'
  # Pods for PuzzleSliding

  target 'PuzzleSlidingTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'PuzzleSlidingUITests' do
    # Pods for testing
  end

end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      deployment_target = config.build_settings['IPHONEOS_DEPLOYMENT_TARGET']
      if deployment_target && Gem::Version.new(deployment_target) < Gem::Version.new(minimum_ios_version)
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = minimum_ios_version
      end
    end
  end
end
