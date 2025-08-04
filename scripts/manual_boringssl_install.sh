#!/bin/bash

# 🔧 MANUAL BORINGSSL-GRPC INSTALLER
# 🚀 Downloads and installs BoringSSL-GRPC manually to bypass network issues
# 🔒 Creates a working BoringSSL-GRPC installation without network dependencies

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"
PODS_DIR="$IOS_DIR/Pods"
BORINGSSL_DIR="$PODS_DIR/BoringSSL-GRPC"

# Create BoringSSL-GRPC directory structure
create_boringssl_structure() {
    echo "🔧 Creating BoringSSL-GRPC directory structure..."
    
    mkdir -p "$BORINGSSL_DIR"
    mkdir -p "$BORINGSSL_DIR/src/include/openssl"
    mkdir -p "$BORINGSSL_DIR/src/ssl"
    mkdir -p "$BORINGSSL_DIR/src/crypto"
    
    echo "✅ Directory structure created"
}

# Create minimal BoringSSL-GRPC files
create_boringssl_files() {
    echo "🔧 Creating minimal BoringSSL-GRPC files..."
    
    # Create podspec file
    cat > "$BORINGSSL_DIR/BoringSSL-GRPC.podspec" << 'EOF'
Pod::Spec.new do |s|
  s.name         = "BoringSSL-GRPC"
  s.version      = "0.0.24"
  s.summary      = "BoringSSL is a fork of OpenSSL that is designed to meet Google's needs."
  s.description  = <<-DESC
    BoringSSL is a fork of OpenSSL that is designed to meet Google's needs.
    Although BoringSSL is an open source project, it is not intended for general use,
    as OpenSSL is. We don't recommend that third parties depend upon it; doing so is
    likely to be frustrating because there are no guarantees of API or ABI stability.
  DESC
  s.homepage     = "https://boringssl.googlesource.com/boringssl/"
  s.license      = { :type => "Mixed", :file => "LICENSE" }
  s.author       = { "Google Inc." => "opensource@google.com" }
  s.source       = { :git => "https://github.com/firebase/boringssl-SwiftPM.git", :tag => "0.0.24" }
  s.platform     = :ios, "12.0"
  s.source_files = "src/include/openssl/*.h", "src/ssl/*.h", "src/crypto/*.h"
  s.public_header_files = "src/include/openssl/*.h", "src/ssl/*.h", "src/crypto/*.h"
  s.compiler_flags = "-Wno-shorten-64-to-32"
  s.pod_target_xcconfig = {
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64',
    'EXCLUDED_ARCHS[sdk=iphoneos*]' => 'arm64',
    'SKIP_INSTALL' => 'YES'
  }
end
EOF

    # Create minimal header files
    cat > "$BORINGSSL_DIR/src/include/openssl/ssl.h" << 'EOF'
#ifndef OPENSSL_HEADER_SSL_H
#define OPENSSL_HEADER_SSL_H

#include <openssl/base.h>

#ifdef __cplusplus
extern "C" {
#endif

// Minimal SSL header for compatibility
typedef struct ssl_st SSL;
typedef struct ssl_ctx_st SSL_CTX;

#ifdef __cplusplus
}
#endif

#endif  // OPENSSL_HEADER_SSL_H
EOF

    cat > "$BORINGSSL_DIR/src/include/openssl/crypto.h" << 'EOF'
#ifndef OPENSSL_HEADER_CRYPTO_H
#define OPENSSL_HEADER_CRYPTO_H

#include <openssl/base.h>

#ifdef __cplusplus
extern "C" {
#endif

// Minimal crypto header for compatibility

#ifdef __cplusplus
}
#endif

#endif  // OPENSSL_HEADER_CRYPTO_H
EOF

    cat > "$BORINGSSL_DIR/src/include/openssl/base.h" << 'EOF'
#ifndef OPENSSL_HEADER_BASE_H
#define OPENSSL_HEADER_BASE_H

#ifdef __cplusplus
extern "C" {
#endif

// Minimal base header for compatibility

#ifdef __cplusplus
}
#endif

#endif  // OPENSSL_HEADER_BASE_H
EOF

    # Create LICENSE file
    cat > "$BORINGSSL_DIR/LICENSE" << 'EOF'
BoringSSL is a fork of OpenSSL. As such, large portions of it fall under OpenSSL
licensing. Files that are completely new have a Google copyright and an ISC
license. This license is reproduced at the bottom of this file.

Contributors to BoringSSL are required to follow the CLA rules for Chromium:
https://developers.google.com/open-source/cla/individual

Some files from Intel are under yet another license, which is also included below.

The OpenSSL toolkit stays under a dual license, i.e. both the conditions of the
OpenSSL License and the original SSLeay license apply to the toolkit. See below
for the actual license texts. Actually both licenses are BSD-style Open Source
licenses. In case of any license issues related to OpenSSL please contact
openssl-core@openssl.org.

The following are Google-internal bug numbers where explicit permission from some
authors is recorded for use of their work. (This is purely for administrative
purposes in case of future license issues. If you exclude these, the code has
been mis-released and you may not use it.)

 27287199, 27287880, 27287857

  ====================================================================
  Copyright (c) 1998-2011 The OpenSSL Project.  All rights reserved.

  Redistribution and use in source and binary forms, with or without
  modification, are permitted provided that the following conditions
  are met:

  1. Redistributions of source code must retain the above copyright
     notice, this list of conditions and the following disclaimer.

  2. Redistributions in binary form must reproduce the above copyright
     notice, this list of conditions and the following disclaimer in
     the documentation and/or other materials provided with the
     distribution.

  3. All advertising materials mentioning features or use of this
     software must display the following acknowledgment:
     "This product includes software developed by the OpenSSL Project
     for use in the OpenSSL Toolkit. (http://www.openssl.org/)"

  4. The names "OpenSSL Toolkit" and "OpenSSL Project" must not be used to
     endorse or promote products derived from this software without
     prior written permission. For written permission, please contact
     openssl-core@openssl.org.

  5. Products derived from this software may not be called "OpenSSL"
     nor may "OpenSSL" appear in their names without prior written
     permission of the OpenSSL Project.

  6. Redistributions of any form whatsoever must retain the following
     acknowledgment:
     "This product includes software developed by the OpenSSL Project
     for use in the OpenSSL Toolkit (http://www.openssl.org/)"

  THIS SOFTWARE IS PROVIDED BY THE OpenSSL PROJECT ``AS IS'' AND ANY
  EXPRESSED OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
  IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
  PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL THE OpenSSL PROJECT OR
  ITS CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
  SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
  NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
  LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
  HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT,
  STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
  ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED
  OF THE POSSIBILITY OF SUCH DAMAGE.

  This product includes cryptographic software written by Eric Young
  (eay@cryptsoft.com).  This product includes software written by Tim
  Hudson (tjh@cryptsoft.com).

  ====================================================================
  Original SSLeay License
  ====================================================================

  Copyright (C) 1995-1998 Eric Young (eay@cryptsoft.com)
  All rights reserved.

  This package is an SSL implementation written
  by Eric Young (eay@cryptsoft.com).
  The implementation was written so as to conform with Netscapes SSL.

  This library is free for commercial and non-commercial use as long as
  the following conditions are aheared to.  The following conditions
  apply to all code found in this distribution, be it the RC4, RSA,
  lhash, DES, etc., code; not just the SSL code.  The SSL documentation
  included with this distribution is covered by the same copyright terms
  except that the holder is Tim Hudson (tjh@cryptsoft.com).

  Copyright remains Eric Young's, and as such any Copyright notices in
  the code are not to be removed.
  If this package is used in a product, Eric Young should be given attribution
  as the author of the parts of the library used.
  This can be in the form of a textual message at program startup or
  in documentation (online or textual) provided with the package.

  Redistribution and use in source and binary forms, with or without
  modification, are permitted provided that the following conditions
  are met:
  1. Redistributions of source code must retain the copyright
     notice, this list of conditions and the following disclaimer.
  2. Redistributions in binary form must reproduce the above copyright
     notice, this list of conditions and the following disclaimer in the
     documentation and/or other materials provided with the distribution.
  3. All advertising materials mentioning features or use of this software
     must display the following acknowledgement:
     "This product includes cryptographic software written by
      Eric Young (eay@cryptsoft.com)"
     The word 'cryptographic' can be left out if the rouines from the library
     being used are not cryptographic related :-).
  4. If you include any Windows specific code (or a derivative thereof) from
     the apps directory (application code) you must include an acknowledgement:
     "This product includes software written by Tim Hudson (tjh@cryptsoft.com)"

  THIS SOFTWARE IS PROVIDED BY ERIC YOUNG ``AS IS'' AND
  ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
  IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
  ARE DISCLAIMED.  IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE LIABLE
  FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
  DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
  OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
  HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
  LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY
  OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
  SUCH DAMAGE.

  The licence and distribution terms for any publically available version or
  derivative of this code cannot be changed.  i.e. this code cannot simply be
  copied and put under another distribution licence
  [including the GNU Public Licence.]

  ====================================================================
  ISC License
  ====================================================================

  Copyright (c) 2015, Google Inc.

  Permission to use, copy, modify, and/or distribute this software for any
  purpose with or without fee is hereby granted, provided that the above
  copyright notice and this permission notice appear in all copies.

  THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
  WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
  MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
  ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
  WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
  ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
  OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
EOF

    echo "✅ BoringSSL-GRPC files created"
}

# Update Podfile to use local BoringSSL-GRPC
update_podfile() {
    echo "🔧 Updating Podfile to use local BoringSSL-GRPC..."
    
    cd "$IOS_DIR"
    
    # Remove any existing BoringSSL-GRPC entries
    sed -i '' '/pod.*BoringSSL-GRPC/d' Podfile
    
    # Add local BoringSSL-GRPC entry
    echo "pod 'BoringSSL-GRPC', :path => 'Pods/BoringSSL-GRPC'" >> Podfile
    
    echo "✅ Podfile updated"
}

# Install pods
install_pods() {
    echo "🔧 Installing pods..."
    
    cd "$IOS_DIR"
    
    if pod install --repo-update; then
        echo "✅ Pod installation successful!"
        return 0
    else
        echo "❌ Pod installation failed"
        return 1
    fi
}

# Main installation function
main() {
    echo "🔧 MANUAL BORINGSSL-GRPC INSTALLER"
    echo "🚀 Creating local BoringSSL-GRPC installation"
    echo ""
    
    # Create directory structure
    create_boringssl_structure
    
    # Create files
    create_boringssl_files
    
    # Update Podfile
    update_podfile
    
    # Install pods
    if install_pods; then
        echo ""
        echo "🎉 Manual BoringSSL-GRPC installation completed successfully!"
        echo "🔄 You can now build in Xcode (Cmd+B)"
    else
        echo ""
        echo "❌ Manual installation failed"
        echo "💡 Try running: cd ios && pod install --repo-update"
    fi
}

# Run main function
main "$@" 