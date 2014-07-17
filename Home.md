Generic instructions are as follows:

1. Create disk image with **case sensitive** file system.  
   `hdiutil create -size 4.4g -type SPARSEBUNDLE -fs HFSX -volname OpenFOAM -fsargs -s OpenFOAM.sparsebundle`

2. Mount created disk image into `$HOME/OpenFOAM`  
   `hdiutil attach -mountpoint $HOME/OpenFOAM OpenFOAM.sparsebundle`

3. Extract sources in `$HOME/OpenFOAM` (or clone source there if you
   are building git version)

4. Install software dependencies (such as [OpenMPI](http://open-mpi.org) and
   [Scotch](http://www.labri.fr/perso/pelegrin/scotch/)).

5. Go to $HOME/OpenFOAM/OpenFOAM-2.x.x (where x.x corresponds to selected version)

6. Download patch for selected version

7. Apply patch  
   `git apply OpenFOAM-2.x.x.patch`

8. Edit `etc/bashrc` file to correspond to the desired installation layout. In
   general, if you're installing OpenFOAM in $HOME/OpenFOAM, you don't need
   actually to change anything.

9. Issue `source etc/bashrc` command to set up environment.

10. Execute `Allwmake` script.

11. Wait.

12. Test installation.

13. Add environment setup pieces in your `$HOME/.profile` file.

## Instructions for specific versions

1. [OpenFOAM release + Homebrew](OpenFOAM release + Homebrew)
2. [OpenFOAM git version + Homebrew](OpenFOAM git version + Homebrew)

## Misc instructions

1. [Creating disk image with case sensitive file system](Creating disk image with case sensitive file system)
2. [Post-configuration](Post-configuration)
3. [Testing installation](Testing installtion)

## RFCs

1. [Installation layout](Installation layout)
2. [Disk image format](Disk image format)
