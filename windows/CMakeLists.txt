cmake_minimum_required(VERSION 3.14)
project(attendance_app LANGUAGES CXX)

set(BINARY_NAME "attendance_app")

cmake_policy(SET CMP0063 NEW)

set(CMAKE_CXX_STANDARD 17)

find_package(FlutterWindows REQUIRED)
include(${FLUTTER_WINDOWS_CMAKE})

add_executable(${BINARY_NAME} WIN32
  "runner/main.cpp"
  "runner/win32_window.cpp"
  "runner/flutter_window.cpp"
  "${FLUTTER_WINDOWS_GENERATED_SOURCES}"
)

target_link_libraries(${BINARY_NAME} PRIVATE
  flutter_windows_plugin
  ${ADDITIONAL_LIBRARIES}
)

target_include_directories(${BINARY_NAME} PRIVATE
  "${CMAKE_SOURCE_DIR}"
)

set_target_properties(${BINARY_NAME} PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/runner"
  VS_DEBUGGER_WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
)

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${INSTALL_BUNDLE_BIN_DIR}")
