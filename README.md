
# OWON VDS1022/I Oscilloscope

This software is an unofficial release for the VDS1022 with a few improvements :

* Scripts to install the app on Linux/Windows/Mac
* A Python API to directly communicate with the device to log, analyse and plot
* New shortcuts: single trigger, trigger level, offsets, coupling, inversion, reset ...
* Added single/normal triggering for the rolling mode (time base >= 100ms/div)
* Added a noise filtering option in the channel menu
* Added a vertical mark cursor to adjust the pulse/slope trigger width
* Added a vertical mark cursor to measure the duty cycle and phase angle
* Added measures for the Math channel
* Added an option in the channel menu to measure a current instead of a voltage
* Added buttons to change the color of the waves
* Added buttons to store/restore the current settings while keeping the same calibration
* Added a x20, x50 and x500 probe ratio
* Improved the device stability and interface
* Simplified the record/play dialog
* Merged the save image / export operation to a single button/dialog
* Many fixes (see [change list](changes.txt))


This software is based on the OWON release for the VDS1022(I) 1.1.1 :  
http://www.owon.com.hk/products_owon_vds_series_pc_oscilloscope  

This device is also sold under different brands:
* Multicomp Pro MP720016 / MP720017
* PeakTech 1290


## Requirements

Java Runtime Environment 8 (1.8) or superior is required.  
Java 11 or superior is recommended especially if you have an HDPI display.  
Installers are available at https://adoptium.net/releases.html (JRE ~40Mb).  
It should work just fine on any computer/laptop as long as there's 200Mb of free RAM.


## Install

Download and extract the latest release :  

https://github.com/florentbr/OWON-VDS1022/tags  

#### Windows 10, 8, 7, XP (x86/amd64)

Right click on `install-win.cmd` and select "Run as administrator".  

The script installs the driver, copies the files, registers for uninstall and creates a menu entry.  
User settings are stored in `%APPDATA%\OWON VDS1022`.  

To debug, run `%PROGRAMFILES%\OWON VDS1022\launch.cmd` or `%PROGRAMFILES(X86)%\OWON VDS1022\launch.cmd`.  
To fully uninstall, open your application manager and select "OWON VDS1022" .  

#### Linux (Debian based, Arch based, Puppy, Fedora ...)

Open a terminal window in this folder and execute `sudo bash install-linux.sh` .  

The script builds a package according to the distribution and installs it with the default package manager.  
User settings are stored in `$HOME/.owon-vds-tiny` once the application is launched.  

To debug, run `owon-vds-tiny` from a console.  
To fully uninstall, open your application manager and select "owon-vds-tiny" or "OWON VDS1022"  

#### Flatpak (local/private build)

This repository now includes a first Flatpak manifest at `io.github.florentbr.OWONVDS1022.yaml` .
It packages the existing Java desktop application and its bundled Linux USB libraries into a sandbox.
For local/private builds, the manifest disables Flatpak Builder's automatic AppStream compose step so the build does not depend on the host `appstream-compose` binary.

Install the build prerequisites and runtime first:
```shell
./flatpak/host-flatpak-env.sh flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

./flatpak/host-flatpak-env.sh flatpak install --user flathub org.freedesktop.Platform//24.08 org.freedesktop.Sdk//24.08 org.freedesktop.Sdk.Extension.openjdk11//24.08

sudo apt install flatpak-builder     # Debian/Ubuntu example
```

Build and install the Flatpak locally:
```shell
./flatpak/host-flatpak-env.sh flatpak-builder --user --install --force-clean flatpak-build io.github.florentbr.OWONVDS1022.yaml

./flatpak/host-flatpak-env.sh flatpak run io.github.florentbr.OWONVDS1022
```

If you are running these commands from the VS Code snap, keep the `flatpak/host-flatpak-env.sh` wrapper.
Without it, Flatpak `--user` operations can land in the snap-private XDG directories instead of your normal home directory.

Inside the sandbox the application still uses `$HOME/.owon-vds-tiny` .
Flatpak persists that directory on the host at `$HOME/.var/app/io.github.florentbr.OWONVDS1022/.owon-vds-tiny` .

The manifest disables host network access and does not grant broad filesystem access.
If you keep Flatpak 1.12.7 as the minimum supported version, the manifest cannot restrict raw USB access to just `5345:1234`.
That Flatpak release only supports coarse `--device=` grants, so the current manifest uses `--device=all`.
The tighter USB model arrived later with Flatpak 1.15.11+ via `--device=usb` and the USB portal, which is the first version family that can evolve toward vendor/product-scoped USB access.

To make the oscilloscope accessible as an unprivileged user, install the host udev rule from `flatpak/70-owon-vds-tiny.rules`:
```shell
sudo install -Dm755 flatpak/owon-vds-tiny-unbind.sh /usr/local/libexec/owon-vds-tiny-unbind.sh
sudo install -Dm644 flatpak/70-owon-vds-tiny.rules /etc/udev/rules.d/70-owon-vds-tiny.rules
sudo udevadm control --reload-rules
sudo udevadm trigger
```

