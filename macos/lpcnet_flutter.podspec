Pod::Spec.new do |s|
  s.name             = 'lpcnet_flutter'
  s.version          = '0.1.0'
  s.summary          = 'Flutter FFI plugin wrapping LPCNet speech codec.'
  s.homepage         = 'https://github.com/xiph/LPCNet'
  s.license          = { :type => 'BSD-3-Clause', :file => '../src/lpcnet/COPYING' }
  s.author           = { 'MeshCore SAR' => 'noreply@example.com' }
  s.source           = { :path => '.' }

  s.platform              = :osx, '10.14'
  s.swift_version         = '5.0'
  s.source_files = 'Classes/**/*'
  s.public_header_files = []
  s.pod_target_xcconfig = {
    'HEADER_SEARCH_PATHS' => "$(PODS_TARGET_SRCROOT)/../src/lpcnet/include $(PODS_TARGET_SRCROOT)/../src/lpcnet/src",
    'GCC_PREPROCESSOR_DEFINITIONS' => 'LPCNET_BUILD=1 DISABLE_DOT_PROD=1',
    'DEFINES_MODULE' => 'YES',
  }

  s.dependency 'FlutterMacOS'
end
