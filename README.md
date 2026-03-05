# opkg
A simple package manager for the Odin programming language.

## Requirements
- [Odin](https://odin-lang.org/docs/install/)
- [Git](https://git-scm.com/downloads)

## Installation
Download the latest `opkg.exe` from the [releases](https://github.com/TheSKid0110/opkg/releases) page and add it to your PATH.

## Usage

### Initialize a project
Creates an `odin.pkg` file in the current directory.
```
opkg init
```

### Add a package
Clones the package from GitHub and adds it to `odin.pkg`.
```
opkg add github.com/user/repo
```

### Install all packages
Reads `odin.pkg` and installs all dependencies. Run this after cloning a project.
```
opkg install
```

### Remove a package
Deletes the package folder and removes it from `odin.pkg`.
```
opkg remove github.com/user/repo
```

## The odin.pkg file
When you run `opkg init` it creates an `odin.pkg` file in your project:
```json
{
    "name": "my_project",
    "version": "1.0.0",
    "dependencies": {
        "github.com/laytan/odin-http": "main"
    }
}
```

## Using installed packages
Packages are installed into a `packages/` folder in your project. Import them in your Odin code like this:
```odin
import "packages/github.com/laytan/odin-http"
```

Add `packages/` to your `.gitignore` so dependencies are not committed to your repo. Others can run `opkg install` to get them.

## Contributing
Contributions are welcome. Open an issue or pull request on [GitHub](https://github.com/TheSKid0110/opkg).
