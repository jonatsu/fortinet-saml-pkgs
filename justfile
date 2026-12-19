# Builds the patched packages locally, the same way the release workflow does.

# List the recipes.
default:
    @just --list

# Build one package's .deb files into out/<package>/.
build package:
    docker build --build-arg PACKAGE={{ package }} --target export \
        --output type=local,dest=out/{{ package }} .
