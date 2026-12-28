(package! pilish)
(package! rainbow-delimiters)
(package! forge)

(package! haki-theme
  :recipe(:host github
          :repo "idlip/haki"))

(package! typst-ts-mode
  :recipe (:host github
           :repo "eki3z/typst-ts-mode"))

(package! temple-os-theme
  :recipe(:host github
          :repo "Noodl3r/temple-os-emacs-theme")
  :pin "8c1aafc88c7203ae4b44620073289691d665baae")

(package! leuven-theme
  :recipe(:host github
          :repo "fniessen/emacs-leuven-theme")
  :pin "5cedf3c02dd33386c74ef3de3fb37ac0ddee85be")

(package! modus-nordic-night-theme
  :recipe(:host codeberg
          :repo "ashton314/modus-nordic-night")
  :pin "7fcb8e303a673400583953a68c22df89b9d4e087")


(package! vulkanite-theme
  :recipe(:host github
          :repo "Meskour/vulkanite-theme-emacs")
  :pin "4b9856eadee5d4b466ac2b79c48c9df4a05bfba0")

(package! typst-overlay
  :recipe (:host github
           :repo "hesampakdaman/typst-overlay"))
