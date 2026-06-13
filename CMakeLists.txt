cmake_minimum_required(VERSION 3.25)
project(audio-visualizer LANGUAGES CXX CUDA)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED True)
set(CMAKE_CUDA_STANDARD 20)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
#Blackwellを指定
set(CMAKE_CUDA_ARCHITECTURES native)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

#Toolkitを探す
find_package(CUDAToolkit REQUIRED)

include(ExternalProject)
set(NCURSES_INSTALL_DIR ${CMAKE_BINARY_DIR}/ncurses-install)
ExternalProject_Add(ncurses
    URL https://ftp.gnu.org/pub/gnu/ncurses/ncurses-6.4.tar.gz
    PREFIX ${CMAKE_BINARY_DIR}/ncurses
    CONFIGURE_COMMAND CC=${CMAKE_C_COMPILER} CXX=${CMAKE_CXX_COMPILER} <SOURCE_DIR>/configure --prefix=${NCURSES_INSTALL_DIR} --with-shared --without-debug --without-cxx --enable-widec
    BUILD_COMMAND make
    INSTALL_COMMAND make install
)

find_package(PkgConfig REQUIRED)
pkg_check_modules(PULSE REQUIRED libpulse-simple)

# ソースファイル
set(SOURCES
    src/main.cu
    src/SignalFacade.cu
    src/Recorder.cpp
    src/WindowFunction.cu
    src/BarManager.cu
    src/Renderer.cpp
    src/DataBinner.cu
    src/PowerCalculator.cu
)

# 実行ファイルの作成
add_executable(${PROJECT_NAME} ${SOURCES})


# インクルードディレクトリの追加
target_include_directories(${PROJECT_NAME} PRIVATE
  ${PROJECT_SOURCE_DIR}/src
  ${CUDAToolkit_INCLUDE_DIRS}
  ${NCURSES_INSTALL_DIR}/include
  ${NCURSES_INSTALL_DIR}/include/ncursesw
)
target_link_libraries(${PROJECT_NAME} PRIVATE
  CUDA::cufft
  CUDA::cudart
  ${PULSE_LIBRARIES}
  ${NCURSES_INSTALL_DIR}/lib/libncursesw.so
)

