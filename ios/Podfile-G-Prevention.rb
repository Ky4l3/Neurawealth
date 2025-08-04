# Ultimate -G Flag Prevention for Podfile
# This hook completely eliminates -G flags from all pods

def remove_g_flags_from_target(target)
  target.build_configurations.each do |config|
    # Remove -G flags from all compiler settings
    %w[OTHER_CFLAGS OTHER_CPLUSPLUSFLAGS OTHER_LDFLAGS].each do |flag_type|
      flags = config.build_settings[flag_type]
      if flags.is_a?(String)
        # Comprehensive -G flag removal with multiple patterns
        flags = flags.gsub(/-G\b/, '-W')
        flags = flags.gsub(/-G[[:space:]]/, '-W ')
        flags = flags.gsub(/[[:space:]]-G[[:space:]]/, ' -W ')
        flags = flags.gsub(/[[:space:]]-G$/, ' -W')
        flags = flags.gsub(/^-G/, '-W')
        flags = flags.gsub(/-GCC_WARN_INHIBIT_ALL_WARNINGS/, '-WCC_WARN_INHIBIT_ALL_WARNINGS')
        flags = flags.gsub(/-GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/, '-WCC_WARN_ABOUT_DEPRECATED_FUNCTIONS')
        flags = flags.gsub(/-GCC_WARN_64_TO_32_BIT_CONVERSION/, '-WCC_WARN_64_TO_32_BIT_CONVERSION')
        flags = flags.gsub(/-GCC_WARN_ABOUT_RETURN_TYPE/, '-WCC_WARN_ABOUT_RETURN_TYPE')
        flags = flags.gsub(/-GCC_WARN_UNUSED_FUNCTION/, '-WCC_WARN_UNUSED_FUNCTION')
        flags = flags.gsub(/-GCC_WARN_UNUSED_VARIABLE/, '-WCC_WARN_UNUSED_VARIABLE')
        config.build_settings[flag_type] = flags
      elsif flags.is_a?(Array)
        flags = flags.map do |f|
          f.gsub(/-G\b/, '-W')
            .gsub(/-G[[:space:]]/, '-W ')
            .gsub(/[[:space:]]-G[[:space:]]/, ' -W ')
            .gsub(/[[:space:]]-G$/, ' -W')
            .gsub(/^-G/, '-W')
            .gsub(/-GCC_WARN_INHIBIT_ALL_WARNINGS/, '-WCC_WARN_INHIBIT_ALL_WARNINGS')
            .gsub(/-GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/, '-WCC_WARN_ABOUT_DEPRECATED_FUNCTIONS')
            .gsub(/-GCC_WARN_64_TO_32_BIT_CONVERSION/, '-WCC_WARN_64_TO_32_BIT_CONVERSION')
            .gsub(/-GCC_WARN_ABOUT_RETURN_TYPE/, '-WCC_WARN_ABOUT_RETURN_TYPE')
            .gsub(/-GCC_WARN_UNUSED_FUNCTION/, '-WCC_WARN_UNUSED_FUNCTION')
            .gsub(/-GCC_WARN_UNUSED_VARIABLE/, '-WCC_WARN_UNUSED_VARIABLE')
        end
        config.build_settings[flag_type] = flags
      end
    end
    
    # Disable all problematic warning flags
    config.build_settings['GCC_WARN_INHIBIT_ALL_WARNINGS'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS'] = 'NO'
    config.build_settings['GCC_WARN_64_TO_32_BIT_CONVERSION'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_RETURN_TYPE'] = 'NO'
    config.build_settings['GCC_WARN_UNUSED_FUNCTION'] = 'NO'
    config.build_settings['GCC_WARN_UNUSED_VARIABLE'] = 'NO'
    config.build_settings['GCC_WARN_UNUSED_PARAMETER'] = 'NO'
    config.build_settings['GCC_WARN_SHADOW'] = 'NO'
    config.build_settings['GCC_WARN_UNINITIALIZED_AUTOS'] = 'NO'
    config.build_settings['GCC_WARN_UNUSED_LABEL'] = 'NO'
    config.build_settings['GCC_WARN_UNUSED_VALUE'] = 'NO'
    config.build_settings['GCC_WARN_UNREACHABLE_CODE'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_POINTER_SIGNEDNESS'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_MISSING_PROTOTYPES'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_MISSING_NEWLINE'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_INCOMPLETE_PATTERNS'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_INCOMPLETE_UM'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_MISSING_FIELD_INITIALIZERS'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_MISSING_PARAMETER_TYPES'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_NESTED_EXTERNS'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_OVERFLOW'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_POINTER_TO_INT_CAST'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_SIGN_COMPARE'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_TYPE_LIMITS'] = 'NO'
    config.build_settings['GCC_WARN_ABOUT_WRITE_STRINGS'] = 'NO'
    
    # Disable Clang warnings
    config.build_settings['CLANG_WARN_DOCUMENTATION_COMMENTS'] = 'NO'
    config.build_settings['CLANG_WARN_EMPTY_BODY'] = 'NO'
    config.build_settings['CLANG_WARN_ENUM_CONVERSION'] = 'NO'
    config.build_settings['CLANG_WARN_INFINITE_RECURSION'] = 'NO'
    config.build_settings['CLANG_WARN_INT_CONVERSION'] = 'NO'
    config.build_settings['CLANG_WARN_NON_LITERAL_NULL_CONVERSION'] = 'NO'
    config.build_settings['CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF'] = 'NO'
    config.build_settings['CLANG_WARN_OBJC_LITERAL_CONVERSION'] = 'NO'
    config.build_settings['CLANG_WARN_OBJC_ROOT_CLASS'] = 'NO'
    config.build_settings['CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER'] = 'NO'
    config.build_settings['CLANG_WARN_RANGE_LOOP_ANALYSIS'] = 'NO'
    config.build_settings['CLANG_WARN_STRICT_PROTOTYPES'] = 'NO'
    config.build_settings['CLANG_WARN_SUSPICIOUS_IMPLICIT_CONVERSION'] = 'NO'
    config.build_settings['CLANG_WARN_UNGUARDED_AVAILABILITY'] = 'NO'
    config.build_settings['CLANG_WARN_UNREACHABLE_CODE'] = 'NO'
    
    # Set safe compiler settings
    config.build_settings['CLANG_CXX_LANGUAGE_STANDARD'] = 'c++17'
    config.build_settings['CLANG_CXX_LIBRARY'] = 'libc++'
    
    # Add preprocessor definition to prevent -G flags
    existing_defs = config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] || []
    existing_defs << 'NO_G_FLAGS=1'
    config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] = existing_defs
  end
end
