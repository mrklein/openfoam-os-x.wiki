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

10. Increase maximum number of open files (necessary for creation of certain `lnInclude` folders)  
    `ulimit -n 8912`

10. Execute `Allwmake` script.

11. Wait.

12. Test installation.

13. Add environment setup pieces to your `$HOME/.zprofile` file.


## Guides for specific versions

1. [ESI OpenFOAM(R) and Homebrew](ESI-OpenFOAM(R)-and-Homebrew)
2. [Foundation OpenFOAM(R) and Homebrew](Foundation-OpenFOAM(R)-and-Homebrew)

## Misc guides

1. [Create APFS volume](APFS-volume)
2. [Resize disk image](Resizing-disk-image)
3. [Post-configuration](Post-configuration)
4. [Testing installation](Testing-installation)

## Archived guides
1. [OpenFOAM(R) 3.0.x and WM_LABEL_SIZE=64](Archived/OpenFOAM(R)-3.0.(0%7Cx)-&-WM_LABEL_SIZE=64)
2. [Notes on El Capitan](Archived/Notes-on-El-Capitan)
3. [Binary archives](Archived/Binary-archives)
4. [OpenFOAM(R) release adn Homebrew](Archived/OpenFOAM(R)-release-&-Homebrew)
5. [OpenFOAM(R) git version and Homebrew](Archived/OpenFOAM(R)-git-version-&-Homebrew)

