;;; Guix System para Acer Aspire AL14-31P instalado en /dev/nvme0n1 (NVMe 119.2 GiB).
;;;
;;; Reemplaza a Void Linux/Ryoku: este esquema borra todo el disco.
;;;
;;; Esquema:
;;;   nvme0n1p1   1 GiB  vfat   label ESP        -> /boot/efi
;;;   nvme0n1p2 ~110 GiB btrfs  label guix-root
;;;                      subvolumen @guix         -> /
;;;   nvme0n1p3   8 GiB  swap   label swap        -> swap
;;;
;;; Antes de `guix system init`, desde el live de instalación:
;;;   sudo sgdisk --zap-all /dev/nvme0n1
;;;   sudo sgdisk -n1:0:+1G -t1:EF00 -c1:ESP \
;;;               -n2:0:-8G -t2:8300 -c2:guix-root \
;;;               -n3:0:0   -t3:8200 -c3:swap /dev/nvme0n1
;;;   sudo mkfs.vfat -F 32 -n ESP /dev/nvme0n1p1
;;;   sudo mkfs.btrfs -L guix-root /dev/nvme0n1p2
;;;   sudo mkswap -L swap /dev/nvme0n1p3
;;;   sudo mount -t btrfs -o subvolid=5 /dev/nvme0n1p2 /mnt
;;;   sudo btrfs subvolume create /mnt/@guix
;;;   sudo umount /mnt
;;;   sudo mount -t btrfs -o subvol=@guix,compress=zstd:1,noatime /dev/nvme0n1p2 /mnt
;;;   sudo mkdir -p /mnt/boot/efi
;;;   sudo mount /dev/nvme0n1p1 /mnt/boot/efi
;;;   sudo swapon /dev/nvme0n1p3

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

  ;; La raíz está en la NVMe interna: módulos NVMe + i915.
  ;; Guix añade automáticamente el módulo Btrfs por el file-system de raíz.
  (initrd-modules
   (append (list "nvme" "i915")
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

  ;; Instala GRUB en la ESP y registra la entrada EFI "Guix" en la NVRAM.
  ;; Después de instalar, borrar las entradas viejas de Ryoku/Void con
  ;; `efibootmgr` y dejar Guix primero en BootOrder.
  (bootloader (bootloader-configuration
               (bootloader grub-efi-bootloader)
               (targets '("/boot/efi"))
               (keyboard-layout %my-layout)))

  ;; nvme0n1p3: partición swap de 8 GiB.
  (swap-devices
   (list (swap-space
          (target (file-system-label "swap")))))

  (file-systems
   (append
    (list
     (file-system
      (device (file-system-label "guix-root"))
      (mount-point "/")
      (type "btrfs")
      (options "subvol=@guix,compress=zstd:1,noatime"))
     (file-system
      (device (file-system-label "ESP"))
      (mount-point "/boot/efi")
      (type "vfat")
      (options "noatime")))
    %base-file-systems)))
