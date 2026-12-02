package trivy

import future.keywords

# Ignore kernel packages — these require host-level fixes and are not
# actionable within containers.
default ignore = false

ignore if {
	startswith(input.PkgName, "kernel")
}

ignore if {
	input.PkgName == "linux-firmware"
}
