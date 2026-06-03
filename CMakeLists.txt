cmake_minimum_required(VERSION 3.16)
project(TopoPartitioner LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(TopoPartitioner
    main.cpp
    TopologyGraph.cpp
    Netlist.cpp
    Partitioner.cpp
)

target_compile_options(TopoPartitioner PRIVATE
    -O3
    -march=native
    -pthread
    -Wall
    -Wextra
    -Wpedantic
)

target_link_libraries(TopoPartitioner PRIVATE pthread)

