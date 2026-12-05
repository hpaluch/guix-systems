;; Guix installed on BTRFS subvolumes

;; Indicate which modules to import to access the variables
;; used in this configuration.
(use-modules (gnu)
             (guix modules)
             (srfi srfi-1))
(use-service-modules networking ssh version-control)
(use-package-modules mc screen ssh tmux vim)

;; from: https://codeberg.org/guix/maintenance.git
;; file: hydra/berlin.scm
(define %btrfs-root-uuid
  "b92dcdca-8b9c-47f5-a44d-e07eae693ffe")

(define %common-btrfs-options
  '("nodiscard" ;batch trimming is preferred for performance
    ("compress" . "zstd")
    ("space_cache" . "v2")))

(define* (btrfs-subvolume-mount name
                                mount-point
                                #:key (device-uuid %btrfs-root-uuid)
                                (flags '()) ;was no-atime
                                (extra-options '()))
  "Return a file system to mount the Btrfs subvolume NAME at
MOUNT-POINT.  DEVICE-UUID can be provided to use a different Btrfs
file system than the default one hosted on the SAN storage, and
FLAGS and EXTRA-OPTIONS may be used to provide extra mount flags
and options."
  (file-system
    (device (uuid device-uuid))
    (mount-point mount-point)
    (create-mount-point? #t)
    (type "btrfs")
    (flags flags)
    (options (alist->file-system-options (append %common-btrfs-options
                                                 (list (cons "subvol" name))
                                                 extra-options)))))

(operating-system
  (locale "en_US.utf8")
  (timezone "Europe/Berlin")
  (keyboard-layout (keyboard-layout "us"))
  (host-name "guix-btrfs-subvol")

  ;; The list of user accounts ('root' is implicit).
  (users (cons* (user-account
                  (name "ansible")
                  (comment "Ansible")
                  (group "users")
                  (home-directory "/home/ansible")
                  (supplementary-groups '("wheel" "netdev" "audio" "video")))
                %base-user-accounts))

  ;; add few utils and remove iw and wireless-tools from %base-packages
  (packages (cons* mc screen tmux vim
                   (fold delete %base-packages
                         (map specification->package
                              '("iw" "wireless-tools")))))

  (services
   (append (list (service openssh-service-type
                          (openssh-configuration (openssh openssh-sans-x)
                                                 (port-number 22)))
                 (service dhcpcd-service-type)) %base-services))
  (bootloader (bootloader-configuration
                (bootloader grub-bootloader)
                (targets (list "/dev/vda"))
                (keyboard-layout keyboard-layout)))

  ;; The list of file systems that get "mounted".  The unique
  ;; file system identifiers there ("UUIDs") can be obtained
  ;; by running 'blkid' in a terminal.
  (file-systems (cons*
                 ;; from hydra/berlin.scm
                 (btrfs-subvolume-mount "@root" "/")
                 (btrfs-subvolume-mount "@cache" "/var/cache")
                 (btrfs-subvolume-mount "@home" "/home") %base-file-systems)))
