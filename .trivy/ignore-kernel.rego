package trivy

# Ignore kernel packages — they require host-level fixes and are not actionable within containers
ignore {
	startswith(input.PkgName, "kernel")
}
