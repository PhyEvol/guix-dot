(define-module (guix-home-config)
	#:use-module (gnu home services desktop)   ; home-dbus-service-type
	#:use-module (gnu home services sound)     ; home-pipewire-service-type
  #:use-module (gnu home)
  #:use-module (gnu home services)
  #:use-module (gnu home services shells)
  #:use-module (gnu packages)
  #:use-module (gnu services)
  #:use-module (guix gexp))

(define home-config
  (home-environment
    (packages
     (specifications->packages
      (list
       ;; shell y herramientas
       "git" "tmux" "fastfetch" "starship" "zoxide" "fzf" "eza" "btop"
       "zsh-autosuggestions" "zsh-syntax-highlighting" 
       ;; escritorio
       "sway" "foot" "grim" "slurp" "wl-clipboard" "umbriel"
       "xdg-desktop-portal-umbriel" "luciole"
       "noctalia-shell" "sound-theme-freedesktop"
       ;; fuentes
       "font-iosevka-term"
	;; Apps
	"librewolf"
	;; Sistema
	"xdg-desktop-portal" "xdg-desktop-portal-gtk" "dbus"   ; para dbus-update-activation-environment

       )))

    (services
     (append
       (list
	(service home-dbus-service-type)
	(service home-pipewire-service-type)

       (service home-zsh-service-type
                (home-zsh-configuration
                 (zshrc (list (local-file "files/zshrc" "zshrc")))))

       (service home-xdg-configuration-files-service-type
                `(("sway/config"
                   ,(local-file "files/sway-config" "sway-config"))
                  ("foot/foot.ini"
                   ,(plain-file "foot.ini"
                                "[main]\nfont=Iosevka Term:size=11\n"))
                  ("tmux/tmux.conf"
                   ,(plain-file "tmux.conf"
                                "set -g mouse on\nset -g history-limit 50000\nset -g default-terminal screen-256color\n"))
                  ("git/config"
                   ,(plain-file "git-config"
                                "[http]\n    version = HTTP/1.1\n    lowSpeedLimit = 1000\n    lowSpeedTime = 300\n")))))
      %base-home-services))))

home-config
