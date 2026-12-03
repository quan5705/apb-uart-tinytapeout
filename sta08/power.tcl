# Bao ve buffer, FF va driver da sua slew; chi thu thu nho logic du timing.
set protected {}
foreach inst [[ord::get_db_block] getInsts] {
 set name [$inst getName]
 set cell [[$inst getMaster] getName]
 if {[regexp {__(.*buf|df|sd|dl)} $cell] || [regexp {_(4|8|16)$} $cell]} {
  lappend protected $name
 }
}
set_dont_touch $protected
puts "STA10 POWER: protect [llength $protected] cells; recover 20 percent paths"
report_design_area
repair_timing -recover_power 20 -setup_margin 1.0 -hold_margin 0.10 -verbose
report_design_area
unset_dont_touch $protected
puts "STA10 POWER: recovery complete; continue standard setup/hold repair"
