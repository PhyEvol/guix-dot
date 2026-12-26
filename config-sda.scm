;;; Guix System para Acer Aspire AL14-31P instalado en /dev/sda (SSD USB 240G).
;;;
;;; No usar en /dev/nvme0n1 (Void Linux / Ryoku).
;;;
;;; Esquema:
;;;   sda1  vfat   UUID 63A8-16A8                            -> /boot/efi
;;;   sda2  swap   UUID 453c7c01-84a4-48a7-810d-bfd3253a6678 -> swap
;;;   sda3  btrfs  UUID 897bfcc1-60fb-4c75-b897-99521cb772b2
;;;         subvolumen @guix                                  -> /
;;;
;;; El subvolumen @guix debe crearse en el nivel superior de sda3 antes de
;;; ejecutar `guix system init`. No tocar el subvolumen @games.

(use-modules (gnu)
             (gnu packages)
             (gnu services base)
             (gnu services desktop)
             (gnu system file-systems)
             (gnu system linux-initrd)      ; base-initrd-modules
             (guix gexp)                    ; plain-file
             (nongnu packages linux)        ; linux + firmware Intel
             (nongnu system linux-initrd))  ; microcode-initrd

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

  ;; La raíz está en un SSD conectado por USB: hacen falta los módulos de
  ;; almacenamiento USB además de i915. Guix añade automáticamente los
  ;; módulos de Btrfs a partir del file-system de raíz.
  (initrd-modules
   (append (list "usb_storage" "uas" "sd_mod"
                 "xhci_pci" "xhci_hcd" "i915")
           (base-initrd-modules linux)))

  ;; Firmware necesario para el portátil (todos de (nongnu packages linux)):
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
          (cons "https://substitutes.nonguix.org"
                %default-substitute-urls))
         (authorized-keys
          (cons (plain-file
                 "nonguix.pub"
                 "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))\n")
                %default-authorized-guix-keys)))))))

  ;; Escribe GRUB en sda1 en la ruta fallback EFI/BOOT/BOOTX64.EFI.
  ;; No crea ni reordena entradas en la NVRAM (BootOrder queda intacto).
  (bootloader (bootloader-configuration
               (bootloader grub-efi-removable-bootloader)
               (targets '("/boot/efi"))
               (keyboard-layout %my-layout)))

  ;; sda2: swap existente, no usada por Void Linux.
  (swap-devices
   (list (swap-space
          (target (uuid "453c7c01-84a4-48a7-810d-bfd3253a6678")))))

  (file-systems
   (append
    (list
     (file-system
      (device (uuid "897bfcc1-60fb-4c75-b897-99521cb772b2" 'btrfs))
      (mount-point "/")
      (type "btrfs")
      (options "subvol=@guix,compress=zstd:1,noatime"))
     (file-system
      (device (uuid "63A8-16A8" 'fat32))
      (mount-point "/boot/efi")
      (type "vfat")
      (options "noatime")))
    %base-file-systems)))
