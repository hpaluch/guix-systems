;; This "manifest" file can be passed to 'guix package -m' to reproduce
;; the content of your profile.  This is "symbolic": it only specifies
;; package names.  To reproduce the exact same profile, you also need to
;; capture the channels being used, as returned by "guix describe".
;; See the "Replicating Guix" section in the manual.

(specifications->manifest
 (list "keepassxc"
       "git-lfs"
       "terminator"
       "libreoffice"
       "mpv"
       "vlc"
       "xsane"
       "keepass"
       "audacious"
       "mesa-utils"
       "xdriinfo"
       "curl"
       "sysstat"
       "powercap"
       "cpupower"
       "qemu"
       "difftastic"
       "tlp"
       "evince"
       "vimb"
       "midori"
       "icecat"
       "git-minimal"
       "dillo"
       "vim"
       "mc"
       "tmux"
       "net-tools"
       "mullvadbrowser"
       "ungoogled-chromium"
       "file"
       "btop"
       "pil-git-scripts"
       "procps-top-normal"))
