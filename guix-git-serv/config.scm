;; This is an operating system configuration generated
;; by the graphical installer.
;;
;; Once installation is complete, you can learn and modify
;; this file to tweak the system configuration, and pass it
;; to the 'guix system reconfigure' command to effect your
;; changes.

;; Indicate which modules to import to access the variables
;; used in this configuration.
(use-modules (gnu)
             (guix modules))
(use-service-modules cups
                     desktop
                     networking
                     ssh
                     version-control
                     web
                     xorg)
(use-package-modules ssh)

(define index-html-content
  (plain-file "index.html" "<h1>Welcome to Guix!</h1>\n"))

(define index-html-activation
  (with-imported-modules (source-module-closure '((gnu build activation)))
                         #~(begin
                             (use-modules (gnu build activation))
                             (mkdir-p/perms "/srv/http"
                                            (getpwnam "root") 493)
                             (copy-file #$index-html-content
                                        "/srv/http/index.html"))))

(define index-html-service-type
  (service-type (name 'index-html)
                (extensions (list (service-extension activation-service-type
                                                     (const
                                                      index-html-activation))))
                (default-value #t)
                (description "Generate main index.html for nginx")))

(define my-hostname
  "guix-git-serv")
(define my-fqdn
  (string-append my-hostname ".example.com"))

(operating-system
  (locale "en_US.utf8")
  (timezone "Europe/Berlin")
  (keyboard-layout (keyboard-layout "us"))
  (host-name my-hostname)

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
   (append (list (service openssh-service-type
                          (openssh-configuration (openssh openssh-sans-x)
                                                 (port-number 22)))
                 (service dhcpcd-service-type)
                 ;; create master /srv/http/index.html file for nginx
                 (service index-html-service-type)
                 ;; serve /srv/git over http
                 ;; 1st part: FastCGI backend
                 (service fcgiwrap-service-type)
                 ;; 2nd part: nginx configuration
                 ;; source: https://guix.gnu.org/manual/1.5.0/en/html_node/Version-Control-Services.html
                 (service nginx-service-type
                          (nginx-configuration (server-blocks (list (nginx-server-configuration
                                                                     (listen '
                                                                             ("80"))
                                                                     (server-name '
                                                                      ("guix-git-serv.example.com"))
                                                                     (locations
                                                                      (list (git-http-nginx-location-configuration
                                                                             (git-http-configuration
                                                                              (uri-path
                                                                               "/git")))))))))))

           ;; This is the default list of services we
           ;; are appending to.
           %base-services))
  (bootloader (bootloader-configuration
                (bootloader grub-bootloader)
                (targets (list "/dev/vda"))
                (keyboard-layout keyboard-layout)))

  ;; The list of file systems that get "mounted".  The unique
  ;; file system identifiers there ("UUIDs") can be obtained
  ;; by running 'blkid' in a terminal.
  (file-systems (cons* (file-system
                         (mount-point "/")
                         (device (uuid "eac49cb7-6a75-4373-9951-e7ee9a18b840"
                                       'btrfs))
                         (options "compress=zstd")
                         (type "btrfs")) %base-file-systems)))
