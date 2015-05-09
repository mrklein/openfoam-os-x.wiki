## Note 1
This guide assumes you've got Homebrew package manager installed. If it is not
so, install it following instructions at [http://brew.sh](http://brew.sh).

## Note 2
Text in `monospace` font is commands you need to enter at the shell prompt. In
the guide it is denoted as `$` so if you copy-n-paste commands from the guide,
you don't need to copy that character.

Here is whole procedure, below it will be split in steps with comments.

```sh
$ brew tap homebrew/science
$ brew install open-mpi --disable-fortran
$ brew install scotch
$ brew install boost --without-single --with-mpi
$ brew install cgal
$ brew install metis
$ brew install parmetis
$ brew install https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/formulae/parmgridgen.rb
$ cd
$ curl -L http://downloads.sourceforge.net/foam/OpenFOAM-2.3.1.tgz > OpenFOAM-2.3.1.tgz
$ hdiutil create -size 8.3g -type SPARSEBUNDLE -fs HFSX -volname OpenFOAM -fsargs -s OpenFOAM.sparsebundle
$ mkdir -p OpenFOAM
$ hdiutil attach -mountpoint $HOME/OpenFOAM OpenFOAM.sparsebundle
$ cd OpenFOAM
$ tar xzf ~/OpenFOAM-2.3.1.tgz
$ cd OpenFOAM-2.3.1
$ curl -L https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/OpenFOAM-2.3.1.patch > OpenFOAM-2.3.1.patch
$ git apply OpenFOAM-2.3.1.patch
$ source etc/bashrc WM_NCOMPPROCS=$(sysctl -n hw.ncpu)
$ ./Allwmake > log.Allwmake 2>&1
```

So, basically installation process can be split into following parts

## Install dependencies
Basic version just needs [OpenMPI](http://open-mpi.org) and
[Scotch](http://www.labri.fr/perso/pelegrin/scotch/) libraries, for certain
operations on surfaces [CGAL](http://https://www.cgal.org) is needed. Also if
you would like to have METIS decomposition method, you need this
library. To install these dependencies the following commands are executed:

```sh
$ brew tap homebrew/science
$ brew install open-mpi --disable-fortran
$ brew install scotch
$ brew install boost --without-single --with-mpi
$ brew install cgal
$ brew install metis
$ brew install parmetis
$ brew install https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/formulae/parmgridgen.rb
```

The first adds formulas from
[Science](https://github.com/Homebrew/homebrew-science) repository (necessary
for Scotch), all the others are just installation of the packages. Note, as
Homebrew is constantly updated, certain installation flags can stop working,
consult `brew info <package>` for valid ones.

## Download sources

As release sources come packed in tarballs one can safely download them to case
insensitive file system with

```sh
$ curl -L http://downloads.sourceforge.net/foam/OpenFOAM-2.3.1.tgz > OpenFOAM-2.3.1.tgz
```

## Create disk image

IIRC there is a guide on [openfoamwiki.net](http://openfoamwiki.net) on how to
create disk image with Disk utility. I think this way is long and error-prone,
so I prefer to create images with CLI interface:

```sh
$ hdiutil create -size 8.3g -type SPARSEBUNDLE -fs HFSX -volname OpenFOAM -fsargs -s OpenFOAM.sparsebundle
```

Size key specifies size of the image, as usually I keep all OpenFOAM versions
on one image, the size is rather large but as it is sparse image, its size will
grow as necessary (for example size of disk image with 6 different OpenFOAM
versions is around 6G). Type of the disk image is Sparse bundle as it is more
convenient for backup software. Volume name is OpenFOAM, you can change it to
anything you like. File system type is set with `-fs` flag, in the command it
is just extended HFS, if you'd like, you can add J letter there to get
journaling. And finally `-fsargs -s` supply `-s` option to `newfs` utility that
forces it to create case sensitive file system.

## Mount disk image

First mount point is created with `mkdir` command and then disk image mounted
to the newly created mount point:

```sh
$ mkdir -p OpenFOAM
$ hdiutil attach -mountpoint $HOME/OpenFOAM OpenFOAM.sparsebundle
```

## Extract sources

The source tar-ball is extracted to the case-sensitive file system:

```sh
$ cd OpenFOAM
$ tar xzf ~/OpenFOAM-2.3.1.tgz
```

Sources will be extracted into `OpenFOAM-2.3.1` folder (as they were packed so).

## Download patch

As the patch should be applied in OpenFOAM-2.3.1 folder, first change folder
with `cd` and the download patch into this folder.

```sh
$ cd OpenFOAM-2.3.1
$ curl -L https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/OpenFOAM-2.3.1.patch > OpenFOAM-2.3.1.patch
```

## Apply patch

Patch is applied with `git` command. One of the advantages of this way of patch
application is `git`'s ability to set necessary FS flags on the files (for
example `addr2line_mac.py` will be created by patch, `git` also will set
executable flag on this file).

```sh
$ git apply OpenFOAM-2.3.1.patch
```

## Build OpenFOAM

In general, if you just followed the guide and don't mind using described
folder layout, you don't need to correct anything in `etc/bashrc`. Otherwise,
you need to change `etc/bashrc` file to correspond to your source layout (I've
removed compiler and library settings as the compiler is clang and folder
layout of third party software can be determined automatically).

```sh
$ source etc/bashrc WM_NCOMPPROCS=$(sysctl -n hw.ncpu)
$ ./Allwmake > log.Allwmake 2>&1
```

The first command sets up environment, the second starts build process. Scripts
output is redirected into `log.Allwmake` file. If anything goes wrong, error
can be found and analyzed using this log file.

Setting `WM_NCOMPPROC` environment variable instructs `wmake` to execute build
in parallel. This can significantly accelerate the process.

Time necessary for build depends on the processor and hard drive of your Mac.
For my Core i5 2.3 GHz it's around 2 hours.

After the build is finished you can [test your
installation](Testing-installation) (if every things seems to be OK, you can
delete `log.Allwmake` file) and add convenience bits to your
[~/.profile](Post-configuration).
