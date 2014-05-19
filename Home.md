Generic instructions are as follows:

1. Create disk image with **case sensitive** file system (FS). This is
   necessary cause OpenFOAM source has for example files scalar.H and
   Scalar in the same directory. On Linux (primary development
   platform) it is not an issue, while on Mac in general FS is case
   insensitive and compiler will not be able to distinguish them.

2. Mount created disk image into `$HOME/OpenFOAM`

3. Extract sources in `$HOME/OpenFOAM` (or clone source there if you
   are building 2.2.x or 2.3.x releases)

4. Install software dependencies (such as [OpenMPI]() and
   [Scotch]()). It can be done with package manager (I use
   [Homebrew](http://brew.sh) so patches use `brew` command to find
   out folders where software is installed). If you're bulding
   OpenFOAM with ThirdaParty source tarball, you don't need to install
   anything (except [Paraview](http://paraview.org)).

5. Edit `etc/bash` file to correspond to the desired installation
   layout. In general, if you're installing OpenFOAM in
   $HOME/OpenFOAM, you don't need actually to change anything.

6. Issue `source etc/bashrc` command to set up environment.

7. Execute `Allwmake` script.

8. Wait.

9. Test installation.

10. Add environment setup pieces in your `$HOME/.profile` file.

## Instructions for specific versions

1. [OpenFOAM release + Homebrew](OpenFOAM release + Homebrew)
2. [OpenFOAM release + ThirdParty tarball](OpenFOAM release + ThirdParty tarball)
2. [OpenFOAM git version + Homebrew](OpenFOAM git version + Homebrew)
3. [OpenFOAM git version + ThirdParty tarball](OpenFOAM git version + ThirdParty tarball)

## Misc instructions

1. [Creating disk image with case sensitive file system](Creating disk image with case sensitive file system)
2. [Post-configuration](Post-configuration)

## RFCs

1. [Installation layout](Installation layout)
2. [Disk image format](Disk image format)
