;; This channel file can be passed to 'guix pull -C' or to
;; 'guix time-machine -C' to obtain the Guix revision that was
;; used to populate this profile.

(list
     (channel
      (name 'guix)
      (url "https://git.guix.gnu.org/guix.git")
      (branch "master")
      (commit "8e7e06932da79ce75015eecce31bdf45a635e51d")
      (introduction
       (make-channel-introduction
        "9edb3f66fd807b096b48283debdcddccfea34bad"
        (openpgp-fingerprint
         "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA"))))
     (channel
      (name 'hpaluch-channel)
      (url "file:///home/ansible/local-mirrors/guix-packages.git")
      (branch "master")
      (commit "0ad04e793a5c24a953303bc7b5f67db119e52811")
      (introduction
       (make-channel-introduction
        "73f3f771199ba8ee3605491d7b8b5d42c17527a7"
        (openpgp-fingerprint
         "2384 EED6 1C4C DE48 720F  4695 C7CF EA9D 8AFB E946"))))
)
