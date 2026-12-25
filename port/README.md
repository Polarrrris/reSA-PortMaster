## Notes

Thanks to [Almamu and the sa_modern contributors](https://github.com/Almamu/sa_modern) for the game's source and its Linux port, aap for [librw](https://github.com/aap/librw), and [SilentPatch](https://github.com/CookiePLMonster/SilentPatch) for fixes.

The game is built from [reSA](https://github.com/Polarrrris/reSA), and its Vulkan renderer is [librw-vulkan](https://github.com/Polarrrris/librw-vulkan). It needs a Vulkan 1.3 driver and glibc 2.38 or newer; there is no OpenGL ES version.

## Installation

Copy the folders `anim`, `audio`, `data`, `models` and `text`, and the file `stream.ini`, from the PC game, version 1.0, into `ports/gtasa/` (4.7 GB). `movies` is not needed. Other PC versions are not tested; the mobile version and the Definitive Edition don't work.

Or make a folder `ps2data` from your American PlayStation 2 disc, version 3.00, with reSA's `ps2import` on a PC, and copy it to `ports/gtasa/` (5.3 GB). See [reSA-PortMaster](https://github.com/Polarrrris/reSA-PortMaster).

The first launch is slower while the graphics pipelines are built. They are kept in `ports/gtasa/userfiles/cache`.

Settings and saves are in `ports/gtasa/userfiles/`. Delete `sa.ini` there to get the default settings back. Select + Start quits the game.
