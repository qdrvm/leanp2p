vcpkg_check_linkage(ONLY_STATIC_LIBRARY)
vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO qdrvm/qtils
  REF 67a746180bfeb8136b90e468299a0bfda9def5c8
  SHA512 d85b3b844d92bc893350b9e960ed43a09de03e354bb27b28ab2f0eeaec531003d024100789e5f73ed7aa46841489af8afd3833796714d287e6a350bff94fce6d
)
vcpkg_cmake_configure(SOURCE_PATH "${SOURCE_PATH}")
vcpkg_cmake_install()
vcpkg_cmake_config_fixup(PACKAGE_NAME "qtils")
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
