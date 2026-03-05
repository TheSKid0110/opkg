package main

import "core:fmt"
import "core:os"
import "core:encoding/json"

Pkg :: struct {
    name:         string,
    version:      string,
    dependencies: map[string]string,
}

init_project :: proc() {
    if os.exists("odin.pkg") {
        fmt.println("odin.pkg already exists")
        return
    }

    pkg := Pkg{
        name         = "my_project",
        version      = "1.0.0",
        dependencies = make(map[string]string),
    }

    data, err := json.marshal(pkg, {pretty = true})
    if err != nil {
        fmt.println("Error creating odin.pkg:", err)
        return
    }

    write_err := os.write_entire_file("odin.pkg", data)
    if write_err != os.ERROR_NONE {
        fmt.println("Error writing odin.pkg")
        return
    }

    fmt.println("Created odin.pkg")
}

add_package :: proc(repo: string) {
    data, read_err := os.read_entire_file_from_path("odin.pkg", context.allocator)
    if read_err != os.ERROR_NONE {
        fmt.println("No odin.pkg found. Run 'opkg init' first")
        return
    }

    pkg := Pkg{}
    err := json.unmarshal(data, &pkg)
    if err != nil {
        fmt.println("Error reading odin.pkg:", err)
        return
    }

    os.make_directory("packages")

    url := fmt.tprintf("https://%s", repo)
    dest := fmt.tprintf("packages/%s", repo)

    process, spawn_err := os.process_start({
        command = {"git", "clone", url, dest},
    })
    if spawn_err != os.ERROR_NONE {
        fmt.println("Error starting git:", spawn_err)
        return
    }

    state, wait_err := os.process_wait(process)
    if wait_err != os.ERROR_NONE || !state.success {
        fmt.println("git clone failed")
        return
    }

    pkg.dependencies[repo] = "main"

    new_data, marshal_err := json.marshal(pkg, {pretty = true})
    if marshal_err != nil {
        fmt.println("Error marshaling odin.pkg:", marshal_err)
        return
    }

    write_err := os.write_entire_file("odin.pkg", new_data)
    if write_err != os.ERROR_NONE {
        fmt.println("Error writing odin.pkg")
        return
    }

    fmt.println("Added package:", repo)
}

remove_package :: proc(repo: string) {
    data, read_err := os.read_entire_file_from_path("odin.pkg", context.allocator)
    if read_err != os.ERROR_NONE {
        fmt.println("No odin.pkg found. Run 'opkg init' first")
        return
    }

    pkg := Pkg{}
    err := json.unmarshal(data, &pkg)
    if err != nil {
        fmt.println("Error reading odin.pkg:", err)
        return
    }

    if !(repo in pkg.dependencies) {
        fmt.println("Package not found:", repo)
        return
    }

    delete_key(&pkg.dependencies, repo)

    dest := fmt.tprintf("packages/%s", repo)

    rd_process, rd_err := os.process_start({
        command = {"cmd", "/c", "rd", "/s", "/q", dest},
    })
    if rd_err != os.ERROR_NONE {
        fmt.println("Error removing package folder")
        return
    }
    _, rd_wait_err := os.process_wait(rd_process)
    if rd_wait_err != os.ERROR_NONE {
        fmt.println("Error waiting for remove")
        return
    }

    new_data, marshal_err := json.marshal(pkg, {pretty = true})
    if marshal_err != nil {
        fmt.println("Error marshaling odin.pkg:", marshal_err)
        return
    }

    write_err := os.write_entire_file("odin.pkg", new_data)
    if write_err != os.ERROR_NONE {
        fmt.println("Error writing odin.pkg")
        return
    }

    fmt.println("Removed package:", repo)
}

install_packages :: proc() {
    data, read_err := os.read_entire_file_from_path("odin.pkg", context.allocator)
    if read_err != os.ERROR_NONE {
        fmt.println("No odin.pkg found. Run 'opkg init' first")
        return
    }

    pkg := Pkg{}
    err := json.unmarshal(data, &pkg)
    if err != nil {
        fmt.println("Error reading odin.pkg:", err)
        return
    }

    if len(pkg.dependencies) == 0 {
        fmt.println("No dependencies to install")
        return
    }

    os.make_directory("packages")

    for repo in pkg.dependencies {
        dest := fmt.tprintf("packages/%s", repo)
        if os.exists(dest) {
            fmt.println("Already installed:", repo)
            continue
        }

        url := fmt.tprintf("https://%s", repo)
        process, spawn_err := os.process_start({
            command = {"git", "clone", url, dest},
        })
        if spawn_err != os.ERROR_NONE {
            fmt.println("Error cloning:", repo)
            continue
        }

        state, wait_err := os.process_wait(process)
        if wait_err != os.ERROR_NONE || !state.success {
            fmt.println("Failed to clone:", repo)
            continue
        }

        fmt.println("Installed:", repo)
    }
}

main :: proc() {
    args := os.args

    if len(args) < 2 {
        fmt.println("Usage: opkg <command>")
        fmt.println("Commands: init, add, remove, install")
        return
    }

    command := args[1]

    switch command {
    case "init":
        init_project()
    case "add":
        if len(args) < 3 {
            fmt.println("Usage: opkg add github.com/user/repo")
            return
        }
        add_package(args[2])
    case "remove":
        if len(args) < 3 {
            fmt.println("Usage: opkg remove github.com/user/repo")
            return
        }
        remove_package(args[2])
    case "install":
        install_packages()
    case:
        fmt.println("Unknown command:", command)
    }
}