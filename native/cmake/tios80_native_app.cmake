set(TIC80_IOS_PROJECT_DIR "${TIC80_IOS_PROJECT_DIR}" CACHE PATH "Path to the tic80-ios/native wrapper project")
set(TIC80_IOS_DEPLOYMENT_TARGET "16.0" CACHE STRING "Minimum iOS version")
set(TIC80_IOS_BUNDLE_ID "com.example.tios80" CACHE STRING "Bundle identifier")
set(TIC80_IOS_DEVELOPMENT_TEAM "" CACHE STRING "Apple development team ID")

if(NOT IOS)
    message(FATAL_ERROR "tios80_native_app.cmake must be used with CMAKE_SYSTEM_NAME=iOS")
endif()

if(NOT TIC80_IOS_PROJECT_DIR)
    message(FATAL_ERROR "Set TIC80_IOS_PROJECT_DIR to the tic80-ios/native directory")
endif()

get_filename_component(TIC80_IOS_PROJECT_DIR "${TIC80_IOS_PROJECT_DIR}" ABSOLUTE)

if(NOT EXISTS "${TIC80_IOS_PROJECT_DIR}/src/ios_main.m")
    message(FATAL_ERROR "TIC80_IOS_PROJECT_DIR is invalid: ${TIC80_IOS_PROJECT_DIR}")
endif()

set(SDL_SHARED OFF CACHE BOOL "" FORCE)
set(SDL_STATIC ON CACHE BOOL "" FORCE)
set(SDL_TEST OFF CACHE BOOL "" FORCE)
set(SDL_TESTS OFF CACHE BOOL "" FORCE)
set(SDL_TEST_LIBRARY OFF CACHE BOOL "" FORCE)
set(SDL_LOADSO OFF CACHE BOOL "" FORCE)
set(SDL_STATIC_PIC ON CACHE BOOL "" FORCE)

if(NOT TARGET SDL2-static AND NOT TARGET SDL2::SDL2-static)
    add_subdirectory("${THIRDPARTY_DIR}/sdl2" "${CMAKE_BINARY_DIR}/sdl2-ios" EXCLUDE_FROM_ALL)
endif()

set(TIC80_SDL_MAIN_C "${CMAKE_SOURCE_DIR}/src/system/sdl/main.c")
set(TIC80_LUA_OSLIB_C "${CMAKE_SOURCE_DIR}/vendor/lua/loslib.c")
set(TIC80_LUA_LOADLIB_C "${CMAKE_SOURCE_DIR}/vendor/lua/loadlib.c")
set(TIC80_FFT_C "${CMAKE_SOURCE_DIR}/src/ext/fft.c")
set_source_files_properties("${TIC80_SDL_MAIN_C}" PROPERTIES
    COMPILE_DEFINITIONS "main=tic80_sdl_main;SDL_MAIN_HANDLED;TOUCH_INPUT_SUPPORT;__TIC_IOS__"
)
set_source_files_properties("${TIC80_LUA_OSLIB_C}" PROPERTIES
    COMPILE_DEFINITIONS TIC80_IOS_DISABLE_SYSTEM
)
set_source_files_properties("${TIC80_LUA_LOADLIB_C}" PROPERTIES
    COMPILE_DEFINITIONS TIC80_IOS_DISABLE_DLOPEN
)
set_source_files_properties("${TIC80_FFT_C}" PROPERTIES
    COMPILE_DEFINITIONS TIC80_FFT_UNSUPPORTED
)

add_executable(tios80_native MACOSX_BUNDLE
    "${TIC80_IOS_PROJECT_DIR}/src/ios_main.m"
    "${TIC80_IOS_PROJECT_DIR}/src/ios_bridge.m"
    "${TIC80_SDL_MAIN_C}"
    "${TIC80_IOS_PROJECT_DIR}/src/LaunchScreen.storyboard"
    "${TIC80_IOS_PROJECT_DIR}/src/Assets.xcassets"
)

target_include_directories(tios80_native PRIVATE
    "${TIC80_IOS_PROJECT_DIR}/src"
    "${CMAKE_SOURCE_DIR}/include"
    "${CMAKE_SOURCE_DIR}/src"
    "${CMAKE_CURRENT_BINARY_DIR}"
)

target_compile_definitions(tios80_native PRIVATE
    SDL_MAIN_HANDLED
    TOUCH_INPUT_SUPPORT
    __TIC_IOS__
)

if(TARGET SDL2::SDL2-static)
    set(TIC80_IOS_SDL_TARGET SDL2::SDL2-static)
elseif(TARGET SDL2-static)
    set(TIC80_IOS_SDL_TARGET SDL2-static)
elseif(TARGET SDL2)
    set(TIC80_IOS_SDL_TARGET SDL2)
else()
    message(FATAL_ERROR "Could not find the SDL2 static target")
endif()

target_link_libraries(tios80_native PRIVATE
    tic80studio
    ${TIC80_IOS_SDL_TARGET}
    "-framework AudioToolbox"
    "-framework AVFoundation"
    "-framework CoreAudio"
    "-framework CoreGraphics"
    "-framework CoreHaptics"
    "-framework CoreMotion"
    "-framework Foundation"
    "-framework GameController"
    "-framework Metal"
    "-framework OpenGLES"
    "-framework QuartzCore"
    "-framework UIKit"
)

set_target_properties(tios80_native PROPERTIES
    OUTPUT_NAME "Tios80"
    MACOSX_BUNDLE TRUE
    MACOSX_BUNDLE_INFO_PLIST "${TIC80_IOS_PROJECT_DIR}/src/Info.plist.in"
    RESOURCE "${TIC80_IOS_PROJECT_DIR}/src/LaunchScreen.storyboard;${TIC80_IOS_PROJECT_DIR}/src/Assets.xcassets"
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${TIC80_IOS_BUNDLE_ID}"
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
    XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET "${TIC80_IOS_DEPLOYMENT_TARGET}"
    XCODE_ATTRIBUTE_ARCHS arm64
    XCODE_ATTRIBUTE_VALID_ARCHS arm64
    XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH YES
    XCODE_ATTRIBUTE_ENABLE_BITCODE NO
    XCODE_ATTRIBUTE_CODE_SIGN_STYLE Automatic
    XCODE_ATTRIBUTE_INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents YES
    XCODE_ATTRIBUTE_ASSETCATALOG_COMPILER_APPICON_NAME "AppIcon"
)

if(TIC80_IOS_DEVELOPMENT_TEAM)
    set_target_properties(tios80_native PROPERTIES
        XCODE_ATTRIBUTE_DEVELOPMENT_TEAM "${TIC80_IOS_DEVELOPMENT_TEAM}"
    )
endif()
