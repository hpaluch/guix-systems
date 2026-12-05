# Guix install on BTRFS subvolumes

It is not obvious how to install Guix on BTRFS subvolume,
but thanks to similar example from https://codeberg.org/guix/maintenance/src/commit/66aeec5edb1789ed19879def252ea36c9e10d325/hydra/berlin.scm

I finally did it.

I used most simple disk layout (MBR + BIOS mode):

```
Start      End  Sectors  Size Id Type
/dev/vda1  *     2048 41943039 41940992   20G 83 Linux
```

Yes, that's enough (grub is stored between MBR and 2048 sector).

Below is output of  `lsblk` with `uuid`:

```shell
$ lsblk -f

NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sr0
vda
└─vda1 btrfs        guix  b92dcdca-8b9c-47f5-a44d-e07eae693ffe   17.1G    14% /gnu/store
                                                                              /home
                                                                              /var/cache
                                                                              /
```

