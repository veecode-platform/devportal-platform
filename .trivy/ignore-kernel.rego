package trivy

import future.keywords.if

default ignore := false

ignore if {
    input.PkgName == "kernel"
}

ignore if {
    startswith(input.PkgName, "kernel-")
}

ignore if {
    input.PkgName == "linux-firmware"
}
