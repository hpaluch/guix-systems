;; This channel file can be passed to 'guix pull -C' or to
;; 'guix time-machine -C' to obtain the Guix revision that was
;; used to populate this profile.

(list
     ;; Note: these other commits were also used to install some of the packages in this profile:
     ;;   "9e55fade823e3d78199b565f076b385d0a6e2b52"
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
)
