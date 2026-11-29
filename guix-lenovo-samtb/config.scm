;; Guix with Xfce4 on Lenovo Notebook on Samsung 1TB "SAMTB" SSD (additional storage)

#!
IMPORTANT BOOTSTRAP NOTES: to void chickend and egg problem:

1st you need to do this:

Comment out:
;;      (nongnu packages linux)
;;	(kernel ...)
;;	(firmware ...)

Run as root:

cd
curl -fLO https://substitutes.nonguix.org/signing-key.pub
guix archive --authorize < signing-key.pub
guix system reconfigure /etc/config.scm \
       	--substitute-urls='https://ci.guix.gnu.org https://bordeaux.guix.gnu.org https://substitutes.nonguix.org'

Reboot

After reboot:

Uncomment :
	(nongnu packages linux)
	(kernel ...)
	(firmware ...)

Run again:
sudo -i guix system reconfigure /etc/config.scm
!#

;; Indicate which modules to import to access the variables
;; used in this configuration.
(use-modules 
             (guix channels)
             (gnu)
             (gnu packages linux)
             (nongnu packages linux)
             (gnu packages package-management)
             (srfi srfi-1))
(use-service-modules cups
                     desktop
                     lightdm
                     networking
                     pm
                     sddm
                     ssh
                     virtualization
                     xorg)
(use-package-modules admin
                     bootloaders
                     fonts
                     linux
                     lsof
                     mc
                     package-management
                     password-utils
                     rsync
                     spice
                     texinfo
                     tmux
                     version-control
                     xdisorg
                     xfce
                     xorg)

(define my-channels
  ;; Channels that should be available to
  ;; /run/current-system/profile/bin/guix.
  (append (list (channel
                  (name 'nonguix)
                  (url "https://gitlab.com/nonguix/nonguix")
                  ;; Enable signature verification:
                  (introduction
                   (make-channel-introduction
                    "897c1a470da759236cc11798f4e0a5f7d4d59fbc"
                    (openpgp-fingerprint
                     "2A39 3FFF 68F4 EF7A 3D29  12AF 6F51 20A0 22FB B2D5")))))
          %default-channels))

(operating-system
  (locale "en_US.utf8")
  (timezone "Europe/Berlin")
  (keyboard-layout (keyboard-layout "us"))
  (host-name "guix-samtb")

  ;; nonguix kernel (supports blobs + binary firmware)
  ;; no longer works: (kernel linux)
  (kernel (customize-linux #:linux linux
                           ;; example options from guix/gnu/system/examples/raspberry-pi-64.tmpl
                           ;; #:extra-version "gnu-bcmrpi3"
                           ;; #:defconfig %bcmrpi3-defconfig
                           ))

  ;; nonguix firmware - selected i915 only
  (firmware (cons* i915-firmware %base-firmware))

  ;; The list of user accounts ('root' is implicit).
  (users (cons* (user-account
                  (name "aa")
                  (comment "Aa")
                  (group "users")
                  (home-directory "/home/aa")
                  (supplementary-groups '("wheel" "netdev" "audio" "video")))
                %base-user-accounts))
  ;; avoid costly builds of apps
  (packages (append (list font-bitstream-vera efibootmgr) %base-packages))

  (services
   (cons* (service xfce-desktop-service-type)
          (service lightdm-service-type)
          (service openssh-service-type)
          (service cups-service-type)
          (service tlp-service-type)
          ;; qemu-user to cross-build RPi image
          (service qemu-binfmt-service-type
                   (qemu-binfmt-configuration (platforms (lookup-qemu-platforms
                                                          "arm" "aarch64"))))
            (simple-service 'nonguix-substitutes guix-service-type
                          (guix-extension (substitute-urls (list
                                                            "https://substitutes.nonguix.org"))
                                          (authorized-keys (list (plain-file
                                                                  "non-guix.pub"
                                                                  "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))")))))
         (modify-services %desktop-services
            (guix-service-type config =>
                               (guix-configuration (inherit config)
                                                   (channels my-channels)
                                                   (guix (guix-for-channels
                                                          my-channels))))
            (elogind-service-type config =>
                                  (elogind-configuration (inherit config)
                                                         (idle-action 'ignore)))
            (delete gdm-service-type)
            ;; (delete sddm-service-type)
            )))

  (bootloader (bootloader-configuration
                (bootloader grub-efi-bootloader)
                (targets (list "/boot/efi"))
                (keyboard-layout keyboard-layout)))
  (initrd-modules (append '("sym53c8xx") %base-initrd-modules))
  (swap-devices (list (swap-space
                        (target (uuid "75527ba5-a10f-4c7f-91a9-4f2484b97a0c")))))

  ;; The list of file systems that get "mounted".  The unique
  ;; file system identifiers there ("UUIDs") can be obtained
  ;; by running 'blkid' in a terminal.
  (file-systems (cons* (file-system
                         (mount-point "/")
                         (device (uuid "6149a873-e739-4208-9ae4-3072e1c048fa"
                                       'ext4))
                         (type "ext4"))
                       (file-system
                         (mount-point "/boot/efi")
                         (device (uuid "5169-0059"
                                       'fat32))
                         (type "vfat")) %base-file-systems)))
