# Ignore kernel packages - they require host-level fixes and are not actionable within containers
package trivy

import rego.v1

ignore contains input.VulnerabilityID if {
  input.PkgName == "kernel"
}

ignore contains input.VulnerabilityID if {
  startswith(input.PkgName, "kernel-")
}
