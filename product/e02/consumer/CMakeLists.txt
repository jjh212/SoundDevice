cmake_minimum_required(VERSION 3.20)
project(SoundDevicePcm LANGUAGES CXX)

if(NOT WIN32 OR NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "SoundDevicePcm requires Windows x64.")
endif()

include(GNUInstallDirs)
add_library(Pcm INTERFACE)
add_library(SoundDevice::Pcm ALIAS Pcm)
target_compile_features(Pcm INTERFACE cxx_std_17)
target_include_directories(Pcm INTERFACE
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>"
    "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/dsdpcm/consumer>")

add_executable(PcmReceiver PcmReceiver.cpp)
target_link_libraries(PcmReceiver PRIVATE SoundDevice::Pcm)
add_executable(PcmMetrics PcmMetrics.cpp)
target_link_libraries(PcmMetrics PRIVATE SoundDevice::Pcm)

install(TARGETS Pcm EXPORT SoundDevicePcmTargets)
install(TARGETS PcmReceiver PcmMetrics RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")
install(FILES SoundDevicePcm.h PcmStatistics.h PcmClient.h
    DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/dsdpcm/consumer")
install(FILES ../audio/Acx/Samples/Shared/PcmContract.h
    DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/dsdpcm/audio/Acx/Samples/Shared")
install(FILES README.md README_KO.md PcmMetrics.cpp
    DESTINATION "${CMAKE_INSTALL_DATADIR}/SoundDevicePcm")
install(FILES ../LICENSE DESTINATION "${CMAKE_INSTALL_DATADIR}/SoundDevicePcm")
install(EXPORT SoundDevicePcmTargets NAMESPACE SoundDevice::
    FILE SoundDevicePcmConfig.cmake DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/SoundDevicePcm")
