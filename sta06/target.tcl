# Doi cell chi khi ca loai cell va ket noi deu khop ket qua sta_05.
set block [ord::get_db_block]
foreach spec {
 {fanout28 sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 {A core.rx_sync X net28}}
 {_0770_ sky130_fd_sc_hd__nor2_2 sky130_fd_sc_hd__nor2_4 {A _0333_ B _0334_ Y _0335_}}
 {fanout64 sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 {A net65 X net64}}
} {
 lassign $spec name old new connections
 set inst [$block findInst $name]
 if {$inst eq "NULL"} {puts "STA07 SKIP: missing $name"; continue}
 if {[[$inst getMaster] getName] ne $old} {puts "STA07 SKIP: $name is [[$inst getMaster] getName], expected $old"; continue}
 set matched 1
 foreach {pin expected} $connections {
  set term [$inst findITerm $pin]
  if {$term eq "NULL" || [$term getNet] eq "NULL"} {set matched 0; break}
  if {[[$term getNet] getName] ne $expected} {set matched 0; break}
 }
 if {!$matched} {puts "STA07 SKIP: $name connectivity changed"; continue}
 set master [[ord::get_db] findMaster $new]
 if {$master eq "NULL" || ![$inst swapMaster $master]} {error "STA06 swap failed: $name"}
 puts "STA06 TARGET: $name $old -> $new; connections verified"
}
source $::env(SCRIPTS_DIR)/openroad/common/dpl.tcl
