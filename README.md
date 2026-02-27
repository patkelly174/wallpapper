# 💻 wallpapper / wallpapper-exif

![Build Status](https://github.com/mczachurski/wallpapper/workflows/Build/badge.svg)
[![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange.svg?style=flat)](https://developer.apple.com/swift/)
[![Swift Package Manager](https://img.shields.io/badge/SPM-compatible-4BC51D.svg?style=flat)](https://swift.org/package-manager/)
[![Platforms macOS 10.14+](https://img.shields.io/badge/Platforms-macOS%2010.14%2B-lightgray.svg?style=flat)](https://developer.apple.com/macos/)

![wallpaper](Images/wallpaper.png)

This is a simple console application for macOS that creates dynamic wallpapers (introduced in macOS Mojave, 10.14). It targets macOS 10.14+. [Here](https://www.youtube.com/watch?v=TVqfPzdsbzY) you can watch how dynamic wallpapers work. You can also read more about dynamic wallpapers in the following articles:

- [macOS Mojave dynamic wallpaper](https://itnext.io/macos-mojave-dynamic-wallpaper-fd26b0698223)
- [macOS Mojave dynamic wallpapers (II)](https://itnext.io/macos-mojave-dynamic-wallpapers-ii-f8b1e55c82f)
- [macOS Mojave dynamic wallpapers (III)](https://itnext.io/macos-mojave-wallpaper-iii-c747c30935c4)

## Examples

Below you can download prepared dynamic wallpapers:

- Earth view ([download](https://www.dropbox.com/s/kd2g59qswchsd0v/Earth%20View.heic?dl=0))
![earth](Images/earth-01.gif)

- Cyberpunk 2077 ([download](https://www.dropbox.com/s/54iupz5kmveh61j/cyberpunk-01.heic?dl=0))
![cyberpunk](Images/cyberpunk-01.gif)

## Build and install

You need Xcode 15+ (Swift 5.9+) installed.

### Homebrew

Open your terminal and run following commands.

```bash
brew tap mczachurski/wallpapper
brew install wallpapper
```

### Manually

Open your terminal and run following commands.

```bash
$ git clone https://github.com/mczachurski/wallpapper.git
$ cd wallpapper
$ swift build -c release
$ BIN_PATH=$(swift build -c release --show-bin-path)
$ sudo install -m 0755 "$BIN_PATH/wallpapper" /usr/local/bin/
$ sudo install -m 0755 "$BIN_PATH/wallpapper-exif" /usr/local/bin/
```

Tip: if `/usr/local/bin` is not on your `PATH` (common on Apple Silicon), use `/opt/homebrew/bin` or `~/.local/bin` instead.

You can also build using the `build.sh` script (it uses SwiftPM and copies binaries into `output/`).

```bash
$ git clone https://github.com/mczachurski/wallpapper.git
$ cd wallpapper
$ ./build.sh
$ sudo install -m 0755 output/wallpapper /usr/local/bin/
$ sudo install -m 0755 output/wallpapper-exif /usr/local/bin/
```

Now in the console you can run `wallpapper --help` to see the available subcommands. Common examples:

- `wallpapper generate -i wallpapper.json -o output.heic`
- `wallpapper validate -i wallpapper.json`
- `wallpapper extract -i Catalina.heic -o output.plist`

Legacy flags `-i` and `-e` are still supported.

That's all. Now you can build your own dynamic wallpapers.

### Troubleshooting

If you get an error during the Swift build portion of install, try downloading the entire Xcode IDE (not just the tools) from the app store. Then run 

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer 
```

and run the installation command again.

## Getting started

If you have done the above commands you can build a dynamic wallpaper. It's really easy. First, put all your pictures into one folder and create a `json` file with the picture descriptions in the same folder. The application supports three kinds of dynamic wallpapers.

### Solar

For a wallpaper based on solar coordinates, the `json` file should have the structure shown below.

```json
[
  {
    "fileName": "1.png",
    "isPrimary": true,
    "isForLight": true,
    "altitude": 27.95,
    "azimuth": 279.66
  },
  {
    "fileName": "2.png",
    "altitude": -31.05,
    "azimuth": 4.16
  },
  ...
  {
    "fileName": "16.png",
    "isForDark": true,
    "altitude": -28.63,
    "azimuth": 340.41
  }
]
```

Properties:

- `fileName` - name of picture file name (you can use same file for few nodes).
- `isPrimary` - information about image which is primary image (it will be visible after creating `heic` file). Only one of the file can be primary.
- `isForLight` - if `true` picture will be displayed when user chose "Light (static)" wallpaper
- `isForDark` - if `true` picture will be displayed when user chose "Dark (static)" wallpaper
- `altitude` - is the angle between the Sun and the observer's local horizon.
- `azimuth` - that is the angle of the Sun around the horizon.

To calculate proper altitude and azimuth you can use `wallpapper-exif` application or web page: [https://keisan.casio.com/exec/system/1224682277](https://keisan.casio.com/exec/system/1224682277). In web page you have to put place where you take a photo and the date. Then system generate for you altitude and azimuth of the Sun during whole day.

### Time

For a wallpaper based on OS time, the `json` file should have the structure shown below.

```json
[
    {
        "fileName": "1.png",
        "isPrimary": true,
        "isForLight": true,
        "time": "2012-04-23T10:25:43Z"
    },
    {
        "fileName": "2.png",
        "time": "2012-04-23T14:32:12Z"
    },
    {
        "fileName": "3.png",
        "time": "2012-04-23T18:12:01Z"
    },
    {
        "fileName": "4.png",
        "isForDark": true,
        "time": "2012-04-23T20:10:45Z"
    }
]
```

Properties:

- `fileName` - name of picture file name (you can use same file for few nodes).
- `isPrimary` - information about image which is primary image (it will be visible after creating `heic` file). Only one of the file can be primary.
- `isForLight` - if `true` picture will be displayed when user chose "Light (static)" wallpaper
- `isForDark` - if `true` picture will be displayed when user chose "Dark (static)" wallpaper
- `time` - time when wallpaper will be changed (most important is hour).

### Appearance

For wallpapers based on OS appearance settings (light/dark) you need a much simpler JSON file, and you should use only two images (one for light and one for dark theme).

```json
[
    {
        "fileName": "1.png",
        "isPrimary": true,
        "isForLight": true
    },
    {
        "fileName": "2.png",
        "isForDark": true
    }
]
```

Properties:

- `fileName` - name of picture file name.
- `isPrimary` - information about image which is primary image (it will be visible after creating `heic` file). Only one of the file can be primary.
- `isForLight` - if `true` picture will be displayed when user uses light theme
- `isForDark` - if `true` picture will be displayed when user uses dark theme

### Preparing wallpapers

When you have the `json` file and all pictures, you can generate the `heic` file by running:

```bash
wallpapper generate -i wallpapper.json -o output.heic
```

You should get a new file: `output.heic`. Set this file as a new wallpaper and enjoy your own dynamic wallpaper!

### Validation and dry run

Validate inputs without generating a file:

```bash
wallpapper validate -i wallpapper.json
```

Perform a dry run (validate only):

```bash
wallpapper generate -i wallpapper.json --dry-run
```

By default, image sizes are checked. Use `--skip-image-checks` to skip that step. If the output file exists, use `--overwrite` to replace it.

### Extracting metadata

You can extract metadata from existing `heic` file. You have to run following command:

```bash
wallpapper extract -i Catalina.heic
```

Metadata should be printed as output on the console.

Also it's possible to extract and save whole `plist` file:

```bash
wallpapper extract -i Catalina.heic -o output.plist
```

### Calculating sun position

If your photos contain GPS Exif metadata and creation time, you can use the `wallpapper-exif` application to generate a `json` file with Sun `altitude` and `azimuth`. Example usage:

```bash
$ wallpapper-exif 1.jpeg 2.jpeg 3.jpeg
```

`json` should be produced as output on the console.

Sun calculations have been created based on the [JavaScript library](https://github.com/mourner/suncalc) created by [Vladimir Agafonkin](http://agafonkin.com/en) ([@mourner](https://github.com/mourner)).
