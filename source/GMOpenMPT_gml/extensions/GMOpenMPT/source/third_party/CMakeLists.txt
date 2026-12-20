# =============================================================================
# third_party: libopenmpt 0.8.10 (BSD-3-Clause) with minimp3 (CC0), stb_vorbis (MIT / public domain) and miniz (MIT), in
# libopenmpt/. Copied there by tools/vendor_libopenmpt.py, which also puts in the one change: GMOpenMPT's hook.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb
#    the static libraries they link.
#  - No mpg123, libogg, libvorbis or zlib: the small ones above do their work, and all licences stay permissive.
# =============================================================================
enable_language(C)
set(OMPT "${CMAKE_CURRENT_LIST_DIR}/libopenmpt")

add_library(ext_third_party INTERFACE)
target_include_directories(ext_third_party SYSTEM INTERFACE "${OMPT}" "${OMPT}/src" "${OMPT}/common" "${OMPT}/include")
target_compile_definitions(ext_third_party INTERFACE
  LIBOPENMPT_BUILD MPT_WITH_MINIZ MPT_WITH_MINIMP3 MPT_WITH_STBVORBIS STB_VORBIS_NO_PULLDATA_API STB_VORBIS_NO_STDIO)
if(MSVC)
  target_compile_options(ext_third_party INTERFACE /fp:precise /utf-8 /bigobj)
  target_compile_definitions(ext_third_party INTERFACE NOMINMAX _CRT_SECURE_NO_WARNINGS)
else()
  # The same sound on every platform: no fused multiply-add
  target_compile_options(ext_third_party INTERFACE -ffp-contract=off)
endif()

file(GLOB OMPT_SRCS CONFIGURE_DEPENDS "${OMPT}/common/*.cpp" "${OMPT}/soundlib/*.cpp" "${OMPT}/soundlib/plugins/*.cpp" "${OMPT}/soundlib/plugins/dmo/*.cpp"
  "${OMPT}/sounddsp/*.cpp" "${OMPT}/libopenmpt/*.cpp"
  "${OMPT}/include/miniz/miniz.c" "${OMPT}/include/minimp3/minimp3.c" "${OMPT}/include/stb_vorbis/stb_vorbis.c")
add_library(tp_openmpt OBJECT ${OMPT_SRCS})
set_target_properties(tp_openmpt PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_STANDARD 17 CXX_STANDARD_REQUIRED ON CXX_VISIBILITY_PRESET hidden C_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON)
target_link_libraries(tp_openmpt PRIVATE ext_third_party)
if(MSVC)
  # libopenmpt writes the names of its source files into error messages: without the folders of the build machine
  file(TO_NATIVE_PATH "${CMAKE_CURRENT_LIST_DIR}/" OMPT_TRIM)
  string(REGEX REPLACE "[\\\\]*$" "" OMPT_TRIM "${OMPT_TRIM}")
  target_compile_options(tp_openmpt PRIVATE /W0 /O2 $<$<COMPILE_LANGUAGE:CXX>:/EHsc> "/d1trimfile:${OMPT_TRIM}\\")
else()
  target_compile_options(tp_openmpt PRIVATE -w -O2 -ffunction-sections -fdata-sections "-ffile-prefix-map=${OMPT}=libopenmpt")
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_openmpt>)
target_link_libraries(${EXT_MAIN_TARGET} PRIVATE ext_third_party)

find_package(Threads)
if(Threads_FOUND)
  target_link_libraries(${EXT_MAIN_TARGET} PRIVATE Threads::Threads)
endif()
if(WIN32)
  target_link_libraries(${EXT_MAIN_TARGET} PRIVATE rpcrt4)
elseif(NOT APPLE)
  target_link_options(${EXT_MAIN_TARGET} PRIVATE -Wl,-z,defs -Wl,--gc-sections)
endif()
