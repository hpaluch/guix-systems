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

Next I did roughly this (I forgot to save history, have just console log):

```shell
mkfs.btrfs -L guix /dev/vda1
mount /dev/vda1 /mnt
cd /mnt
btrfs su cr @root
btrfs su cr @home
btrfs su cr @cache
cd /
umount /mnt
mount -o compress=zstd,subvol=@root /dev/vda1 /mnt
mkdir -p /mnt/etc{etc,home,var/cache}
mount -o compress=zstd,subvol=@home /dev/vda1 /mnt/home
mount -o compress=zstd,subvol=@cache /dev/vda1 /mnt/var/cache
herd start cow-store /mnt
# prepared /mnt/etc/config.scm and run:
guix system init /mnt/etc/config.scm /mnnfig.scm /mnt
umount -lR /mnt
reboot
```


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

