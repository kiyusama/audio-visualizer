
cmake_minimum_required(VERSION 3.15)
project(audio-visualizer)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED True)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

include(ExternalProject)

set(NCURSES_INSTALL_DIR ${CMAKE_BINARY_DIR}/ncurses-install)
ExternalProject_Add(ncurses
    URL https://ftp.gnu.org/pub/gnu/ncurses/ncurses-6.4.tar.gz
    PREFIX ${CMAKE_BINARY_DIR}/ncurses
    CONFIGURE_COMMAND CC=${CMAKE_C_COMPILER} CXX=${CMAKE_CXX_COMPILER} <SOURCE_DIR>/configure --prefix=${NCURSES_INSTALL_DIR} --with-shared --without-debug --without-cxx
    BUILD_COMMAND make
    INSTALL_COMMAND make install
)

find_package(PkgConfig REQUIRED)
pkg_check_modules(PULSE REQUIRED libpulse-simple)

# ソースファイル
set(SOURCES
    src/main.cpp
)

# 実行ファイルの作成
add_executable(${PROJECT_NAME} ${SOURCES})


# インクルードディレクトリの追加
target_include_directories(${PROJECT_NAME} PRIVATE
  ${PROJECT_SOURCE_DIR}/src
  ${NCURSES_INSTALL_DIR}/include
)
target_link_libraries(${PROJECT_NAME} PRIVATE
  ${PULSE_LIBRARIES}
  ${NCURSES_INSTALL_DIR}/lib/libncurses.so
)

