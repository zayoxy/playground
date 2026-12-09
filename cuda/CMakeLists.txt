cmake_minimum_required(VERSION 4.3)

#set(CMAKE_C_COMPILER "/usr/bin/gcc-15")
#set(CMAKE_CXX_COMPILER "/usr/bin/g++-15")
set(CMAKE_CUDA_HOST_COMPILER "/usr/bin/g++-15")
set(CMAKE_CUDA_FLAGS "-cudart=shared")

project(HelloClionCuda CUDA)

set(CMAKE_CUDA_STANDARD 26)

add_executable(HelloClionCuda main.cu)

set_target_properties(HelloClionCuda PROPERTIES
        CUDA_SEPARABLE_COMPILATION ON)
