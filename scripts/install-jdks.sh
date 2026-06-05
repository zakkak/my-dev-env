#!/usr/bin/env bash

if [[ "`uname -p`" == *aarch64* ]]; then
    export JDK_ARCH=aarch64
else
    export JDK_ARCH=x64
fi

if [[ $# -eq 0 ]]; then
    echo "Usage: $(basename "$0") <jdk-version> [<jdk-version> ...]" >&2
    exit 1
fi

for JDK_VERSION in "$@"; do
    export JDK_RELEASE=ga
    echo Downloading...
    curl -OJL https://api.adoptium.net/v3/binary/latest/${JDK_VERSION}/${JDK_RELEASE}/linux/${JDK_ARCH}/jdk/hotspot/normal/eclipse
    curl -OJL https://api.adoptium.net/v3/binary/latest/${JDK_VERSION}/${JDK_RELEASE}/linux/${JDK_ARCH}/staticlibs/hotspot/normal/eclipse
    curl -OJL https://api.adoptium.net/v3/binary/latest/${JDK_VERSION}/${JDK_RELEASE}/linux/${JDK_ARCH}/jmods/hotspot/normal/eclipse
    ls
    echo Creating new distro...
    rm -rf jdk-${JDK_VERSION}*
    tar -xf OpenJDK*-jdk*
    JAVA_HOME=/sandbox/jvms/openjdk-${JDK_VERSION}
    rm -rf "${JAVA_HOME}"
    ln -s $( pwd )/$( echo jdk-${JDK_VERSION}* ) "${JAVA_HOME}"
    if [[ ! -e "${JAVA_HOME}/bin/java" ]]; then
        echo "Cannot find downloaded JDK. Quitting..."
        exit 1
    fi
    tar -xf OpenJDK*-static-libs* --strip-components=1 -C ${JAVA_HOME}
    mkdir -p ${JAVA_HOME}/jmods
    tar -xf OpenJDK*-jmods* --strip-components=1 -C ${JAVA_HOME}/jmods
    rm -rf OpenJDK*
    echo Done.
done
