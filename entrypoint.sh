#!/bin/bash
#
# This script is always run whenever the docker image is run, and any extra
# arguments passed on the docker command line are passed in.
#
# This script was inspired by https://github.com/sdt/docker-raspberry-pi-cross-compiler

if [ "${DEBUG}" != "" ]; then
    echo "=================================================="
    echo "USER_UID = ${USER_UID}"
    echo "USER_GID = ${USER_GID}"
    echo "USER_NAME = ${USER_NAME}"
    echo "USER_GROUP = ${USER_GROUP}"
    echo "USER_HOME = ${USER_HOME}"
    echo "USER_PWD = ${USER_PWD}"
    echo "=================================================="

    set -x
fi

chmod 0755 /root

if [[ -n "${USER_UID}" ]] && [[ -n "${USER_GID}" ]]; then
    # Add a user and group so that the bash prompt looks reasonable
    groupadd --non-unique --gid "${USER_GID}" "${USER_GROUP}" 2> /dev/null
    useradd --non-unique --create-home --home-dir "${USER_HOME}" --uid "${USER_UID}" --gid "${USER_GID}" "${USER_NAME}" 2> /dev/null
    usermod --append --groups dialout,plugdev $USER_NAME

    DIALOUT_GID=$(getent group dialout | cut -d: -f3)
    PLUGDEV_GID=$(getent group plugdev | cut -d: -f3)

    cd "${USER_PWD}" || (echo "Error executing 'cd ${USER_PWD}'"; exit 1)
    if [ "${USER_DEBUG}" != "" ]; then
        echo "Running as ${USER_NAME}:${USER_GROUP} as ${USER_UID}:${USER_GID}"
    fi

    chown -R "${USER_UID}:${USER_GID}" "${USER_HOME}" # Give the current user ownship of the home directory

    if [[ $# == 0 ]]; then
        # No arguments passed in. We'll act as if the user entered `bash`
        HOME="${USER_HOME}" exec chpst -u ":${USER_UID}:${USER_GID}:${DIALOUT_GID}:${PLUGDEV_GID}" bash
    else
        HOME="${USER_HOME}" exec chpst -u ":${USER_UID}:${USER_GID}:${DIALOUT_GID}:${PLUGDEV_GID}" "$@"
    fi
else
    if [ "${USER_DEBUG}" != "" ]; then
        echo "Running as root"
    fi
    if [[ $# == 0 ]]; then
        # No arguments passed in. We'll act as if the user entered `bash`
        exec bash
    else
        exec "$@"
    fi
fi
