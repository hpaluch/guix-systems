;; This channel file can be passed to 'guix pull -C' or to
;; 'guix time-machine -C' to obtain the Guix revision that was
;; used to populate this profile.

(list
     ;; Note: these other commits were also used to install some of the packages in this profile:
     ;;   "267ad43071ee254b26e7e89f083f11f8105cf673"
     ;;   "15da9cf45993bf9abf5ca269d0c1943e9f259152"
     (channel
      (name 'guix)
      (url "https://git.guix.gnu.org/guix.git")
      (branch "master")
      (commit "ee51a3fdc1cc768ec71172ecd488167a5f095181")
      (introduction
       (make-channel-introduction
        "9edb3f66fd807b096b48283debdcddccfea34bad"
        (openpgp-fingerprint
         "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA"))))
     (channel
      (name 'my-channel)
      (url "file:///home/ansible/projects/guix-packages")
      (branch "master")
      (commit "59e9a634e84bfd967f0595ac0f1b8fd021ac2680"))
)
