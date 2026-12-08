package trivy

# Ignore kernel packages — they require host-level fixes and are not actionable within containers.
default ignore = false

ignore {
	regex.match(`^kernel`, input.PkgName)
}
