;; This "manifest" file can be passed to 'guix package -m' to reproduce
;; the content of your profile.  This is "symbolic": it only specifies
;; package names.  To reproduce the exact same profile, you also need to
;; capture the channels being used, as returned by "guix describe".
;; See the "Replicating Guix" section in the manual.

(specifications->manifest
 (list "ungoogled-chromium"
       "icecat"
       "icedove"
       "xfce4-netload-plugin"
       "xfce4-diskperf-plugin"
       "xfce4-cpugraph-plugin"
       "xfce4-cpufreq-plugin"
       "vlc"
       "virt-viewer"
       "mpv"
       "keepass"
       "audacious"
       "rsync"
       "git"
       "tmux"
       "mc"
       "xfce4-xkb-plugin"
       "git-minimal"
       "vim"
       "pinfo"
       "ncdu"
       "lsof"
       "fastfetch-minimal"
       "btop"
       "strace"
       "file"
       "procps-top-normal"
       "pil-git-scripts"))
