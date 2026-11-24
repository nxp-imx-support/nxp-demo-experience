# GoPoint for i.MX Applications Processors

[![License badge](https://img.shields.io/badge/License-Proprietary-red)](./LICENSE.txt)
[![Target badge](https://img.shields.io/badge/Target-i.MX_Applications_Processors-blue)](https://www.nxp.com/products/processors-and-microcontrollers/arm-processors/i-mx-applications-processors:IMX_HOME)
![Language badge](https://img.shields.io/badge/Language-C%2B%2B17%20%2F%20QML-orange)
![Build badge](https://img.shields.io/badge/Build-CMake-064F8C)
![Version badge](https://img.shields.io/badge/Version-5.1-green)

> **NOTE:** The NXP Demo Experience is now GoPoint for i.MX Applications Processors.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Visual Overview](#visual-overview)
- [Architecture](#architecture)
- [Repository Structure](#repository-structure)
- [Release Information](#release-information)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Building the Project](#building-the-project)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the Project](#running-the-project)
- [Examples](#examples)
- [Command Reference](#command-reference)
- [API Documentation](#api-documentation)
- [Known Issues and Workarounds](#known-issues-and-workarounds)
- [Troubleshooting](#troubleshooting)
- [Related Documentation](#related-documentation)
- [Support](#support)
- [Contributing](#contributing)
- [Licensing](#licensing)

## Overview

NXP's *GoPoint for i.MX Applications Processors* unlocks a world of possibilities. This user-friendly
application launches pre-built examples shipped with the Linux BSP, giving you hands-on experience with
the capabilities of your i.MX SoC. GoPoint targets anyone who wants to showcase the features of NXP SoCs.

The application examples included in GoPoint are easy to run for users of all skill levels, which makes
complex use cases accessible to everyone. Some examples require basic knowledge of Evaluation Kit (EVK)
setup, such as changing Device Tree Blob (DTB) files.

This repository contains the GoPoint launcher application itself. The example applications and their
metadata live in a separate repository. See [Related Documentation](#related-documentation).

## Features

- Qt 6 / QML graphical launcher for i.MX example applications.
- Text-based user interface (TUI) built on ncurses for headless or serial-console use.
- Command-line mode that launches a demo directly by identifier, without any interface.
- Demo catalog loading, filtering, and detail pages driven by an external demo list.
- Light and dark UI themes, with the selection persisted across reboots.
- Wi-Fi scan, connect, disconnect, and status helper scripts integrated into the UI.
- Ethernet and Wi-Fi IP address display in the menu.
- Persistent user settings.

## Visual Overview

The screenshot below shows the GoPoint graphical launcher running on an i.MX EVK.

![GoPoint graphical user interface showing the demo launcher grid on an i.MX EVK](./assets/gopoint-ui.png)

*Figure 1. GoPoint UI*

## Architecture

The following diagram is derived from the build definition in `CMakeLists.txt` and the repository layout.

```mermaid
graph TD
    A["main.cpp / main.qml<br/>(application entry point)"] --> B["engine/<br/>C++ core"]
    B --> B1["DemoManager<br/>Demo / DemoPage"]
    B --> B2["DemoFilterModel"]
    B --> B3["SettingsManager"]
    B --> B4["WiFiManager"]
    B --> C["gui/<br/>QML front end"]
    B --> D["tui/<br/>ncurses front end"]
    B4 --> E["scripts/<br/>wifi helper shell scripts"]
    B1 --> F["demos.json<br/>(nxp-demo-experience-demos-list)"]
    C --> G["assets/<br/>icons, logo, theme art"]
```

*Figure 2. GoPoint application structure. The C++ engine drives both the QML and TUI front ends and reads
the demo catalog provided by the example applications package.*

GoPoint offers three entry points, all served by the same C++ engine.

```mermaid
flowchart LR
    U["gopoint"] --> G["QML graphical launcher"]
    T["gopoint tui"] --> N["ncurses text interface"]
    R["gopoint run &lt;demo-id&gt;"] --> X["Launch one demo directly"]
    G --> E["Demo process"]
    N --> E
    X --> E
```

*Figure 3. Entry points, derived from the argument handling in `main.cpp`.*

## Repository Structure

```text
nxp-demo-experience/
├── CMakeLists.txt              # CMake build definition (project version, targets, install rules)
├── Doxyfile                    # Doxygen configuration for the optional API docs target
├── main.cpp                    # Application entry point and command-line handling
├── main.qml                    # Root QML window
├── qml.qrc                     # Qt resource collection for QML and assets
├── engine/                     # C++ core logic
│   ├── Demo.cpp/.h             # Single demo model
│   ├── DemoManager.cpp/.h      # Demo catalog loading and management
│   ├── DemoPage.cpp/.h         # Demo page model and demos.json parsing
│   ├── DemoFilterModel.cpp/.h  # Search and category filtering
│   ├── NavConstants.h          # Navigation sentinel constants
│   ├── SettingsManager.cpp/.h  # Persistent application settings
│   └── WiFiManager.cpp/.h      # Wi-Fi control through helper scripts
├── gui/                        # QML user interface components
│   ├── AboutDialog.qml         # About dialog
│   ├── AppInfo.qml             # Centralized branding and version strings
│   ├── ColorBar.qml            # NXP brand color bar
│   ├── DefaultButton.qml       # Shared button component
│   ├── DemoDetails.qml         # Demo detail pane
│   ├── DemoGrid.qml            # Demo grid view
│   ├── DemoPage.qml            # Demo page container
│   ├── LeftMenu.qml            # Filter and navigation menu
│   ├── MainMenu.qml            # Main menu
│   ├── MenuSection.qml         # Menu section component
│   ├── ThemeManager.qml        # Light and dark theme handling
│   ├── WiFiSettings.qml        # Wi-Fi settings panel
│   └── ZeroStateView.qml       # Empty-state view
├── tui/                        # ncurses text user interface
│   └── TUIWindow.cpp/.h
├── assets/                     # Icons, NXP logo, UI screenshot, theme art (dark/, light/)
├── scripts/                    # Wi-Fi helper scripts
│   ├── wificonnect.sh
│   ├── wifidisconnect.sh
│   ├── wifiscan.sh
│   └── wifistatus.sh
├── licenses/                   # Third-party license texts
├── LICENSE.txt                 # Repository license
├── SW-Content-Register.txt     # Software content register
└── SBOM-*.spdx.json            # Software bill of materials
```

## Release Information

GoPoint is compatible with the i.MX family Linux BSP available at
[IMXLINUX](https://www.nxp.com/IMXLINUX). GoPoint and its bundled applications ship in the binary demo
files published on that page.

Alternatively, include GoPoint and its applications in your own Yocto image by adding the
`packagegroup-imx-gopoint` package group. This package group is already included in the `imx-full-image`
image when the `fsl-imx-xwayland` distribution is selected on supported devices.

```text
packagegroup-imx-gopoint
```

The table below lists the GoPoint framework components for the `lf-6.18.54_2.2.0` release.

| Name | Branch |
|---|---|
| `nxp-demo-experience` | `lf-6.18.54_2.2.0` |
| `nxp-demo-experience-demos-list` | `lf-6.18.54_2.2.0` |
| `nxp-demo-experience-assets` | `lf-6.18.54_2.2.0` |
| `meta-nxp-demo-experience` | `wrynose-6.18.54-2.2.0` |

The application version reported by this release is **5.1**, as set by `project(gopoint VERSION 5.1 ...)`
in `CMakeLists.txt` and surfaced through `APP_VERSION` at runtime.

> **NOTE:** Links in this file that point at the `lf-6.18.54_2.2.0` and `wrynose-6.18.54-2.2.0` branches
> of the public GitHub mirror resolve only after those release branches are published to the mirror.

For the list of supported boards, see the
[supported boards table in meta-nxp-demo-experience](https://github.com/nxp-imx-support/meta-nxp-demo-experience/blob/wrynose-6.18.54-2.2.0/README.md#supported-boards).

### Changes in the lf-6.18.54_2.2.0 release

- Bumped the application version to 5.1.
- Fixed board matching so that SoC identifiers are compared as whole tokens. For example, `imx95` no longer
  matches `imx952`, so demos are no longer offered on boards they were not built for.

### Changes in the lf-6.18.37_2.1.0 release

- Renamed the application to GoPoint for i.MX Applications Processors and bumped the version to 5.0.
- Added a Wi-Fi settings panel, and Ethernet and Wi-Fi IP address display in the menu.
- Added persistence for the dark and light theme selection across reboots.
- Added a zero-state view and reworked the demo details and demo grid selection behavior.
- Added Doxygen API documentation and an optional `docs` build target.
- Modernized QML imports to the Qt 6 versionless form.
- Hardening and stability work: demos and probes now run through `QProcess` argument lists instead of a
  shell, `QProcess` memory leaks were fixed, and command-line bounds checks were added.
- Centralized brand colors and navigation sentinel constants, and replaced magic key codes in the TUI
  with named constants.

### Changes in the lf-6.18.20_2.0.0 release

- Added Ara2 Vision Examples, LLM Edge Studio, VLM Edge Studio, and Smart Device Gateway into GoPoint.
- Added i.MX 943 support for TSN 802.1Qbv.
- Bug fixes.

## Prerequisites

The requirements below come from `CMakeLists.txt`.

| Requirement | Version | Notes |
|---|---|---|
| CMake | 3.28 or later | Set by `cmake_minimum_required(VERSION 3.28)` |
| C++ compiler | C++17 | `CMAKE_CXX_STANDARD_REQUIRED` is `ON`, so the standard is required, not optional |
| Qt | 6.2 or later | `Core`, `Qml`, and `Quick` components |
| ncurses | Any version providing `menu` and `panel` | Used by the TUI front end |
| Doxygen | Any recent version | Optional. Only needed for the `docs` target |
| Yocto SDK for i.MX | Matching your BSP release | Provides the cross-compilation environment |
| Target hardware | i.MX Applications Processor EVK | Running the i.MX Linux BSP |

You also need an i.MX EVK reachable over the network, plus `ssh` and `scp` on your host machine for
deployment.

## Getting Started

1. Clone the repository.

   ```bash
   git clone https://github.com/nxp-imx-support/nxp-demo-experience.git
   cd nxp-demo-experience
   ```

2. Check out the branch that matches your BSP release. For the `lf-6.18.54_2.2.0` release, use the
   `lf-6.18.54_2.2.0` branch.

   ```bash
   git checkout lf-6.18.54_2.2.0
   ```

3. Confirm which branch you are on before building.

   ```bash
   git status
   ```

4. Continue with [Building the Project](#building-the-project).

## Building the Project

Source the Yocto SDK environment setup script, then configure the build. Adjust the SDK path so that it
matches your installed toolchain and BSP release.

```bash
source /opt/fsl-imx-xwayland/6.18-whinlatter/environment-setup-armv8a-poky-linux
cmake -B build
```

Compile the project and copy the resulting binary to the EVK. Replace `<EVK_IP_ADDRESS>` with the IP
address of your board.

```bash
cmake --build build/
scp build/gopoint root@<EVK_IP_ADDRESS>:
```

## Installation

### Install the Wi-Fi helper scripts on the EVK

The Wi-Fi helper scripts must live in `/opt/gopoint-apps/scripts/wifi`, which is the location the
build system installs to and the path `WiFiManager` reads from. Create the directory on the EVK first if
it does not already exist.

```console
root@imx95evk:~#  mkdir -p /opt/gopoint-apps/scripts/wifi/
```

Then copy the scripts from your host to the EVK.

```bash
scp -r scripts/* root@<EVK_IP_ADDRESS>:/opt/gopoint-apps/scripts/wifi/
```

### Install targets used by CMake

When GoPoint is installed through the build system, the following destinations apply. These values come
from the `install()` rules in `CMakeLists.txt`.

| Component | Destination |
|---|---|
| `gopoint` executable | `/opt/gopoint/bin` |
| Wi-Fi helper scripts | `/opt/gopoint-apps/scripts/wifi` |

The Wi-Fi scripts are installed with owner read, write, and execute permissions, plus group and world
read and execute permissions.

## Configuration

GoPoint reads its demo catalog and its downloadable asset list from the example applications package.
The demo entries reference executables under `/opt/gopoint-apps/scripts/` on the target.

- Demo catalog and download manifest: see the
  [example applications package](#related-documentation) repository.
- User settings: managed at runtime by `SettingsManager`.
- UI theme: selectable in the interface, backed by the `assets/dark/` and `assets/light/` asset sets.

### Demo catalog location

`DemoPage` reads the catalog from a fixed base directory on the target, defined by the `DEMOPATH` member
in `engine/DemoPage.h` as `/opt/gopoint-apps`. The catalog file and its companion art directories are
therefore expected at the following paths.

| Content | Path on target |
|---|---|
| Demo catalog | `/opt/gopoint-apps/demos.json` |
| Demo icons | `/opt/gopoint-apps/icon/` |
| Demo screenshots | `/opt/gopoint-apps/screenshot/` |

If the catalog is missing, GoPoint logs a warning naming `demos.json` and shows no demos.

```console
root@imx95evk:~#  ls /opt/gopoint-apps/demos.json
```

### Theme setting file

`SettingsManager` persists the selected theme to a plain-text file under the Qt application
configuration directory. The directory is resolved with
`QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation)` and the file name `theme` is
appended. The organization and application names are set in `main.cpp` to `NXP` and `GoPoint`. On the
target, where the BSP sets `HOME=/root/` for the Weston session, this resolves to the following file.

```text
/root/.config/NXP/GoPoint/theme
```

The file contains only the selected theme name, written as a single line of text. To inspect it on the
EVK, run the following.

```console
root@imx95evk:~#  cat /root/.config/NXP/GoPoint/theme
```

Delete the file to reset the theme to the default on the next launch.

```console
root@imx95evk:~#  rm /root/.config/NXP/GoPoint/theme
```

## Running the Project

GoPoint offers a graphical user interface, a text user interface, and a direct command-line mode. Only
one demo can run at a time.

### Graphical user interface

On boards where GoPoint is available, an NXP logo appears in the top left-hand corner of the screen.
Click this logo to start the demo launcher.

Once the launcher opens, use the following controls:

1. Select the icon on the left to expand the filter menu, then choose a category or subcategory to filter
   the demos shown in the launcher.
2. Browse the scrollable list of demos supported on your EVK, with any filters applied. Click a demo to
   bring up information about it.
3. Read the name, category, and description of the selected demo.
4. Click **Launch Demo** to start the selected demo. To force-quit it, click **Stop current demo**, which
   appears once a demo is running.

> **NOTE:** Only one demo can be launched at a time. For internet access, use the Wi-Fi Selector on
> supported boards to connect to a Wi-Fi network.

### Text user interface

You can also launch demos from the command line, either by logging in to the board remotely or through
the onboard serial debug console. Most demos still require a display to run successfully.

> **NOTE:** If prompted for a login, the default user name is `root` and no password is required.

To start the text user interface (TUI), run the following command on the board.

```console
# gopoint tui
```

Navigate the interface with these keyboard inputs:

| Input | Action |
|---|---|
| Up and down arrow keys | Select a demo from the list on the left |
| Enter | Run the selected demo |
| Q or Ctrl+C | Quit the interface |
| H | Open the help menu |

Close a demo either onscreen or by pressing Ctrl+C.

### Command-line mode

To launch a single demo directly, without the graphical or text interface, pass `run` followed by the
demo identifier.

```console
# gopoint run <demo-id>
```

Running `run` without an identifier prints the usage message and the identifiers that support this mode.

```console
Usage: gopoint run <demo-id>
Available CLI demos: ...
```

### Running a locally built binary

If you copied a locally built binary to the `root` home directory as shown in
[Building the Project](#building-the-project), run it from there.

```console
root@imx95evk:~#  ./gopoint
```

If GoPoint is installed through the build system, run the installed binary instead.

```console
root@imx95evk:~#  /opt/gopoint/bin/gopoint
```

## Examples

GoPoint launches the example applications provided by the example applications package. Those examples
cover Machine Learning, Multimedia, Security, Communication, GPU, and NPU use cases.

For the list of supported examples and per-example instructions, see the
[GoPoint for i.MX Applications Processors User Guide (GPNTUG)](https://www.nxp.com/IMXLINUX).

A typical end-to-end flow looks like this:

```bash
# 1. Set up the cross-compilation environment
source /opt/fsl-imx-xwayland/6.18-whinlatter/environment-setup-armv8a-poky-linux

# 2. Configure and build
cmake -B build
cmake --build build/

# 3. Deploy the launcher and the Wi-Fi helper scripts
scp build/gopoint root@<EVK_IP_ADDRESS>:
scp -r scripts/* root@<EVK_IP_ADDRESS>:/opt/gopoint-apps/scripts/wifi/
```

## Command Reference

| Task | Command |
|---|---|
| Clone the repository | `git clone https://github.com/nxp-imx-support/nxp-demo-experience.git` |
| Switch to the release branch | `git checkout lf-6.18.54_2.2.0` |
| Check working tree state | `git status` |
| Set up the SDK environment | `source /opt/fsl-imx-xwayland/6.18-whinlatter/environment-setup-armv8a-poky-linux` |
| Configure the build | `cmake -B build` |
| Compile | `cmake --build build/` |
| Build the API documentation | `cmake --build build/ --target docs` |
| Copy the binary to the EVK | `scp build/gopoint root@<EVK_IP_ADDRESS>:` |
| Start the graphical launcher on the board | `gopoint` |
| Start the text user interface on the board | `gopoint tui` |
| Launch one demo from the command line | `gopoint run <demo-id>` |
| Create the Wi-Fi script directory on the EVK | `mkdir -p /opt/gopoint-apps/scripts/wifi/` |
| Copy the Wi-Fi scripts to the EVK | `scp -r scripts/* root@<EVK_IP_ADDRESS>:/opt/gopoint-apps/scripts/wifi/` |
| Scan for Wi-Fi networks on the EVK | `/opt/gopoint-apps/scripts/wifi/wifiscan.sh` |
| Connect to a Wi-Fi network on the EVK | `/opt/gopoint-apps/scripts/wifi/wificonnect.sh` |
| Show Wi-Fi status on the EVK | `/opt/gopoint-apps/scripts/wifi/wifistatus.sh` |
| Disconnect from Wi-Fi on the EVK | `/opt/gopoint-apps/scripts/wifi/wifidisconnect.sh` |
| Inspect the persisted theme on the EVK | `cat /root/.config/NXP/GoPoint/theme` |

## API Documentation

The source is annotated for Doxygen, and `CMakeLists.txt` defines an optional `docs` target. The target
is only created when Doxygen is found, and it does not affect the normal build.

```bash
cmake --build build/ --target docs
```

Generated documentation is written to the `docs/` directory, which is excluded from version control by
`.gitignore`.

## Known Issues and Workarounds

The following issues apply to the `lf-6.18.54_2.2.0` release.

| Issue | Workaround |
|---|---|
| MIPI-CSI cameras do not work by default. | See chapter 7.3.8 in the [i.MX Linux User's Guide (UG10163)](https://www.nxp.com/docs/en/user-guide/UG10163.pdf) for instructions on how to start them. |
| Applications that use cameras require the camera to support the frame rate and resolution listed in the application. | Other formats are not guaranteed to work. Use a camera that matches the documented frame rate and resolution. |
| Voice functionality is no longer supported for any application that uses voice. | See [VOICE](https://www.nxp.com/design/software/embedded-software/voice-technology:VOICE) for other options. |

## Troubleshooting

| Symptom | Likely cause | Suggested action |
|---|---|---|
| CMake configuration fails on `find_package(Qt6 ...)` | Qt 6.2 or later is not available in the environment | Source the correct Yocto SDK environment setup script before running `cmake -B build` |
| CMake configuration fails on `find_package(Curses ...)` | ncurses development files are missing | Use an SDK image that provides ncurses with the `menu` and `panel` libraries |
| CMake reports that the minimum version is not met | CMake is older than 3.28 | Upgrade CMake or use the SDK-provided CMake |
| The `docs` target does not exist | Doxygen was not found when CMake configured the build | Install Doxygen, then re-run `cmake -B build` |
| Wi-Fi controls do not work in the UI | Helper scripts are missing or not executable on the target | Verify the scripts exist in `/opt/gopoint-apps/scripts/wifi` and are executable |
| Demo list is empty in the UI | The demo catalog is not installed on the target | Confirm `/opt/gopoint-apps/demos.json` exists, then install the example applications package on the EVK |
| Demo icons or screenshots do not appear | The catalog art directories are missing | Confirm `/opt/gopoint-apps/icon/` and `/opt/gopoint-apps/screenshot/` are populated |
| The theme resets on every boot | The theme file cannot be written | Confirm `/root/.config/NXP/GoPoint/` is writable on the target |

To verify that the Wi-Fi scripts landed in the right place and are executable, run this on the EVK.

```console
root@imx95evk:~#  ls -l /opt/gopoint-apps/scripts/wifi/
```

## Related Documentation

- [GoPoint for i.MX Applications Processors User Guide (GPNTUG)](https://www.nxp.com/IMXLINUX)
- [GoPoint for i.MX Applications Processors - Example Applications Package](https://github.com/nxp-imx-support/nxp-demo-experience-demos-list)
- [GoPoint for i.MX Applications Processors - Assets](https://github.com/nxp-imx-support/nxp-demo-experience-assets)
- [meta-nxp-demo-experience](https://github.com/nxp-imx-support/meta-nxp-demo-experience) (Yocto meta layer and supported boards table)
- [i.MX Applications Processors](https://www.nxp.com/products/processors-and-microcontrollers/arm-processors/i-mx-applications-processors:IMX_HOME)
- [Embedded Linux for i.MX Applications Processors (IMXLINUX)](https://www.nxp.com/IMXLINUX)

The following documents are referenced by the GoPoint User Guide.

| Reference | Link |
|---|---|
| i.MX Yocto Project User's Guide (UG10164) | [https://www.nxp.com/doc/UG10164](https://www.nxp.com/doc/UG10164) |
| i.MX Linux User's Guide (UG10163) | [https://www.nxp.com/docs/en/user-guide/UG10163.pdf](https://www.nxp.com/docs/en/user-guide/UG10163.pdf) |
| TSN 802.1Qbv Demonstration using i.MX 8M Plus (AN13995) | [https://www.nxp.com/doc/AN13995](https://www.nxp.com/doc/AN13995) |
| i.MX 8M Plus Gateway for Machine Learning Inference Acceleration (AN13650) | [https://www.nxp.com/doc/AN13650](https://www.nxp.com/doc/AN13650) |
| 8-microphone array board (8MIC-RPI-MX8) | [https://www.nxp.com/part/8MIC-RPI-MX8](https://www.nxp.com/part/8MIC-RPI-MX8) |
| i.MX 8MIC-RPI-MX8 Board Quick Start Guide | [https://www.nxp.com/webapp/Download?colCode=IMX-8MIC-QSG](https://www.nxp.com/webapp/Download?colCode=IMX-8MIC-QSG) (requires an nxp.com sign-in) |

## Support

Use the [NXP Community](https://community.nxp.com/) forums for all questions and issue reports about
i.MX Linux and GoPoint, including defects in this repository. The NXP Community forums are the supported
channel for this project.

When you report an issue, include the following so it can be reproduced:

- Your board and SoC, for example i.MX 95 EVK.
- The BSP release you are running, for example `lf-6.18.54_2.2.0`.
- The branch of this repository that you built from.
- The GoPoint version reported in the About dialog, for example 5.0.
- The exact command you ran and the full console output.

## Contributing

This repository is not open to external contributions. It is released by NXP as part of the i.MX Linux
BSP, and changes are made through the internal NXP release process.

If you have found a defect or want to request a change, report it on the
[NXP Community](https://community.nxp.com/) forums rather than opening a pull request. See
[Support](#support) for the information to include.

## Licensing

This repository is licensed under the
[LA_OPT_Online Code Hosting NXP_Software_License](./LICENSE.txt) license.

Third-party license texts are collected in the [`licenses/`](./licenses) directory. See
[SW-Content-Register.txt](./SW-Content-Register.txt) for the software content register.
