;; -*- mode: scheme; -*-
;; Minimal Guix on LUKS (CLI only
;; originally based on Desktop template, later minimized with my Guix-LUKS wiki guide

(use-modules (gnu)
             (gnu system nss)
             (guix utils)
             (guix packages))
(use-service-modules networking ssh)
(use-package-modules mc screen tmux ssh vim)

(operating-system
  (host-name "guix-vault")
  (timezone "Europe/Berlin")
  (locale "en_US.utf8")

  ;; Choose US English keyboard layout.  The "altgr-intl"
  ;; variant provides dead keys for accented characters.
  (keyboard-layout (keyboard-layout "us"))

  ;; Use the UEFI variant of GRUB with the EFI System
  ;; Partition mounted on /boot/efi.
  (bootloader (bootloader-configuration
                (bootloader grub-efi-bootloader)
                (targets '("/boot/efi"))
                (keyboard-layout keyboard-layout)))

  ;; Specify a mapped device for the encrypted root partition.
  ;; The UUID is that returned by 'cryptsetup luksUUID'.
  (mapped-devices (list (mapped-device
                          (source (uuid "7392ce58-ce11-4ec9-af07-7d27dee2887b"))
                          (target "guix-root")
                          (arguments '(#:allow-discards? #t))
                          (type luks-device-mapping))))

  (file-systems (append (list (file-system
                                (device "/dev/mapper/guix-root") ;must match (target ...) in luks-device-mapping
                                (mount-point "/")
                                (options "compress=zstd:3")
                                (type "btrfs")
                                (dependencies mapped-devices))
                              (file-system
                                (device (uuid "74F3-3CB5"
                                              'fat))
                                (mount-point "/boot/efi")
                                (type "vfat"))) %base-file-systems))

  ;; Create user `bob' with `alice' as its initial password.
  (users (cons (user-account
                 (name "hp")
                 (comment "Henryk Guix Paluch")
                 (group "users")
                 (supplementary-groups '("wheel" "netdev" "audio" "video")))
               %base-user-accounts))

  ;; Globally-installed packages.
  (packages (append (list screen tmux vim mc) %base-packages))

  (services
   (append (list
            ;; To configure OpenSSH, pass an 'openssh-configuration'
            ;; record as a second argument to 'service' below.
            (service openssh-service-type
                     (openssh-configuration (openssh openssh-sans-x)
                                            (port-number 22)))
            (service dhcpcd-service-type)) %base-services))

  )
