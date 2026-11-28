;; Xfce/X11 + nonguix kernel with i915 firmware

(use-modules (gnu)
             (guix channels)
             (gnu packages package-management)
             (gnu packages linux)
	     (nongnu packages linux))
(use-service-modules cups
                     desktop
                     lightdm
                     networking
                     ssh
                     virtualization
                     xorg)
;; NOTE: We don't install global system-wise packages (unless necessary) to make System updates faster/more reliable
(use-package-modules fonts)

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

  ;; nonguix kernel (supports blobs + binary firmware)
  ;; no longer works: (kernel linux)
  (kernel (customize-linux #:linux linux
                             ;; It is possible to use a specific defconfig
                             ;; file, for example the "bcmrpi3_defconfig" with
                             ;; the variable shown below.  Unfortunately the
                             ;; kernel built from the linux-libre sources with
                             ;; this defconfig file does not boot.
                             ;;#:extra-version "gnu-bcmrpi3"
                             ;;#:defconfig %bcmrpi3-defconfig
                             ))

  ;; nonguix firmware - selected i915 only
  (firmware (cons* i915-firmware %base-firmware))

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

;; nonguix substitutes do not work properly.
;; fail with: substitute: In procedure time>?: TIME-ERROR type incompatible-time-types: (#<time type: time-monotonic nanosecond: 979484000 second: 1795813731> . #<time type: time-utc nanosecond: 0 second: 1795808011>)
          (simple-service 'nonguix-substitutes guix-service-type
                          (guix-extension (substitute-urls (list
                                                            "https://substitutes.nonguix.org"))
                                          (authorized-keys (list (plain-file
                                                                  "non-guix.pub"
                                                                  "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))")))))
          (modify-services %my-desktop-services
            
            (guix-service-type config =>
                               (guix-configuration (inherit config)
                                                   (channels my-channels)
                                                   (guix (guix-for-channels
                                                          my-channels))))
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
