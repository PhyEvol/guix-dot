;;; Configuración del sistema Guix para el portátil (Acer Aspire AL14-31P).
;;;
;;; Usa Nonguix para el kernel Linux estándar y los firmwares que necesita el
;;; hardware: WiFi Intel (iwlwifi), Bluetooth Intel, audio SOF e i915.
;;;
;;; Esquema de disco simple (sin cifrado, sin btrfs, sin swap):
;;;   partición EFI   vfat  etiqueta BOOT       -> /boot
;;;   partición raíz  ext4  etiqueta guix-root  -> /
;;;
;;; Al instalar, formatear con:
;;;   mkfs.vfat -F 32 -n BOOT /dev/nvme0n1p1
;;;   mkfs.ext4 -L guix-root /dev/nvme0n1p2

(use-modules (gnu)
             (gnu packages)
             (gnu services base)
             (gnu services desktop)
             (gnu system file-systems)
             (nongnu packages linux)
             (nongnu system linux-initrd))
(use-service-modules desktop sound xorg)
(use-package-modules shells)

(define %my-layout (keyboard-layout "latam"))

(operating-system
  (locale "es_CL.utf8")
  (timezone "America/Santiago")
  (keyboard-layout %my-layout)
  (host-name "guix-btw")

  ;; Kernel estándar (no linux-libre) + microcódigo de Intel.
  (kernel linux)
  (initrd microcode-initrd)
  (initrd-modules
   (append (list "nvme" "i915")
           (base-initrd-modules linux)))

  ;; Firmware necesario para el portátil:
  ;;   iwlwifi-firmware -> WiFi Intel Alder Lake-N (8086:54f0)
  ;;   ibt-hw-firmware  -> Bluetooth Intel Jefferson Peak (8087:0aaa)
  ;;   sof-firmware     -> audio Sound Open Firmware (Intel Alder Lake-N)
  ;;   i915-firmware    -> GuC/HuC/DMC para gráficos Intel UHD
  (firmware
   (cons* iwlwifi-firmware
          ibt-hw-firmware
          sof-firmware
          i915-firmware
          %base-firmware))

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
    (list (service bluetooth-service-type
                   (bluetooth-configuration
                    (auto-enable? #t))))
    (modify-services %desktop-services
      (delete gdm-service-type)
      (delete pulseaudio-service-type)
      ;; Sustitutos de Nonguix para no compilar el kernel/firmware localmente.
      (guix-service-type config =>
        (guix-configuration
         (inherit config)
         (substitute-urls
          (append (list "https://substitutes.nonguix.org")
                  %default-substitute-urls))
         (authorized-keys
          (append (list (plain-file
                         "nonguix.pub"
                         "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))\n"))
                  %default-authorized-guix-keys)))))))

  (bootloader (bootloader-configuration
               (bootloader grub-efi-bootloader)
               (targets '("/boot"))
               (keyboard-layout %my-layout)))

  (file-systems
   (append
    (list
     (file-system
      (device (file-system-label "guix-root"))
      (mount-point "/")
      (type "ext4"))
     (file-system
      (device (file-system-label "BOOT"))
      (mount-point "/boot")
      (type "vfat")))
    %base-file-systems)))
