# Favor Cut

Video editor of [FavorOS](https://favoros.pp.ua): media, cutting, effects, colour, sound and export, each on a page of its own,
with neural effects (upscaling, smooth slow motion, a person cut out, depth and lens blur, skin, faces, colour, light, clean voice) on graphics cards and on the neural module of Snapdragon. Based on Kdenlive and MLT.

Site and installation: <https://favorcut.pp.ua>. The program itself is published only there, in the App Store of FavorOS.

| Folder | Contents |
|---|---|
| `kdenlive/` | Kdenlive 26.12.0 with the changes of Favor Cut; `kdenlive/src/favor` is new |
| `mlt/` | MLT 7.42.0 with small changes |
| `ncnn/` | ncnn 20261020, unchanged |
| `fastrpc/` | FastRPC 1.0.9 with a small change, for the neural module |
| `favor-cut/` | build scripts, the changes as patches, the neural engine (`engine/`) |
| `LIBRARIES` | libraries the program brings along unchanged, with the address of the source code of each |

## Building

`favor-cut/deps.txt` lists the packages of Ubuntu 26.10. `favor-cut/build.sh` builds, `favor-cut/package.py` packs.
`favor-cut/VERSIONS` names the originals, `favor-cut/MODELS` the addresses and sums of the neural networks.

## Licence

Kdenlive and Favor Cut: GPL-3.0-or-later. MLT: LGPL-2.1-or-later, some modules GPL. ncnn and FastRPC: BSD-3-Clause.
The full texts are in each folder. Kdenlive is a project of KDE; Favor Cut is not affiliated with it.
