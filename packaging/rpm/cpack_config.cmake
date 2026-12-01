cmake_minimum_required(VERSION 3.22)

# ~~~
# CPack RPM configuration.
# To extract the resulting RPM run: rpm2cpio <rpm_name>.src.rpm | cpio -idmv
# ~~~

set(COMPONENT_NAME "${PROJECT_NAME}")
string(TOUPPER "${COMPONENT_NAME}" COMPONENT_NAME_UPPER)

# aps_set_rpm_defaults is not available in standalone builds
if(COMMAND aps_set_rpm_defaults)
    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_PACKAGE_REQUIRES
        "chrony, dbus, polkit"
        CACHE STRING "" FORCE)
    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_PACKAGE_REQUIRES_POST
        "systemd"
        CACHE STRING "" FORCE)

    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_PRE_INSTALL_SCRIPT_FILE
        "${PROJECT_SOURCE_DIR}/packaging/rpm/pre_script.sh"
        CACHE STRING "" FORCE)
    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_POST_INSTALL_SCRIPT_FILE
        "${PROJECT_SOURCE_DIR}/packaging/rpm/post_script.sh"
        CACHE STRING "" FORCE)
    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_PRE_UNINSTALL_SCRIPT_FILE
        "${PROJECT_SOURCE_DIR}/packaging/rpm/preun_script.sh"
        CACHE STRING "" FORCE)
    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_POST_UNINSTALL_SCRIPT_FILE
        "${PROJECT_SOURCE_DIR}/packaging/rpm/postrun_script.sh"
        CACHE STRING "" FORCE)

    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_SPEC_MORE_DEFINE
        "%{?systemd_requires}"
        CACHE STRING "" FORCE)
    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_BUILDREQUIRES
        "systemd-rpm-macros"
        CACHE STRING "" FORCE)

    aps_set_rpm_defaults()
    set(CPACK_RPM_${COMPONENT_NAME_UPPER}_PACKAGE_PROVIDES
        "${CPACK_RPM_${COMPONENT_NAME_UPPER}_PACKAGE_PROVIDES}, chrony-dbus-service = ${PROJECT_VERSION}"
        CACHE STRING "" FORCE)
else()
    set(CPACK_GENERATOR "RPM")

    if("${APS_CHRONY_DBUS_SERVICE_CPACK_RPM_TYPE}" STREQUAL "RPM")
        set(CPACK_RPM_PACKAGE_SOURCES OFF)
        message(STATUS "Using RPM package configuration.")
    elseif("${APS_CHRONY_DBUS_SERVICE_CPACK_RPM_TYPE}" STREQUAL "SRPM")
        set(CPACK_RPM_PACKAGE_SOURCES ON)
        message(STATUS "Using SRPM package configuration.")
    else()
        message(
            FATAL_ERROR
                "Unsupported value for APS_CHRONY_DBUS_SERVICE_CPACK_RPM_TYPE (${APS_CHRONY_DBUS_SERVICE_CPACK_RPM_TYPE})!"
        )
    endif()

    set(CPACK_RPM_COMPONENT_INSTALL ON)
    set(CPACK_COMPONENTS_ALL "${COMPONENT_NAME}")
    set(CPACK_RPM_PACKAGE_NAME "chrony-dbus-service")
    set(CPACK_RPM_PACKAGE_SUMMARY "${PROJECT_DESCRIPTION}")
    set(CPACK_RPM_PACKAGE_DESCRIPTION "${PROJECT_DESCRIPTION}")
    set(CPACK_RPM_PACKAGE_VERSION
        "${PROJECT_INTERNAL_VERSION_MAJOR}.${PROJECT_INTERNAL_VERSION_MINOR}.${PROJECT_INTERNAL_VERSION_PATCH}")
    set(CPACK_RPM_PACKAGE_RELEASE "0")
    set(CPACK_RPM_PACKAGE_ARCHITECTURE "${CMAKE_SYSTEM_PROCESSOR}")
    set(CPACK_RPM_PACKAGE_RELEASE_DIST "PhotonPonyOS")
    set(CPACK_RPM_PACKAGE_LICENSE "GPL-2.0")
    set(CPACK_RPM_PACKAGE_VENDOR "AP Sensing")
    set(CPACK_RPM_PACKAGE_URL "https://github.com/AP-Sensing/chrony-dbus-service")

    set(CPACK_RPM_PACKAGE_REQUIRES "chrony, dbus, polkit")
    set(CPACK_RPM_PACKAGE_PROVIDES
        "${CPACK_RPM_PACKAGE_NAME}=${CPACK_RPM_PACKAGE_VERSION}-${CPACK_RPM_PACKAGE_RELEASE}")
    set(CPACK_RPM_FILE_NAME
        "${CPACK_RPM_PACKAGE_NAME}-${CPACK_RPM_PACKAGE_VERSION}-${CPACK_RPM_PACKAGE_RELEASE}%{?dist}.rpm")

    set(CPACK_RPM_PRE_INSTALL_SCRIPT_FILE "${CMAKE_SOURCE_DIR}/packaging/rpm/pre_script.sh")
    set(CPACK_RPM_POST_INSTALL_SCRIPT_FILE "${CMAKE_SOURCE_DIR}/packaging/rpm/post_script.sh")
    set(CPACK_RPM_PRE_UNINSTALL_SCRIPT_FILE "${CMAKE_SOURCE_DIR}/packaging/rpm/preun_script.sh")
    set(CPACK_RPM_POST_UNINSTALL_SCRIPT_FILE "${CMAKE_SOURCE_DIR}/packaging/rpm/postrun_script.sh")
    set(CPACK_RPM_SPEC_MORE_DEFINE "%{?systemd_requires}")
    set(CPACK_RPM_BUILDREQUIRES "systemd-rpm-macros")

    include(CPack)

endif()
