cmake_minimum_required(VERSION 3.19)
project(CPlusPlusExamples)
set(CMAKE_CXX_STANDARD 17)
include (bld/compile_options.cmake)

if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND NOT "${CMAKE_CXX_COMPILER_ID}" STREQUAL "Emscripten")

include(CheckCSourceCompiles)
    check_c_source_compiles("
        #include <features.h>
        #ifndef __GLIBC__
        #error \"Not glibc\"
        #endif
        int main(void) { return 0; }
    " HAVE_GLIBC)

    if(HAVE_GLIBC)
        message(STATUS "Target Linux libc: glibc")
    endif()
else()
set(HAVE_GLIBC FALSE)
endif()

# Enable extra warnings and turn warnings into errors for high quality code
add_compile_options(-pedantic -Werror)
# Always enable debug information
add_compile_options(-g3)

add_executable(PointerExample PointerExample.cpp)
add_executable(VirtualExample VirtualExample.cpp)
add_executable(VectorExample VectorExample.cpp)
add_executable(ArrayExample ArrayExample.cpp ArrayExample2.cpp)
add_executable(FunctionExample FunctionExample.cpp)
add_executable(NewExample NewExample.cpp)
add_executable(MallocExample MallocExample.cpp)
add_executable(DeleteExample DeleteExample.cpp)
add_executable(UniquePtrExample UniquePtrExample.cpp)
add_executable(LongJmpExample LongJmpExample.cpp)
add_executable(SharedPtrExample SharedPtrExample.cpp)

if ((LINUX AND HAVE_GLIBC) OR NOT LINUX)
    add_executable(ThrowDestructorExample ThrowDestructorExample.cpp)
endif()

if (LINUX AND HAVE_GLIBC)
    add_library(Auditor SHARED Auditor.c)
    add_library(Weather SHARED Weather.c)
    target_link_options(Weather PRIVATE -Wl,-z,lazy )
    add_executable(LibraryExample LibraryExample.cpp)
    target_link_libraries(LibraryExample PRIVATE Weather)
endif()

if(NOT "${CMAKE_CXX_COMPILER_ID}" STREQUAL "Emscripten" AND NOT NO_SHARED_LIBRARIES)
    add_library(NoRtti SHARED NoRtti.cpp)
    target_compile_options(NoRtti PRIVATE -fno-rtti )
    add_executable(RttiExample RttiExample.cpp)
    target_link_libraries(RttiExample PRIVATE NoRtti)
endif()

if(NOT APPLE AND NOT "${CMAKE_CXX_COMPILER_ID}" STREQUAL "Emscripten" AND NOT NO_SHARED_LIBRARIES)
    add_library(Static STATIC Static.cpp)
    add_library(Shared SHARED Shared.cpp)
    target_link_libraries(Shared PRIVATE Static)

    add_executable(LinkingExample LinkingExample.cpp)
    target_link_libraries(LinkingExample PRIVATE Static Shared)
endif()
