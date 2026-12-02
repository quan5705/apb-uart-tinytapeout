# Doc tat ca corner hien tai va tim driver qua ket noi, khong dung ten cell cu.
set block [ord::get_db_block]
estimate_parasitics -global_routing
set_max_transition 0.60 [current_design]
set drivers [dict create]
foreach corner [sta::corners] {
 set cname [$corner name]
 set report sta08_slew_${cname}.rpt
 report_check_types -corner $cname -max_slew -violators -digits 6 > $report
 set f [open $report r];set content [read $f];close $f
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
}
# Khoi phuc gioi han chinh thuc truoc khi ghi SDC va chay timing.
set_max_transition 0.75 [current_design]
set changed 0
dict for {name inst} $drivers {
 set old [[$inst getMaster] getName]
 if {![regexp {^(sky130_fd_sc_hd__.+)_([0-9]+)$} $old all family strength]} {continue}
 set candidates {}
 foreach size {2 4 8 16} {if {$size > $strength} {lappend candidates ${family}_$size}}
 if {[string match sky130_fd_sc_hd__clkdlybuf* $old] || [string match sky130_fd_sc_hd__dlygate* $old]} {set candidates {sky130_fd_sc_hd__buf_2 sky130_fd_sc_hd__buf_4}}
 foreach cell $candidates {
  set master [[ord::get_db] findMaster $cell]
  if {$master eq "NULL"} {continue}
  if {[$inst swapMaster $master]} {puts "STA08 SLEW: $name $old -> $cell";incr changed;break}
 }
}
puts "STA08 SLEW: candidates=[dict size $drivers] changed=$changed"
source $::env(SCRIPTS_DIR)/openroad/common/dpl.tcl
