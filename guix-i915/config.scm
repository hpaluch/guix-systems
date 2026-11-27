;; This is an operating system configuration generated
;; by the graphical installer.
;;

;; Indicate which modules to import to access the variables
;; used in this configuration.
(use-modules (gnu))
(use-service-modules cups
                     desktop
                     lightdm
                     networking
                     ssh
                     virtualization
                     xorg)
;; NOTE: We don't install global system-wise packages (unless necessary) to make System updates faster/more reliable
(use-package-modules fonts)

;; services needed only when running as specific Guest VM
(define %guest-services
  (if (file-exists? "/dev/virtio-ports/org.qemu.guest_agent.0")
      (list (service qemu-guest-agent-service-type))
      (list)))
(define %my-desktop-services
  (append %guest-services %desktop-services))

;; custom console font, original from gnu/services/base.scm
(define %my-console-font
  #~(string-append #+font-gnu-unifont:psf
                   "/share/consolefonts/Uni1-VGA16.psf.gz"))

(operating-system
  (locale "en_US.utf8")
  (timezone "Europe/Berlin")
  (keyboard-layout (keyboard-layout "us"))
  (host-name "guix-i915")

  ;; The list of user accounts ('root' is implicit).
  (users (cons* (user-account
                  (name "ansible")
                  (comment "Ansible")
                  (group "users")
                  (home-directory "/home/ansible")
                  (supplementary-groups '("wheel" "netdev" "audio" "video")))
                %base-user-accounts))

  ;; Below is the list of system services.  To search for available
  ;; services, run 'guix system search KEYWORD' in a terminal.
  (services
   (cons* (service xfce-desktop-service-type)
          (service lightdm-service-type)
          ;; To configure OpenSSH, pass an 'openssh-configuration'
          ;; record as a second argument to 'service' below.
          (service openssh-service-type)
          (service cups-service-type)
          (modify-services %my-desktop-services
            (console-font-service-type config =>
                                       (map (lambda (tty)
                                              (cons tty %my-console-font))
                                            '("tty1" "tty2" "tty3" "tty4"
                                              "tty5" "tty6")))
            (elogind-service-type config =>
                                  (elogind-configuration (inherit config)
                                                         (idle-action 'ignore)))
            (delete gdm-service-type))))

  (bootloader (bootloader-configuration
                (bootloader grub-efi-bootloader)
                (targets (list "/boot/efi"))
                (keyboard-layout keyboard-layout)))

  ;; The list of file systems that get "mounted".  The unique
  ;; file system identifiers there ("UUIDs") can be obtained
  ;; by running 'blkid' in a terminal.
  (file-systems (cons* (file-system
                         (mount-point "/")
                         (device (uuid "199e5bc9-673e-4915-9ab4-f6436246331b"
                                       'btrfs))
                         (options "compress=zstd:3")
                         (type "btrfs"))
                       (file-system
                         (mount-point "/boot/efi")
                         (device (uuid "0B19-47A2"
                                       'fat))
                         (type "vfat")) %base-file-systems)))
