cmake_minimum_required(VERSION 3.15)
project(carblang LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreadedDLL")

set(CORE_SOURCES
    src/core/core.cpp
    src/core/error.cpp
    src/core/scanner.cpp
    src/core/token.cpp
    src/core/vm.cpp
    src/core/parser.cpp
    src/core/compiler.cpp
    src/core/module.cpp
    src/html/page.cpp
    src/html/tag.cpp
    src/html/components.cpp
)

set(RAYLIB_PATH "C:/dev/native_raylib" CACHE PATH "Local raylib installation")
if(WIN32 AND EXISTS "${RAYLIB_PATH}/include/raylib.h")
    add_library(carblang_raylib INTERFACE)
    target_include_directories(carblang_raylib INTERFACE "${RAYLIB_PATH}/include")
    target_link_directories(carblang_raylib INTERFACE "${RAYLIB_PATH}/lib")
    target_link_libraries(carblang_raylib INTERFACE raylib opengl32 gdi32 winmm)
else()
    include(FetchContent)
    set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
    FetchContent_Declare(raylib
        GIT_REPOSITORY https://github.com/raysan5/raylib.git
        GIT_TAG 5.5
        GIT_SHALLOW TRUE
    )
    FetchContent_MakeAvailable(raylib)
    add_library(carblang_raylib INTERFACE)
    target_link_libraries(carblang_raylib INTERFACE raylib)
endif()

add_library(core STATIC ${CORE_SOURCES})
target_include_directories(core PUBLIC
    ${CMAKE_SOURCE_DIR}/include
    ${CMAKE_SOURCE_DIR}/include/core
    ${CMAKE_SOURCE_DIR}/src/html
)
target_link_libraries(core PUBLIC carblang_raylib)

add_executable(carblang src/carblang.cpp)
target_link_libraries(carblang PRIVATE core)
set_target_properties(carblang PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
)