#!/bin/bash

# Environment setup to prevent -G flags
export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
export CLANG_WARN_DOCUMENTATION_COMMENTS=NO
export GCC_WARN_64_TO_32_BIT_CONVERSION=NO
export GCC_WARN_ABOUT_RETURN_TYPE=NO
export GCC_WARN_UNUSED_FUNCTION=NO
export GCC_WARN_UNUSED_VARIABLE=NO

# Add to shell profile
SHELL_PROFILE="$HOME/.zshrc"
if [ -f "$HOME/.bash_profile" ]; then
    SHELL_PROFILE="$HOME/.bash_profile"
fi

# Add environment variables to shell profile
if ! grep -q "GCC_WARN_INHIBIT_ALL_WARNINGS=NO" "$SHELL_PROFILE"; then
    echo "" >> "$SHELL_PROFILE"
    echo "# NeuraWealth -G flag prevention" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_INHIBIT_ALL_WARNINGS=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO" >> "$SHELL_PROFILE"
    echo "export CLANG_WARN_DOCUMENTATION_COMMENTS=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_64_TO_32_BIT_CONVERSION=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_ABOUT_RETURN_TYPE=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_UNUSED_FUNCTION=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_UNUSED_VARIABLE=NO" >> "$SHELL_PROFILE"
    echo "✅ Added -G prevention environment variables to $SHELL_PROFILE"
fi
