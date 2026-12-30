# Shared setup. Start each tool in a new private working directory.
set root [file normalize [file join [file dirname [info script]] ..]]
set top divide_q8_8_seq
proc required {key} {
    if {![info exists ::env($key)] || $::env($key) eq ""} { error "Set $key" }
    return $::env($key)
}
proc input_file {key} {
    set p [file normalize [required $key]]
    if {![file isfile $p] || ![file readable $p]} { error "Check $key" }
    return $p
}
proc fresh_dir {name} {
    set path [file normalize [file join [pwd] $name]]
    if {[string first "$::root/" "$path/"] == 0} { error "Use a private directory outside the repository" }
    if {[file exists $path]} { error "Refusing to overwrite $name" }
    file mkdir $path
    return $path
}
