Recommended installation method for the project is described in
[openfoamwiki](http://openfoamwiki.net/index.php/Installation/Linux/foam-extend-3.1#Installing_on_Apple_with_sparse_image)
(though in Linux section). Below is just a result of a long weekend.

The patch appeared as usual due to desire to manage third party software with
Homebrew instead of building it from sources in ThirdParty folder.
After I have decided to rewrite AllMake.stage5 script (for installation of
swak4Foam) and add reimplementation of printStack function (so there is no need
to call external Python script).

Installation is similar for OpenFOAM, you install third party software, create
disk image with case-sensitive file system, mount the image into `$HOME/foam`,
check out sources into `$HOME/foam/foam-extend-3.1`, apply patch, source
`etc/bashrc`, and run Allwmake script.

Below is the whole procedure split into steps.

## Note 1

This guide assumes you've got Homebrew package manager installed. If it is not
so, install it following instructions at [http://brew.sh](http://brew.sh).

## Note 2

Text in `monospace` font is commands you need to enter at the shell prompt. In
the guide it is denoted as `$` so if you copy-n-paste commands from the guide,
you don't need to copy that character.

## Create disk image

As source code of the foam-extend project is case-sensitive, on OS X it is
necessary to create disk image with case-sensitive file system. There is guide
with pictures on
[openfoamwiki.net](http://openfoamwiki.net/index.php/Installation/Mac_OS/OpenFOAM_2.1.x#Create_a_disk_image),
yet I prefer simple one-liner:

```sh
$ hdiutil create -size 8.3g -type SPARSEBUNDLE -fs HFSX -volname foam-extend -fsargs -s $HOME/foam-extend.sparsebundle
```

## Mount disk image and checkout sources

Standard naming scheme assumes that foam-extend is installed in `$HOME/foam`
folder, so next commands will create this folder and mount created disk image
to this folder:

```sh
$ mkdir -p $HOME/foam
$ hdiutil attach -mountpoint $HOME/foam $HOME/foam-extend.sparsebundle
```

To get sources `git` command will be used, also as source code is constantly
evolving, one need to checkout commit for which patch was created:

```sh
$ cd $HOME/foam
$ git clone git://git.code.sf.net/p/openfoam-extend/foam-extend-3.1 foam-extend-3.1
$ cd foam-extend-3.1
$ git checkout ec44c9
```

## Download and apply patch

```sh
$ curl -L https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/foam-extend-3.1.patch > foam-extend-3.1.patch
$ git apply foam-extend-3.1.patch
```

## Install dependencies

First tap two additional Homebrew repositories
```sh
$ brew tap homebrew/science
$ brew tap homebrew/versions
```

These are necessary for swak4Foam build

```sh
$ brew install bison27
$ brew install mercurial
```

Essential dependencies for parallel run

```sh
$ brew install open-mpi --disable-fortran
$ brew install scotch
```

Others

```sh
$ brew install boost --without-single --with-mpi
$ brew install cgal
$ brew install metis
$ brew install parmetis
$ brew install hwloc
$ brew install https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/formulae/parmgridgen.rb
$ brew install https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/formulae/mesquite.rb
```

In fact most of dependencies are optional, build script will just skip parts
that depend on missing software.

## Build foam-extend

Final and the longest part of the installation is build itself. Before you
begin, it is possible to configure certain local preferences in `etc/prefs.sh`
file. These are mine:

```sh
export FOAM_VERBOSE=1

export PARAVIEW_SYSTEM=1
```

Finally you set up environment variables and run Allwmake script:

```sh
$ source etc/bashrc WM_NCOMPPROCS=$(sysctl -n hw.ncpu)
$ ./Allwmake > log.Allwmake.firstInstall
```
