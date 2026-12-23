(use-modules (gnu) (gnu packages))
(use-service-modules desktop ssh sound xorg)
(use-package-modules shells)

(define %my-layout (keyboard-layout "latam"))

(operating-system
  (locale "es_CL.utf8")
  (timezone "America/Santiago")
  (keyboard-layout %my-layout)
  (host-name "guix-btw")

  (users (cons (user-account
                (name "affe")
                (comment "Affe")
                (group "users")
                (shell (file-append zsh "/bin/zsh"))
                (supplementary-groups '("wheel" "netdev" "audio" "video")))
               %base-user-accounts))

  ;; Solo lo necesario para administrar y reparar el sistema.
  ;; El resto de herramientas va en guix-home-config.scm.
  (packages
   (append (list zsh)
           (specifications->packages
            (list "vim" "git" "tmux" "curl"))
           %base-packages))

  (services
   (append
    (list (service openssh-service-type
                   (openssh-configuration
                    (permit-root-login #f)
                    (allow-empty-passwords? #f)
                    ;; Cambia a #f cuando tengas tus claves en ~/.ssh/authorized_keys
                    ;; o declaradas en (authorized-keys ...).
                    (password-authentication? #t))))
    (modify-services %desktop-services
      (delete gdm-service-type)
      (delete pulseaudio-service-type))))

  (bootloader (bootloader-configuration
               (bootloader grub-efi-bootloader)
               (targets '("/boot/efi"))
               (keyboard-layout %my-layout)))

  (swap-devices (list (swap-space
                        (target (uuid
                                 "b35a505c-0d19-450a-95c6-b89d95dac16c")))))

  (file-systems
   (append
    (list (file-system
            (device (uuid "90ec51fb-c9af-40b4-8288-58886cce3864" 'ext4))
            (mount-point "/")
            (type "ext4"))
          (file-system
            (device (uuid "0FE3-C34E" 'fat32))
            (mount-point "/boot/efi")
            (type "vfat")))
    %base-file-systems)))
