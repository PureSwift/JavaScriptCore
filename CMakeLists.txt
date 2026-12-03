# Builds JavaScriptCoreSwift as a shared Swift library for a system image
# (Buildroot and the like), where Swift modules live in the compiler's resource
# directory and programs link them like the system's own libraries.
#
# SwiftPM (Package.swift) stays the way to develop and test it. The engine is
# whatever pkg-config module provides JavaScriptCore's C API: the JSCOnly port
# Scripts/build-engine.sh installs ("javascriptcore", the default), or WPE
# WebKit's ("wpe-webkit-2.0") or WebKitGTK's ("javascriptcoregtk-6.0"), whose
# headers include <JavaScriptCore/JavaScript.h> the same way.

cmake_minimum_required(VERSION 3.22...4.2)

if(POLICY CMP0157)
  # Swift's new build model: modules are emitted on their own, in parallel.
  cmake_policy(SET CMP0157 NEW)
endif()

project(JavaScriptCore
  LANGUAGES Swift)

option(BUILD_SHARED_LIBS "Build shared libraries" ON)
set(JAVASCRIPTCORE_PKG_CONFIG "javascriptcore" CACHE STRING
  "The pkg-config module that provides JavaScriptCore's C API")

set(CMAKE_Swift_LANGUAGE_VERSION 6)

set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_Swift_MODULE_DIRECTORY ${CMAKE_BINARY_DIR}/swift)

list(APPEND CMAKE_MODULE_PATH ${PROJECT_SOURCE_DIR}/cmake/modules)
include(JavaScriptCoreSupport)

find_package(PkgConfig REQUIRED)

add_subdirectory(Sources)
