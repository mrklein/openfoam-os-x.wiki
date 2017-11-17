Generic instructions are as follows:

1. Create disk image with **case sensitive** file system.  
   `hdiutil create -size 8.3g -type SPARSEBUNDLE -fs HFSX -volname OpenFOAM -fsargs -s OpenFOAM.sparsebundle`

2. Mount created disk image into `$HOME/OpenFOAM`  
   `hdiutil attach -mountpoint $HOME/OpenFOAM OpenFOAM.sparsebundle`

3. Extract sources in `$HOME/OpenFOAM` (or clone source there if you
   are building git version)

4. Install software dependencies (such as [OpenMPI](http://open-mpi.org) and
   [Scotch](http://www.labri.fr/perso/pelegrin/scotch/)).

5. Go to $HOME/OpenFOAM/OpenFOAM-\<VER\> (where \<VER\> corresponds to selected version)

6. Download patch for selected version

7. Apply patch  
   `git apply OpenFOAM-<VER>.patch`

8. Create preferences file `prefs.sh` in `$HOME/.OpenFOAM`

9. Issue `source etc/bashrc` command to set up environment.

10. Increase maximum number of open files (necessary for creation of certain lnInclude folders)  
    `ulimit -n 8912`

10. Execute `Allwmake` script.

11. Wait.

12. Test installation.

13. Add environment setup pieces to your `$HOME/.profile` file.


## Guides for specific versions

1. [OpenFOAM(R) release & Homebrew](OpenFOAM(R)-release-&-Homebrew)
2. [OpenFOAM(R) git version & Homebrew](OpenFOAM(R)-git-version-&-Homebrew)
3. [OpenFOAM(R)-dev & Homebrew](OpenFOAM(R)-dev-&-Homebrew)

## Misc guides

2. [Post-configuration](Post-configuration)
3. [Testing installation](Testing-installation)
4. [Resizing disk image](Resizing-disk-image)
5. [OpenFOAM(R) 3.0.x and WM_LABEL_SIZE=64](OpenFOAM(R)-3.0.(0%7Cx)-&-WM_LABEL_SIZE=64)
6. [Notes on El Capitan](Notes-on-El-Capitan)
7. [Binary archives](Binary-archives)


## Disclaimer

This offering is not approved or endorsed by OpenCFD Limited, producer and
distributor of the OpenFOAM software via www.openfoam.com, and owner of the
OPENFOAM(R) and OpenCFD(R) trade marks.

## Acknowledgement

OPENFOAM(R) is a registered trade mark of OpenCFD Limited, producer and
distributor of the OpenFOAM software via www.openfoam.com.
