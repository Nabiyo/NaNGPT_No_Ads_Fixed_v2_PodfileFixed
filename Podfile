platform :ios, '15.0'
target 'NaNGPT' do
  use_frameworks!

  # Core app dependencies
  pod 'FirebaseAuth'             # brings in FirebaseCore automatically
  pod 'GoogleSignIn', '~> 8.0'   # depends on GTMAppAuth, AppAuth and GTMSessionFetcher

  # Real‑time chat via WebSockets
  pod 'Starscream', '~> 4.0'
  pod 'SwiftSoup'

  # Optional: include GTMAppAuth explicitly if you need to convert Google tokens
  # pod 'GTMAppAuth'

  # Optional: include FirebaseAppCheck if you want AppCheck
  pod 'FirebaseAppCheck'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    end
  end
end