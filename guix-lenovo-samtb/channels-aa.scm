;; This channel file can be passed to 'guix pull -C' or to
;; 'guix time-machine -C' to obtain the Guix revision that was
;; used to populate this profile.

(list
     ;; Note: these other commits were also used to install some of the packages in this profile:
     ;;   "5a7931a6f12c6d1398d8b42466bea8ac6ebeee87"
     ;;   "ce2ea7ae421014f27e5eb6d51e14c4c14f8c0ed3"
     ;;   "3927dc7e252ea381ada2c2f2f55a8897fb1816d3"
     ;;   "6ae3f810ac142874fcf7fbf0b3de7b91d5e6cf61"
     (channel
      (name 'guix)
      (url "https://git.guix.gnu.org/guix.git")
      (branch "master")
      (commit "cd7265a2c35f15a5b68b08900ce6fd7957ad156f")
      (introduction
       (make-channel-introduction
        "9edb3f66fd807b096b48283debdcddccfea34bad"
        (openpgp-fingerprint
         "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA"))))
     (channel
      (name 'my-channel)
      (url "file:///home/aa/projects/github.com/hpaluch/guix-packages")
      (branch "master")
      (commit "59e9a634e84bfd967f0595ac0f1b8fd021ac2680"))
)
