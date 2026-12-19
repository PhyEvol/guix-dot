(use-modules (gnu) (gnu packages) (gnu services xorg))
(use-service-modules desktop ssh)
(use-package-modules shells)

(define %my-layout (keyboard-layout "latam"))

(operating-system
  (locale "es_CL.utf8")
  (timezone "America/Santiago")
  (keyboard-layout %my-layout)
  (host-name "guix")

  (users (cons (user-account
                (name "evol")
                (comment "Evol")
                (group "users")
                (shell (file-append zsh "/bin/zsh"))
                (supplementary-groups '("wheel" "netdev" "audio" "video")))
               %base-user-accounts))

  ;; Solo lo necesario para administrar y reparar el sistema.
  ;; El resto de herramientas va en guix-home-config.scm.
  (packages
   (append (list zsh)
           (specifications->packages
            (list "neovim" "git" "tmux" "curl"))
           %base-packages))

  (services
   (append (list (service openssh-service-type))
           (modify-services %desktop-services
             (delete gdm-service-type))))

  (bootloader (bootloader-configuration
               (bootloader grub-efi-bootloader)
               (targets '("/boot/efi"))
               (keyboard-layout %my-layout)))

  (file-systems
   (append
    (list (file-system
            (device (file-system-label "my-root"))
            (mount-point "/")
            (type "ext4"))
          (file-system
            (device "/dev/vda1")
            (mount-point "/boot/efi")
            (type "vfat")))
    %base-file-systems)))
