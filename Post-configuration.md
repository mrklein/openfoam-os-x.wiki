## Environment setup
### Why

Surely after installation one can just keep terminal open and do everything in
that only opened terminal with environment being set up. Or one can execute
every time `source $HOME/OpenFOAM/OpenFOAM-2.X.Y/etc/bashrc` after firing up
a terminal (also one needs to mount disk image after reboot). But it is easier
to automate the process.

### Default version approach

This approach assumes you are using certain default OpenFOAM version. You
create a file with the version inside, script reads the version, mounts disk
image if it is necessary and sets up environment upon launch of the terminal.

First you create a file with a version number:

```sh
$ mkdir -p $HOME/.OpenFOAM
$ echo '2.X.Y' > $HOME/.OpenFOAM/OpenFOAM-release
```

and the code below will read file, check if disk image is mounted, mount it if
necessary, and finally set up the environment:

```sh
if [ -f "$HOME/.OpenFOAM/OpenFOAM-release" ]; then
    FOAM_DISK_IMAGE=${FOAM_DISK_IMAGE:-"HOME/OpenFOAM.sparsebundle"}
    FOAM_MOUNT_POINT=${FOAM_MOUNT_POINT:-"HOME/OpenFOAM"}
    FOAM_VERSION=$(cat $HOME/.OpenFOAM/OpenFOAM-release)
    if [ ! -f "$HOME/OpenFOAM/OpenFOAM-$FOAM_VERSION/etc/bashrc" ]; then
        hdiutil attach -quiet -mountpoint "$FOAM_MOUNT_POINT" "$FOAM_DISK_IMAGE" &&
                . "$HOME/OpenFOAM/OpenFOAM-$FOAM_VERSION/etc/bashrc"
    else
        source "$HOME/OpenFOAM/OpenFOAM-$FOAM_VERSION/etc/bashrc"
    fi
fi
```

You can copy-n-paste above snippet to your `$HOME/.profile` and restart
terminal.

### "Function" approach

This approach is suitable when you have several OpenFOAM versions you are
working with. So there is no environment set up after terminal launch, you need
to execute function corresponding to chosen version.

```sh
mount_disk_image () {
    local foam_mount_point=$HOME/OpenFOAM
    local foam_disk_image=OpenFOAM.sparsebundle

    cd $HOME
    # Attempt to mount image
    hdiutil attach -quiet -mountpoint $foam_mount_point $foam_disk_image
    cd -
    return 0
}

ofxxx () {
    local version=$1
    local foam_mount_point=$HOME/OpenFOAM
    [ ! -f "$foam_mount_point/OpenFOAM-$version/etc/bashrc" ] && mount_disk_image
    [ -n "$WM_PROJECT" ] && . $WM_PROJECT_DIR/etc/config/unset.sh
    if [ -f "$foam_mount_point/OpenFOAM-$version/etc/bashrc" ]; then
        source "$foam_mount_point/OpenFOAM-$version/etc/bashrc"
    fi
}

of222 () {
    ofxxx '2.2.2'
}

of22x () {
    ofxxx '2.2.x'
}

of230 () {
    ofxxx '2.2.x'
}
```

You can add more functions corresponding for the versions you would like to
use.

### Combining two approaches

