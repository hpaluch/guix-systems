;; This channel file can be passed to 'guix pull -C' or to
;; 'guix time-machine -C' to obtain the Guix revision that was
;; used to populate this profile.

(list
     ;; Note: these other commits were also used to install some of the packages in this profile:
     ;;   "c6e027d419bba0a7ee6533eceee385f54d30784b"
     ;;   "973dbc8c00de826f3c38468b09519d30d064eea3"
     (channel
      (name 'guix)
      (url "https://git.guix.gnu.org/guix.git")
      (branch "master")
      (commit "f392f1394807b439b1fcada3a47542e4f35f53fd")
      (introduction
       (make-channel-introduction
        "9edb3f66fd807b096b48283debdcddccfea34bad"
        (openpgp-fingerprint
         "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA"))))
     (channel
      (name 'hpaluch-channel)
      (url "https://github.com/hpaluch/guix-packages.git")
      (branch "master")
      (commit "73f3f771199ba8ee3605491d7b8b5d42c17527a7")
      (introduction
       (make-channel-introduction
        "73f3f771199ba8ee3605491d7b8b5d42c17527a7"
        (openpgp-fingerprint
         "2384 EED6 1C4C DE48 720F  4695 C7CF EA9D 8AFB E946"))))
     (channel
      (name 'my-channel)
      (url "file:///home/ansible/projects/github.com/hpaluch/guix-packages")
      (branch "master")
      (commit "59e9a634e84bfd967f0595ac0f1b8fd021ac2680"))
)
