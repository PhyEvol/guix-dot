(define-module (guix-home-config)
  #:use-module (gnu home)
  #:use-module (gnu home services)
  #:use-module (gnu home services desktop)
  #:use-module (gnu home services fontutils)
  #:use-module (gnu home services shells)
  #:use-module (gnu home services sound)
  #:use-module (gnu packages)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:export (home-config))

(define home-config
  (home-environment
   (packages
    (specifications->packages
     (list
      ;; Shell y utilidades CLI
      "git" "tmux" "fastfetch" "starship" "zoxide" "fzf" "eza" "btop"
      "zsh-autosuggestions" "zsh-syntax-highlighting" "neovim"
      ;; Escritorio Wayland (Umbriel + Noctalia + Luciole)
      "foot" "grim" "slurp" "wl-clipboard"
      "umbriel" "xdg-desktop-portal-umbriel" "luciole"
      "noctalia-shell" "sound-theme-freedesktop"
      "xdg-desktop-portal" "xdg-desktop-portal-gtk"
      ;; Utilidades de audio (wpctl, pw-cli, pw-top)
      "pipewire" "wireplumber"
      ;; Fuentes
      "font-iosevka-term" "font-nerd-symbols"
      ;; Apps
      "librewolf" "yazi" "steam"
      ;; Nvim config
      "ripgrep" "fd"
      "tree-sitter-cli" "gcc-toolchain"
      "lua-language-server" "shfmt"
      "unzip")))

   (services
    (append
     (list
      (service home-dbus-service-type)
      (service home-pipewire-service-type)

      (simple-service 'mis-variables
                      home-environment-variables-service-type
                      '(("XCURSOR_SIZE" . "24")
                        ("EDITOR" . "nvim")
                        ("VISUAL" . "nvim")))

      (simple-service 'mis-fuentes
                      home-fontconfig-service-type
                      (list '(alias (family "monospace")
                                    (prefer (family "Iosevka Term")))))

      (service home-zsh-service-type
               (home-zsh-configuration
                (zshrc (list (local-file "files/zshrc" "zshrc")))))

      (service home-xdg-configuration-files-service-type
               `(("umbriel/config.toml"
                  ,(local-file "files/umbriel-config.toml" "umbriel-config"))
                 ("nvim"
                  ,(local-file "files/nvim" "nvim" #:recursive? #t))

                 ("foot/foot.ini"
                  ,(local-file "files/foot.ini" "foot.ini"))
                 ("tmux/tmux.conf"
                  ,(plain-file "tmux.conf"
                               (string-append
                                "set -g default-terminal \"tmux-256color\"\n"
                                "set -as terminal-features \",foot*:RGB\"\n"
                                "set -as terminal-features \",xterm-256color:RGB\"\n"
                                "set -g mouse on\n"
                                "set -g history-limit 50000\n"
                                "set -s escape-time 10\n"
                                "set -g focus-events on\n"
                                "set -g base-index 1\n"
                                "setw -g pane-base-index 1\n"
                                "set -g renumber-windows on\n"
                                "setw -g mode-keys vi\n")))
                 ("git/config"
                  ,(plain-file "git-config"
                               (string-append
                                "[http]\n"
                                "    version = HTTP/1.1\n"
                                "    lowSpeedLimit = 1000\n"
                                "    lowSpeedTime = 300\n"
                                "[init]\n"
                                "    defaultBranch = main\n"
                                "[core]\n"
                                "    editor = nvim\n"))))))
     
     %base-home-services))))

home-config
