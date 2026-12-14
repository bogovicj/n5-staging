#!/bin/bash

# usage: scripts/clone.sh   (clones into the current directory)

repos=(
    saalfeldlab/n5
    saalfeldlab/n5-aws-s3
    saalfeldlab/n5-blosc
    saalfeldlab/n5-google-cloud
    saalfeldlab/n5-ij
    saalfeldlab/n5-imglib2
    saalfeldlab/n5-hdf5
    saalfeldlab/n5-viewer
    saalfeldlab/n5-universe
    saalfeldlab/n5-zarr
    saalfeldlab/n5-factory
    saalfeldlab/n5-factory-spi
    saalfeldlab/n5-jpeg
    JaneliaSciComp/n5-zstandard
)

for r in "${repos[@]}"
do
    echo "$r"
    git clone "git@github.com:${r}.git"
done
