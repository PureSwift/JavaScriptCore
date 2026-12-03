# Where JavaScriptCoreSwift installs, and how its modules are added.

# The Swift resource directory's name for the system: `linux`.
if(NOT SWIFT_SYSTEM_NAME)
  string(TOLOWER "${CMAKE_SYSTEM_NAME}" SWIFT_SYSTEM_NAME)
endif()

# The directory of the resource directory that holds modules for the
# target's architecture. When cross compiling, set this (or
# CMAKE_SYSTEM_PROCESSOR) to the target's.
if(NOT SWIFT_SYSTEM_ARCH)
  set(SWIFT_SYSTEM_ARCH "${CMAKE_SYSTEM_PROCESSOR}")
endif()

set(JAVASCRIPTCORE_INSTALL_LIBDIR "lib/swift/${SWIFT_SYSTEM_NAME}" CACHE STRING
  "Where libraries install, under the prefix")
set(JAVASCRIPTCORE_INSTALL_SWIFTMODULEDIR "${JAVASCRIPTCORE_INSTALL_LIBDIR}/${SWIFT_SYSTEM_ARCH}" CACHE STRING
  "Where Swift modules install, under the prefix")
set(JAVASCRIPTCORE_INSTALL_CMODULEDIR "lib/swift" CACHE STRING
  "Where C modules install, each in a directory of its name, under the prefix")

# Adds a Swift library, named for its module, from the Swift sources in
# Sources/<name>.
#
#   javascriptcore_add_library(<name>)
function(javascriptcore_add_library name)
  file(GLOB_RECURSE sources CONFIGURE_DEPENDS
    ${PROJECT_SOURCE_DIR}/Sources/${name}/*.swift)
  add_library(${name} ${sources})

  set_target_properties(${name} PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES ${CMAKE_Swift_MODULE_DIRECTORY})

  install(TARGETS ${name}
    ARCHIVE DESTINATION ${JAVASCRIPTCORE_INSTALL_LIBDIR}
    LIBRARY DESTINATION ${JAVASCRIPTCORE_INSTALL_LIBDIR}
    RUNTIME DESTINATION bin)
  # With CMP0195 the module is a directory of files, one set a triple, and
  # without it two files. install(FILES) copies either, but configuring again
  # over a build rejects a directory unless its path starts with a generator
  # expression.
  set(modules $<1:${CMAKE_Swift_MODULE_DIRECTORY}>)
  install(FILES
      ${modules}/${name}.swiftmodule
      ${modules}/${name}.swiftdoc
    DESTINATION ${JAVASCRIPTCORE_INSTALL_SWIFTMODULEDIR}
    OPTIONAL)
endfunction()

# Adds a C module over a system library: the module map and its header, in
# Sources/<name>, installed in the resource directory where Clang finds the
# module, as the Swift modules over it are built without library evolution and
# whoever imports them imports it as well. <pkg-config module> gives the
# library's header directories and libraries. Only those: its other C flags
# (WPE WebKit's -pthread and -D definitions) are not Swift compiler arguments,
# and JavaScriptCore's C API does not depend on them.
#
#   javascriptcore_add_c_module(<name> <pkg-config module>)
function(javascriptcore_add_c_module name module)
  pkg_check_modules(${name}_PC REQUIRED ${module})
  add_library(${name} INTERFACE)
  target_include_directories(${name} INTERFACE
    ${PROJECT_SOURCE_DIR}/Sources/${name}
    ${${name}_PC_INCLUDE_DIRS})
  target_link_libraries(${name} INTERFACE ${${name}_PC_LINK_LIBRARIES})
  install(FILES
      ${PROJECT_SOURCE_DIR}/Sources/${name}/module.modulemap
      ${PROJECT_SOURCE_DIR}/Sources/${name}/shim.h
    DESTINATION ${JAVASCRIPTCORE_INSTALL_CMODULEDIR}/${name})
endfunction()