This approach assumes you are using certain OpenFOAM version by default but
then it allows you to switch between versions calling a function. If you'd like
to utilize this variant of environment setup, you can download
[openfoam-env-setup.sh](https://raw.githubusercontent.com/mrklein/openfoam-os-x/master/files/openfoam-env-setup.sh)
into home folder file and add `source $HOME/openfoam-env-setup.sh` to your
`$HOME/.profile`.

### Setting up environment upon login

Environment setup takes some time with all these `brew` calls to figure out
installation paths of OpenFOAM, CGAL, etc. If you have i7 and SSD this time is
negligible while if you have i5 and HDD at certain points this becomes
annoying.

Still it is possible to set up OpenFOAM's environment variables globally, so
they will survive terminal relaunch. To do this OS X's `launchctl` utility can
be used. The configuration consists of two steps:

1. Create plist file and place is in $HOME/Library/LaunchAgents. This plist
   instructs launchd to execute certain script on user's log in.
2. Create the script, which sets up global environment. Unfortunately
   `launchctl` can not create aliases that can survive terminal relaunch, so
   the script will set up global environment (and mount disk image) upon login;
   then when it is executed upon terminal launch, it creates aliases, checks
   for environment setup and recreate it if necessary.

#### openfoam.plist

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
  <dict>
    <key>Label</key>
    <string>org.openfoam.SetupEnvironment</string>
    <key>ProgramArguments</key>
    <array>
      <string>/bin/bash</string>
      <string>-l</string>
      <string>/Users/${USER}/.openfoam-env-setup.sh</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/Users/${USER}/.OpenFOAM/openfoam-env-setup.log</string>
    <key>StandardErrorPath</key>
    <string>/Users/${USER}/.OpenFOAM/openfoam-env-setup.log</string>
    <key>Debug</key>
    <false/>
  </dict>
</plist>
```

If you need more information about plist syntax, read
[launchd.plist](https://developer.apple.com/library/mac/documentation/Darwin/Reference/ManPages/man5/launchd.plist.5.html#//apple_ref/doc/man/5/launchd.plist)
manual page. Basically it instructs launchd to run `bash -l
.openfoam-env-setup.sh` upon user's login. Unfortunately there is no
environment variables during "execution" of this plist file, so path to user's
home folder should be written explicitly. So before copying the file to your
`$HOME/Library/LaunchAgents` change `${USER}` to your user name.

#### .openfoam-env-setup.sh

```sh
#!/bin/bash

FOAM_MOUNT_POINT=${FOAM_MOUNT_POINT:-"$HOME/OpenFOAM"}
FOAM_RELEASE_FILE=${FOAM_RELESE_FILE:-"$HOME/.OpenFOAM/OpenFOAM-release"}
FOAM_DISK_IMAGE=${FOAM_DISK_IMAGE:-"$HOME/OpenFOAM.sparsebundle"}

mount_disk_image () {
    cd $HOME
    # Attempt to mount image
    hdiutil attach -quiet -mountpoint $FOAM_MOUNT_POINT $FOAM_DISK_IMAGE
    cd -
    return 0
}

main () {
    if [ ! -f $FOAM_RELEASE_FILE ]; then
        # No default release information, just exporting setup functions
	# (or mounting disk image on the first run)
        return 1
    fi

    local release=$(cat $FOAM_RELEASE_FILE)
    local bashrc="$FOAM_MOUNT_POINT/OpenFOAM-$release/etc/bashrc"

    # Checking if aliases was set up
    alias foamfv > /dev/null 2>&1
    [ "$?" -eq 1 ] && source "$FOAM_MOUNT_POINT/OpenFOAM-$release/etc/config/aliases.sh"

    # Checking if environment was set up
    local env_set=$(export | grep -E '(FOAM_|WM_)')
    [ ! -z "$env_set" ] && return 1

    [ ! -f "$bashrc" ] && mount_disk_image
    if [ -f "$bashrc" ]; then
        export()
        {
            builtin export "$@"
            if [[ ${#@} -eq 1 && "${@//[^=]/}" ]]
            then
                launchctl setenv "${@%%=*}" "${@#*=}"
            elif [[ ! "${@//[^ ]/}" ]]
            then
                launchctl setenv "${@}" "${!@}"
            fi
        }

        source $bashrc
    else
        echo "OpenFOAM $release doesn't seem to be installed."
    fi
}

# Reset environment variables for specified version
ofxxx () {
    local release=$1
    [ -n "$WM_PROJECT_DIR" ] && . $WM_PROJECT_DIR/etc/config/unset.sh
    local bashrc="$FOAM_MOUNT_POINT/OpenFOAM-$release/etc/bashrc"
    if [ -f "$bashrc" ]; then
        source $bashrc
    else
        mount_disk_image
        if [ -f "$bashrc" ]; then
            source $bashrc
        else
            echo "OpenFOAM $release does not seem to be installed."
        fi
    fi
}

# Concrete version exported functions
of211 () {
    ofxxx '2.1.1'
}

export -f of211

of21x () {
    ofxxx '2.1.x'
}

export -f of21x

of222 () {
    ofxxx '2.2.2'
}

export -f of222

of22x () {
    ofxxx '2.2.x'
}

export -f of22x

of230 () {
    ofxxx '2.3.0'
}

export -f of230

of231 () {
    ofxxx '2.3.1'
}

export -f of231

of23x () {
    ofxxx '2.3.x'
}

export -f of23x

main
```

## $FOAM_RUN folder

As in general there is no need in case sensitive file system for case files,
one can move `$FOAM_RUN` (`$HOME/OpenFOAM/user-2.X.Y/run`) folder from disk
image to anywhere else (ex. Documents folder) and then create symlink. After
you've set up environment, you can run the following commands:

```sh
$ mkdir -p $FOAM_RUN
$ mkdir -p $HOME/Documents/OpenFOAM
$ mv $HOME/OpenFOAM/user-2.X.Y/run $HOME/Documents/OpenFOAM/run-2.X.Y
$ ln -s $HOME/Documents/OpenFOAM/run-2.X.Y $FOAM_RUN
```
