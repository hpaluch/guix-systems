# Guix Vault

Guix using LUKS encrypted root filesystem.

I mostly followed:
* https://guix.gnu.org/manual/1.5.0/en/html_node/Keyboard-Layout-and-Networking-and-Partitioning.html#Disk-Partitioning
* https://guix.gnu.org/manual/1.5.0/en/html_node/Proceeding-with-the-Installation.html 

And used modified `desktop.scm` template (which contained LUKS example).

However there is one catch: you will have to enter LUKS password at least twice: 
1. for GRUB
2. for Linux kernel to access root filesystem
3. If you have any other partition encrypted with LUKS you will have to enter password
   for each (!)

Solution: use recent enough Guix that contains
commit: https://codeberg.org/guix/guix/commit/b90597b98d46767207a0e92a84fb39c344472b69
and development manual on: https://guix.gnu.org/manual/devel/en/html_node/Bootloader-Configuration.html#Automatic-LUKS-Master-Key-Passing

Both extra-initrd option and/or key-file are no longer needed in recent Guix (but required
for original Guix System 1.5.0 ISO).

# Resources

* my wiki guide: https://github.com/hpaluch/hpaluch.github.io/wiki/Guix-LUKS
* Guix test cases: `gnu/tests/install.scm`
* https://merrick.luois.me/posts/guix-avoid-entering-luks-passphrase-twice
* harmless warning: https://issues.guix.gnu.org/81173
