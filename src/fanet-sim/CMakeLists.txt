# scratch/CMakeLists.txt — version không dùng prefix nên ./ns3 run <name> hoạt động
# (Thay thế file scratch/CMakeLists.txt nếu lỗi 'unknown target')

function(create_scratch source_files)
  list(LENGTH source_files number_sources)
  if(number_sources EQUAL 0)
    return()
  endif()

  list(GET source_files 0 first_source)
  get_filename_component(scratch_name ${first_source} NAME_WE)

  build_exec(
    EXECNAME ${scratch_name}
    SOURCE_FILES "${source_files}"
    LIBRARIES_TO_LINK "${ns3-libs}" "${ns3-contrib-libs}"
    EXECUTABLE_DIRECTORY_PATH ${CMAKE_RUNTIME_OUTPUT_DIRECTORY}/
  )
endfunction()

# Build mọi .cc ở scratch/ root
file(
  GLOB single_source_files CONFIGURE_DEPENDS
  RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/*.cc
)
foreach(scratch_src ${single_source_files})
  create_scratch(${scratch_src})
endforeach()

# Recurse vào subdir/ và nested-subdir/
file(
  GLOB scratch_subdirectories CONFIGURE_DEPENDS
  RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/*
)
foreach(entry ${scratch_subdirectories})
  if(IS_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/${entry}
     AND EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/${entry}/CMakeLists.txt
  )
    add_subdirectory(${entry})
  endif()
endforeach()
