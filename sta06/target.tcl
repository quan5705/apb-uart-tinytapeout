# Doi cell chi khi ca loai cell va ket noi deu khop ket qua sta_05.
set block [ord::get_db_block]
foreach spec {
 {fanout28 sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 {A core.rx_sync X net28}}
 {_0770_ sky130_fd_sc_hd__nor2_2 sky130_fd_sc_hd__nor2_4 {A _0333_ B _0334_ Y _0335_}}
 {fanout64 sky130_fd_sc_hd__clkbuf_1 sky130_fd_sc_hd__clkbuf_2 {A net65 X net64}}
} {
 lassign $spec name old new connections
 set inst [$block findInst $name]
 if {$inst eq "NULL"} {error "STA06 target missing: $name"}
 if {[[$inst getMaster] getName] ne $old} {error "STA06 cell mismatch: $name"}
 foreach {pin expected} $connections {
  set term [$inst findITerm $pin]
  if {$term eq "NULL" || [$term getNet] eq "NULL"} {error "STA06 disconnected: $name/$pin"}
  if {[string trimleft [[$term getNet] getName] {\}] ne $expected} {error "STA06 net mismatch: $name/$pin"}
 }
 set master [[ord::get_db] findMaster $new]
 if {$master eq "NULL" || ![$inst swapMaster $master]} {error "STA06 swap failed: $name"}
 puts "STA06 TARGET: $name $old -> $new; connections verified"
}
source $::env(SCRIPTS_DIR)/openroad/common/dpl.tcl
source $::env(SCRIPTS_DIR)/openroad/common/grt.tcl
estimate_parasitics -global_routing
