cmake_minimum_required(VERSION 3.30)

# C++ language settings
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

include(CPM.cmake)

CPMAddPackage("gh:troykomodo/pollcoro#d9467f3f082e83126a68d127cb05cab8d73eec72")

add_library(helper)
target_sources(helper
    PUBLIC FILE_SET CXX_MODULES FILES
        src/helper.cppm
)

target_link_libraries(helper
    PRIVATE 
        pollcoro
)

add_executable(main src/main.cpp)

target_link_libraries(main
    PRIVATE 
        pollcoro
        helper
)

set_target_properties(main 
    PROPERTIES CXX_STANDARD 20
               DISABLE_PRECOMPILE_HEADERS ON
               CXX_SCAN_FOR_MODULES ON
)
