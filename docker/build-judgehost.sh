#!/bin/sh -eu

if [ "$#" -ne 2 ]
then
        echo "Usage $0 <docker tag> <variant>"
fi
docker_tag="$1"
docker_variant="$2"

# Build the builder
if [ "$docker_variant" = "" ]; then
        docker build -t "${docker_tag}-build" -f judgehost/Dockerfile.build .
else
        docker build --build-arg CHROOT_COMMAND="/scripts/icpc-chroot-and-tar.sh" -t "${docker_tag}-build" -f judgehost/Dockerfile.build .
fi

# Build chroot
builder_name=$(echo "${docker_tag}" | sed 's/[^a-zA-Z0-9_-]/-/g')
docker rm -f "${builder_name}" > /dev/null 2>&1 || true
docker run --name "${builder_name}" --privileged "${docker_tag}-build"
docker cp "${builder_name}:/chroot.tar.gz" .
docker cp "${builder_name}:/judgehost.tar.gz" .
docker rm -f "${builder_name}"
docker rmi "${docker_tag}-build"

# Build actual judgehost
docker build -t "${docker_tag}" -f judgehost/Dockerfile .
