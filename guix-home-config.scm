(define-module (guix-home-config)
  #:use-module (gnu home)
  #:use-module (gnu home services)
  #:use-module (gnu home services desktop)
  #:use-module (gnu home services fontutils)
  #:use-module (gnu home services shells)
  #:use-module (gnu home services sound)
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
      "foot" "grim" "slurp" "wl-clipboard"
      "umbriel" "xdg-desktop-portal-umbriel" "luciole"
      "noctalia-shell" "sound-theme-freedesktop"
      "xdg-desktop-portal" "xdg-desktop-portal-gtk"
      ;; fuentes
      "font-iosevka-term" "font-nerd-symbols"
      ;; apps
      "librewolf"
      ;; dbus
      "dbus")))

   (services
    (append
     (list
      (service home-dbus-service-type)
      (service home-pipewire-service-type)
      (simple-service 'mis-variables
                      home-environment-variables-service-type
                      '(("XCURSOR_SIZE" . "24")
                        ("MOZ_ENABLE_WAYLAND" . "1")))      
      (service home-zsh-service-type
               (home-zsh-configuration
                (zshrc (list (local-file "files/zshrc" "zshrc")))))

      (service home-xdg-configuration-files-service-type
               `(("umbriel/config.toml"
                  ,(local-file "files/umbriel-config.toml" "umbriel-config"))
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
