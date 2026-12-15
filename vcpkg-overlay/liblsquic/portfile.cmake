if(VCPKG_TARGET_IS_WINDOWS)
  # The lib uses CMAKE_WINDOWS_EXPORT_ALL_SYMBOLS, at least until
  # https://github.com/litespeedtech/lsquic/pull/371 or similar is merged
  vcpkg_check_linkage(ONLY_STATIC_LIBRARY)
endif()

vcpkg_from_github(OUT_SOURCE_PATH SOURCE_PATH
    REPO litespeedtech/lsquic
    REF v${VERSION}
    SHA512 60459c8ee5e8a3b685333a150e34e1e091dee5a7a99f73a0a366390d796c937f751e035d10af393690cc704d2e0633a870614e0f465ab311d4fb0a1d65309e9e
    HEAD_REF master
    PATCHES 
        lsquic_conn_ssl.patch
)

# Submodules, at the commits lsquic v${VERSION} pins
vcpkg_from_github(OUT_SOURCE_PATH LSQPACK_SOURCE_PATH
    REPO litespeedtech/ls-qpack
    REF v2.7.0
    HEAD_REF master
    SHA512 2f2596486bb505feb3899ec20a94c52c1ee4b2bcda28f506f6ba5302dd3997fd18150a78428a3fd1944a5ba5ab17cc9b0c73ede9e90d3cf9dddf7bc2ab708438
)
if(NOT EXISTS "${SOURCE_PATH}/src/ls-hpack/CMakeLists.txt")
    file(REMOVE_RECURSE "${SOURCE_PATH}/src/liblsquic/ls-qpack")
    file(RENAME "${LSQPACK_SOURCE_PATH}" "${SOURCE_PATH}/src/liblsquic/ls-qpack")
endif()

vcpkg_from_github(OUT_SOURCE_PATH LSHPACK_SOURCE_PATH
    REPO litespeedtech/ls-hpack
    REF v2.3.5
    HEAD_REF master
    SHA512 acb6608d20586b2d842023245936c751387f2ee35cfe02ef97f649a20faae192e44ff699967810f0839b2b68b2fff7f33c39c38c82159625855a3d592708cfbf
)
if(NOT EXISTS "${SOURCE_PATH}/src/lshpack/CMakeLists.txt")
    file(REMOVE_RECURSE "${SOURCE_PATH}/src/lshpack")
    file(RENAME "${LSHPACK_SOURCE_PATH}" "${SOURCE_PATH}/src/lshpack")
endif()

# Configuration
vcpkg_find_acquire_program(PERL)

string(COMPARE EQUAL "${VCPKG_LIBRARY_LINKAGE}" "dynamic" LSQUIC_SHARED_LIB)

foreach(lib IN ITEMS ssl crypto)
  find_library(BORINGSSL_${lib}_RELEASE NAMES ${lib}
      PATHS "${CURRENT_INSTALLED_DIR}/lib" NO_DEFAULT_PATH REQUIRED)
  find_library(BORINGSSL_${lib}_DEBUG NAMES ${lib}d ${lib}
      PATHS "${CURRENT_INSTALLED_DIR}/debug/lib" NO_DEFAULT_PATH REQUIRED)
endforeach()

vcpkg_cmake_configure(
  SOURCE_PATH "${SOURCE_PATH}"
  OPTIONS
    "-DPERL=${PERL}"
    "-DPERL_EXECUTABLE=${PERL}"
    "-DLSQUIC_SHARED_LIB=${LSQUIC_SHARED_LIB}"
    -DLSQUIC_LIBSSL=BORINGSSL
    "-DSSLLIB_INCLUDE=${CURRENT_INSTALLED_DIR}/include"
    -DLSQUIC_ASAN=OFF
    -DLSQUIC_BIN=OFF
    -DLSQUIC_TESTS=OFF
  OPTIONS_RELEASE
    "-DLIBSSL_LIB_ssl=${BORINGSSL_ssl_RELEASE}"
    "-DLIBSSL_LIB_crypto=${BORINGSSL_crypto_RELEASE}"
  OPTIONS_DEBUG
    "-DLIBSSL_LIB_ssl=${BORINGSSL_ssl_DEBUG}"
    "-DLIBSSL_LIB_crypto=${BORINGSSL_crypto_DEBUG}"
    -DLSQUIC_DEVEL=ON
)

vcpkg_cmake_install()
if(VCPKG_TARGET_IS_WINDOWS)
  # Upstream removed installation of this header after merging changes
  file(INSTALL "${SOURCE_PATH}/wincompat/vc_compat.h" DESTINATION "${CURRENT_INSTALLED_DIR}/include/lsquic")
endif()

vcpkg_cmake_config_fixup(PACKAGE_NAME lsquic)

# Concatenate license files and install
vcpkg_install_copyright(FILE_LIST 
  "${SOURCE_PATH}/LICENSE" 
  "${SOURCE_PATH}/LICENSE.chrome"
)

# Remove duplicated include directory
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
