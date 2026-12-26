#!/bin/sh
# Stellt alle Foto-Texturen auf VRAM-Kompression + Mipmaps (Normalmaps als solche). Danach neu importieren.
cd "$(dirname "$0")/../assets/tex" || exit 1
for f in */*.import; do
  n=0; case "$f" in *_nor_gl_*) n=1;; esac
  sed -i -e 's/^compress\/mode=.*/compress\/mode=2/' -e 's/^mipmaps\/generate=.*/mipmaps\/generate=true/' -e "s/^compress\/normal_map=.*/compress\/normal_map=$n/" -e 's/^detect_3d\/compress_to=.*/detect_3d\/compress_to=0/' "$f"
done
cd ../pflanzen && for f in *.import ../bilder/*.import ../leute/*.png.import ../leute/*.jpg.import; do
  n=0; case "$f" in *_n.png*|*haut_normal*) n=1;; esac
  sed -i -e 's/^compress\/mode=.*/compress\/mode=2/' -e 's/^mipmaps\/generate=.*/mipmaps\/generate=true/' -e "s/^compress\/normal_map=.*/compress\/normal_map=$n/" -e 's/^detect_3d\/compress_to=.*/detect_3d\/compress_to=0/' "$f"
done
