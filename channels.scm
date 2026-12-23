(list (channel
       (name 'guix)
       (url "https://git.guix.gnu.org/guix.git")
       (branch "master")
       (commit "c4610ec2e652c4ac6ba9459bd64344ddbd4a4965")
       (introduction
        (make-channel-introduction
         "9edb3f66fd807b096b48283debdcddccfea34bad"
         (openpgp-fingerprint
          "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA"))))
      (channel
       (name 'midnight)
       (url "https://codeberg.org/stampede/midnight.git")
       (branch "main")
       (introduction
        (make-channel-introduction
         "d97d1568954cfcbf543c9fcdfd5771e2b730ae19"
         (openpgp-fingerprint
          "640A 2C3C E948 22D3 394B 40C3 CAFA EECA 00FF 9B1E"))))
      ;; Kernel estándar y firmware no libre para el portátil (WiFi, Bluetooth,
      ;; audio SOF y gráficos Intel).
      (channel
       (name 'nonguix)
       (url "https://gitlab.com/nonguix/nonguix")
       (branch "master")
       (introduction
        (make-channel-introduction
         "897c1a470da759236cc11798f4e0a5f7d4d59fbc"
         (openpgp-fingerprint
          "2A39 3FFF 68F4 EF7A 3D29  12AF 6F51 20A0 22FB B2D5")))))