That host rule is also the practical way to narrow USB access on Flatpak 1.12.7.
The sandbox still sees USB device nodes because of `--device=all`, but without the rule the scope node is typically owned by `root:root` and cannot be opened by the user.
With the rule in place, the intended `5345:1234` device becomes accessible while unrelated USB devices remain unavailable unless host policy also grants them access.
The Flatpak-specific rule uses `TAG+="uaccess"` and `MODE="0660"` so access is granted to the active local desktop user rather than to every user on the machine.
On current Ubuntu kernels the same device is also auto-bound by `usb_serial_simple`, which makes libusb fail with `Resource busy`; the companion `flatpak/owon-vds-tiny-unbind.sh` helper is installed above so the udev rule can detach that driver on plug-in.
If the oscilloscope is already connected, either unplug and reconnect it after installing the rule, or run `sudo /usr/local/libexec/owon-vds-tiny-unbind.sh` once before retesting.

If your distro does not apply `uaccess` ACLs to raw USB device nodes, use a distro-specific group rule instead, or as a last resort revert that one rule line to the original upstream `MODE="0666"` behavior.

If you need extra access for a specific workflow, add it explicitly with Flatpak overrides instead of broadening the manifest.
For example, enable the SCPI server with `flatpak override --user --share=network io.github.florentbr.OWONVDS1022` or allow exports to the default download folder with `flatpak override --user --filesystem=xdg-download:create io.github.florentbr.OWONVDS1022` .

This improves containment of the Java app and bundled native libraries, but it does **not** isolate the host kernel from a malicious oscilloscope firmware.
If the threat model is hostile hardware, prefer a VM with USB passthrough or a dedicated sacrificial machine.

#### macOS (64 bits Intel and ARM Apple silicon)

Open a terminal window in this folder (without Rosetta) and execute `sudo bash install-mac.sh` .  

The script simply writes the files into `/Applications/OWON VDS1022` .  
User settings are stored in `~/Library/Application Support/OWON VDS1022`.  
To debug, run `/Applications/OWON VDS1022.app/Contents/MacOS/launch` from a console.  
To fully uninstall, delete `/Applications/OWON VDS1022` and `~/Library/Application Support/OWON VDS1022`  


## Calibration

The device can be calibrated either automatically (Home/Utility/Auto-Calibrate) or manually (F2).
The Auto-Calibrate adjusts the zero offset/amplitude but not the gain since it requires a reference voltage.

If you wish to calibrate the device manually then:
* Disconnect the probes
* Press F2 to open the calibration dialog
* Select the Zero compensation tab
* For each voltage, adjust the calibration as to obtain a 0v signal
* Select the Zero amplitude tab
* For each voltage, adjust the calibration as to obtain a 0v signal
* Select the Gain tab
* For each voltage, connect the probe to a reference voltage and adjust the calibration

The factory calibration is stored directly in the device in the flash memory.  
The current calibration is stored in the user folder as "VDS1022xxxxxx-cals.json".  

## API

This project provides a Python API to directly communicate with the device.  
It can be used for data logging or to analyse and visualise the samples in a [Jupyter Notebook](https://jupyter.org/).  
The code and examples are available in the [api/python folder](api/python).  

To install the `vds1022` module, run:
```shell
pip install api/python
````

Simple measure :

```python
from vds1022 import *

dev = VDS1022(debug=0)
dev.set_channel(CH1, range='10v', offset=1/10, probe='x10')

for frames in dev.fetch_iter(freq=2) :
    print('Vrms:%s     ' % frames.ch1.rms(), end='\r')
```

Plotting in a Jupyter notebook:

```python
from vds1022 import *

dev = VDS1022()
dev.set_sampling('100k')
dev.set_channel(CH1, range='20v', coupling=DC, offset=5/10, probe='x10')
dev.set_channel(CH2, range='20v', coupling=DC, offset=1/10, probe='x10')
dev.set_trigger(CH1, EDGE, RISE, position=1/2, level='2v')
frames = dev.fetch()
frames.plot()
```

![jupyter-plot](https://user-images.githubusercontent.com/918557/147412836-92f8b244-b0de-4b86-abb7-e431406660e2.png)


## SCPI Protocol

This device supports the SCPI protocol once the application is lauched and running.  
The server is off by default. Go to Utility to enable it.  

## Safety

This scope can measure 40v peak to peak with a 1x probe and 400v with a 10x probe.  
The max input voltage is 40v for the VDS1022 and 400v for the isolated version (VDS1022i).  

Since 230v AC RMS is 650v peak to peak, you can't analyse the main with a 10x probe.  
To safely probe the main, use a 100x probe and only connect the ground of the probes to ground/earth.  
To safely probe between two potentials, even if it's a Neutral, either use two probes and substract the waves (Math menu) or use a differential probe.  

You shouldn't connect the ground of the probe to a potential unless you know exacly what you are doing. You'll have to make sure that it doesn't loop back to the main ground/earth thought the computer power supply if connected. Also, check that it's properly isolated from your oscilloscope and computer/laptop case if the applied voltage is not safe. It should be the case with the isolated version (VDS1022i). Be also aware that the channels have a common ground which would create a short if connected to two different voltages. If you want to know more on the subject, search for "ground loop oscilloscope" and "earthing system".

## Changes

See [changes.txt](changes.txt)

## Donation

If you like it and want to support its development, you can buy me a beer.

[![paypal](https://www.paypalobjects.com/en_US/FR/i/btn/btn_donateCC_LG.gif)](https://www.paypal.com/donate/?cmd=_donations&business=7DUHBU9VETYXE)
