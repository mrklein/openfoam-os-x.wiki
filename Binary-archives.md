From time to time I think it is awful to install Homebrew, then install third party packages (OpenMPI, boost, etc), then wait 2 hour for OpenFOAM being compiled and then finally run icoFoam to check that compilation was not quite successful. In fact the first part of installation usually takes 10 minutes, yet the last is 2-3 hours long.

So to avoid the step with compilation I have decided to upload archives of binaries that were produced during compilation.

So to install "binary" version of software you still need to...

1. Create disk image with case sensitive file system. Though binaries names are in general case-insensitive, you need source to use certain features and compile own solvers/utilities.

2. Download OpenFOAM sources. Depending on the version you would like to install it is either downloading source tarball from <openfoam.org> or checking out sources from git repository.

3. Download archive with binaries. Archive name template is `v<OF version>-r<Darwin kernel version>-[ls<WM_LABEL_SIZE value>]-<compile option>.tar.bz2`. `<OF version>` is OpenFOAM version you would like to install; `<Darwin kernel version>` is the string you get with `uname -r`; `ls<WM_LABEL_SIZE>` part is available only for archives of OF 3.0.0 and higher and its value corresponds to the value of `WM_LABEL_SIZE` variable; finally <compile option> is either `opt`, `debug`, or `prof`.

4. Extract archive into your OpenFOAM folder.

5. Create lnInclude folders, so include paths are valid, `coded` things work as expected, and you can build your own solvers.

6. Use installation.

In the terms of shell commands installation process looks like (put desired version instead of A.B.C):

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
$ hdiutil create -size 8.3g -type SPARSEBUNDLE -fs HFSX -volname OpenFOAM -fsargs -s test.sparsebundle
$ mkdir -p OpenFOAM
$ hdiutil attach -mountpoint $HOME/OpenFOAM OpenFOAM.sparsebundle
$ cd OpenFOAM
```

At this point you have disk image with case sensitive file system mounted at $HOME/OpenFOAM. Then either download source archive and extract it:

```sh
$ curl -L http://downloads.sourceforge.net/foam/OpenFOAM-A.B.C.tgz > OpenFOAM-A.B.C.tgz
$ tar xzf OpenFOAM-A.B.C.tgz
$ rm OpenFOAM-A.B.C.tgz
```

or clone sources from git repository:

```sh
$ git clone https://github.com/OpenFOAM/OpenFOAM-A.B.x.git
```

Then apply patch to the downloaded source

```sh
$ curl -L https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/OpenFOAM-A.B.C.patch > OpenFOAM-A.B.C.patch
$ git apply OpenFOAM-A.B.C.patch
```

if you are installing release, or

```sh
$ curl -L https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/OpenFOAM-A.B.x-commit.patch > OpenFOAM-A.B.x-commit.patch
$ git checkout -b local-install <commit>
$ git apply OpenFOAM-A.B.x-commit.patch
```

if you are installing git-version.

Then download binary archive from Github and extract it. Template of the name of the archive is v<OF version>-r<Darwin kernel release>[-ls<WM_LABEL_SIZE>]-<compilation option>.tar.bz2, where <OF version> is OpenFOAM version you are installing, <Darwin kernel release> is output of `uname -r`, <WM_LABEL_SIZE> is available only in version 3.0.0 and above and directly correspond to the value of the environment variable; finally <compilation option> is one of the following: opt, debug, prof. Though since binaries are byproduct of compilation testing, usually only opt variant is available.

```sh
$ curl -L https://github.com/mrklein/openfoam-os-x/releases/download/v0.6.2/vA.B.C-r15.2.0-ls32-opt.tar.bz2 > vA.B.C-r15.2.0-ls32-opt.tar.bz2
$ tar xjf vA.B.C-r15.2.0-ls32-opt.tar.bz2
```

At this point you have patched source tree for compilation and pre-compiled binaries. So the last thing is to create `lnInclude` folders in `src` and `applications`, this is done with

```sh
$ wmakeLnIncludeAll src applications
```

command.