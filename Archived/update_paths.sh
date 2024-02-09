#!/bin/sh

for f in $HOME/.OpenFOAM/config.sh/*; do \
  for l in boost CGAL FFTW adios2 hypre kahip metis petsc scotch vtk; do \
    _v="$(echo $l | tr '[A-Z]' '[a-z]')_version"; \
    _s="$(echo $l | tr '[A-Z]' '[a-z]')-system"; \
    _p="$(echo $l | tr '[a-z]' '[A-Z]')_ARCH_PATH"; \
    sed -i~ -e '/^[^#]/s@'"${_v}=.*"'@'"${_v}=${_s}"'@' -e '/^[^#]/s@'"${_p}=.*"'@'"${_p}=/usr/local"'@' $f; \
  done; \
done


# vim: set ft=sh et sw=2 ts=2 sts=2:
