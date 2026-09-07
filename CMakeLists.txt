# Copyright 2026 NXP
#
# SPDX-License-Identifier: MIT

cmake_minimum_required(VERSION 3.28)

project(gopoint VERSION 5.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt6 6.2 REQUIRED COMPONENTS
    Core
    Qml
    Quick)

find_package(Curses REQUIRED)

add_executable(gopoint
    main.cpp
    engine/Demo.cpp
    engine/Demo.h
    engine/DemoManager.cpp
    engine/DemoManager.h
    engine/DemoPage.cpp
    engine/DemoPage.h
    engine/DemoFilterModel.cpp
    engine/DemoFilterModel.h
    engine/NavConstants.h
    engine/WiFiManager.cpp
    engine/WiFiManager.h
    engine/SettingsManager.cpp
    engine/SettingsManager.h
    tui/TUIWindow.cpp
    tui/TUIWindow.h
    qml.qrc
)

target_compile_definitions(gopoint PRIVATE
    QT_DEPRECATED_WARNINGS
    APP_VERSION="${PROJECT_VERSION}"
)

target_link_libraries(gopoint PRIVATE
    Qt6::Core
    Qt6::Qml
    Qt6::Quick
    ${CURSES_LIBRARIES}
    menu
    panel
)

target_include_directories(gopoint PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CURSES_INCLUDE_DIRS}
)

install(TARGETS gopoint
    RUNTIME DESTINATION /opt/gopoint/bin
)

install(FILES
    scripts/wificonnect.sh
    scripts/wifiscan.sh
    scripts/wifidisconnect.sh
    scripts/wifistatus.sh
    DESTINATION /opt/gopoint-apps/scripts/wifi
    PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE
                GROUP_READ GROUP_EXECUTE
                WORLD_READ WORLD_EXECUTE
)

# Optional API documentation target (does not affect the normal build).
# Only defined when Doxygen is available: `cmake --build . --target docs`.
find_package(Doxygen QUIET)
if(DOXYGEN_FOUND)
    add_custom_target(docs
        COMMAND ${DOXYGEN_EXECUTABLE} ${CMAKE_CURRENT_SOURCE_DIR}/Doxyfile
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        COMMENT "Generating API documentation with Doxygen"
        VERBATIM)
endif()
