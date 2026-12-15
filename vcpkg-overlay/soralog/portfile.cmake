vcpkg_check_linkage(ONLY_STATIC_LIBRARY)
vcpkg_from_github(
  OUT_SOURCE_PATH SOURCE_PATH
  REPO xDimon/soralog
  REF refs/tags/v${VERSION}
  SHA512 d085c35b10380570c2bef3c8284e83cd2aabf470189b68b43c55034d7a7a4e7dbfa2483b460eb58184379e1288cf585f3841c20e88cf106ced7b2828c08beeec
)
vcpkg_cmake_configure(SOURCE_PATH "${SOURCE_PATH}")
vcpkg_cmake_install()
vcpkg_cmake_config_fixup(PACKAGE_NAME "soralog" CONFIG_PATH "lib/cmake/soralog")
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
