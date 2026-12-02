# Doc cac chan vi pham slew, tim driver cua net de tang kha nang lai.
set block [ord::get_db_block]
for {set pass 0} {$pass < 1} {incr pass} {
    estimate_parasitics -global_routing
    set report sta05_slew_before_${pass}.rpt
    report_check_types -max_slew -violators -digits 6 > $report
    set f [open $report r]
    set content [read $f]
    close $f
    set drivers [dict create]
    foreach line [split $content "\n"] {
        if {![regexp {^\s*(\S+)/([^/\s]+)\s+[-0-9.]+\s+[-0-9.]+\s+[-0-9.]+\s+\(VIOLATED\)} $line all name pinname]} {continue}
        set inst [$block findInst $name]
        if {$inst eq "NULL"} {continue}
        set pin [$inst findITerm $pinname]
        if {$pin eq "NULL"} {continue}
        set net [$pin getNet]
        if {$net eq "NULL" || [$net getSigType] eq "CLOCK"} {continue}
        foreach term [$net getITerms] {
            if {[$term getIoType] eq "OUTPUT"} {dict set drivers [[$term getInst] getName] [$term getInst]}
        }
    }
    set changed 0
    dict for {name inst} $drivers {
        set old [[$inst getMaster] getName]
        if {![regexp {^(sky130_fd_sc_hd__.+)_([0-9]+)$} $old all family strength]} {continue}
        set candidates {}
        foreach size {2 4 8 16} {if {$size > $strength} {lappend candidates ${family}_$size}}
        # Buffer tao tre co cung cuc tinh; hold se duoc sua lai sau GRT.
        if {[string match sky130_fd_sc_hd__clkdlybuf* $old]} {set candidates {sky130_fd_sc_hd__buf_4 sky130_fd_sc_hd__buf_8}}
        foreach cell $candidates {
            set master [[ord::get_db] findMaster $cell]
            if {$master eq "NULL"} {continue}
            if {[$inst swapMaster $master]} {
                puts "STA05 SLEW: $name $old -> $cell"
                incr changed
                break
            }
        }
    }
    puts "STA05 SLEW: pass=$pass changed=$changed"
    if {$changed == 0} {break}
    source $::env(SCRIPTS_DIR)/openroad/common/dpl.tcl
}
