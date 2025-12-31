This is my fork of Drazion's Unofficail Build 42 Mapping Tools for Project Zomboid
This repo is used to create Linux binary release packages.

- Tourian @ PZ Unnoficial Mapping Discord


About PZWorldEd
-------------------------------------------------------------------------------

PZWorldEd is a prototype, totally unofficial world editor for indie game
Project Zomboid (http://projectzomboid.com).

TileZed Integration
-------------------------------------------------------------------------------

This package includes a `tilezed.desktop` file for Linux systems. To register
TileZed as the default handler for `.tbx` map files, copy it to your applications
directory:

    cp tilezed.desktop ~/.local/share/applications/

Or install system-wide:

    sudo cp tilezed.desktop /usr/share/applications/

Update the `Exec=` line in the file to point to your TileZed installation
if needed. After installing, "Open in TileZed" actions will launch TileZed
with the appropriate map file.
