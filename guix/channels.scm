;; Versão exata (commit) do Guix de onde TODOS os pacotes vêm.
;; Cada commit do canal é assinado e autenticado pelo próprio Guix.
(list (channel
       (name 'guix)
       (url "https://git.guix.gnu.org/guix.git")
       (branch "master")
       (commit "018ad9eb12ac5ed0579da242999ab8882ba0aec2")
       (introduction
        (make-channel-introduction
         "9edb3f66fd807b096b48283debdcddccfea34bad"
         (openpgp-fingerprint
          "BBB0 2DDF 2CEA F6A8 0D1D  E643 A2A0 6DF2 A33A 54FA")))))
