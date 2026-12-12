# Tim driver co slew gan gioi han tai moi corner; bao ve truoc khi giam drive.
set block [ord::get_db_block]
set protected [dict create]
set_max_transition 0.60 [current_design]
foreach corner [sta::corners] {
 set cname [$corner name]
 set report sta13_power_guard_${cname}.rpt
 report_check_types -corner $cname -max_slew -violators -digits 6 > $report
 set f [open $report r];set content [read $f];close $f
 foreach line [split $content "\n"] {
  if {![regexp {^\s*(\S+)/([^/\s]+)\s+[-0-9.]+\s+[-0-9.]+\s+[-0-9.]+\s+\(VIOLATED\)} $line all name pinname]} {continue}
  set inst [$block findInst $name]
  if {$inst eq "NULL"} {continue}
  set pin [$inst findITerm $pinname]
  if {$pin eq "NULL"} {continue}
  set net [$pin getNet]
  if {$net eq "NULL"} {continue}
  foreach term [$net getITerms] {
   if {[$term getIoType] eq "OUTPUT"} {dict set protected [[$term getInst] getName] 1}
  }
 }
}
set_max_transition 0.75 [current_design]

# Giu FF, buffer, driver da sua va drive lon de tranh tai tao vi pham hold/slew.
foreach inst [$block getInsts] {
 set name [$inst getName]
 set cell [[$inst getMaster] getName]
 if {[regexp {__(.*buf|dlygate|df|sd|dl)} $cell] || [regexp {_(4|8|16)$} $cell] ||
     $name in {_0903_ _0932_ _0810_ _0706_ _0877_ _0713_ _0944_ fanout61 fanout8 fanout58 fanout26 fanout18 fanout53 fanout60} ||
     [string match sta11_buf* $name]} {dict set protected $name 1}
}
set changed_protection {}
dict for {name unused} $protected {
 set inst [$block findInst $name]
 if {![$inst isDoNotTouch]} {
  set_dont_touch [get_cells $name]
  lappend changed_protection $name
 }
}
puts "STA13 POWER: recover=20 protected=[dict size $protected]"
repair_timing -recover_power 20 -setup_margin 1.0 -hold_margin 0.10 -verbose
# Chi bo co bao ve do khoi nay them; giu nguyen co dont_touch cua flow.
foreach name $changed_protection {unset_dont_touch [get_cells $name]}
