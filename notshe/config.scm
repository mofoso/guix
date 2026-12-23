(use-modules (gnu)
             (gnu system nss)
             (nongnu packages linux)
             (nongnu system linux-initrd))

(use-service-modules desktop networking ssh sound linux)
(use-package-modules)

(operating-system
  (kernel linux)
  (initrd microcode-initrd)
  (firmware (list linux-firmware))

  (host-name "noteshe")
  (timezone "America/Konoha")
  (locale "pt_BR.utf8")

  (keyboard-layout (keyboard-layout "br"))

  (bootloader (bootloader-configuration
               (bootloader grub-bootloader)
               (targets (list "/dev/sda"))
               (keyboard-layout keyboard-layout)))

  ;; Partições
  (file-systems
   (cons* (file-system
            (mount-point "/")
            (device (uuid "UUID-DA-RAIZ"))
            (type "btrfs")
            (options "subvol=@,compress=zstd:3,noatime,ssd,discard=async"))
          (file-system
            (mount-point "/home")
            (device (uuid "UUID-DA-RAIZ"))
            (type "btrfs")
            (options "subvol=@home,compress=zstd:3,noatime,ssd,discard=async"))
          (file-system
            (mount-point "/var/log")
            (device (uuid "UUID-DA-RAIZ"))
            (type "btrfs")
            (options "subvol=@log,compress=zstd:3,noatime,ssd,discard=async"))
          %base-file-systems))

  ;; Usuário
  (users (cons* (user-account
                 (name "shebang")
                 (comment "Um ser desprezível.")
                 (group "users")
                 (home-directory "/home/shebang")
                 (supplementary-groups '("wheel" "netdev" "audio" "video" "input" "lp")))
                %base-user-accounts))

  ;; Pacotes
  (packages
   (append
    (map specification->package
         '("git" "curl" "wget" "vim" "less" "openssh" "sudo" "network-manager" "bluez"))
    %base-packages))

  ;; Serviços
  (services
   (append
    (list
     ;; zram
     (service zram-device-service-type
              (zram-device-configuration
               (size "4G")
               (compression-algorithm 'zstd)))

     ;; Firewall
     (service nftables-service-type))
    %desktop-services))

  (name-service-switch %mdns-host-lookup-nss))
