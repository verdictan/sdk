Pod::Spec.new do |s|
  s.name = 'Verdictan'
  s.version = '0.1.0'
  s.summary = 'Objective-C client for the Verdictan gateway and control-plane API.'
  s.homepage = 'https://github.com/verdictan/sdk'
  s.license = { :type => 'MIT', :file => 'LICENSE' }
  s.author = 'Verdictan'
  s.source = { :git => 'https://github.com/verdictan/sdk.git', :tag => "v#{s.version}" }
  s.ios.deployment_target = '13.0'
  s.osx.deployment_target = '10.15'
  s.source_files = 'objectivec/*.{h,m}'
  s.frameworks = 'Foundation'
  s.requires_arc = true
end
