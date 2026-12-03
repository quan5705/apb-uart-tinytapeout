# Target lay tu bao cao sau route cua chinh sta_08 luot 1.
set block [ord::get_db_block]
set inst [$block findInst _0677_]
if {$inst eq "NULL" || [[$inst getMaster] getName] ne "sky130_fd_sc_hd__nor2_2"} {error "STA08 target mismatch"}
if {[[[$inst findITerm A] getNet] getName] ne {bridge.paddr\[3\]}} {error "STA08 connectivity mismatch A"}
if {[[[$inst findITerm B] getNet] getName] ne "_0276_"} {error "STA08 connectivity mismatch B"}
if {[[[$inst findITerm Y] getNet] getName] ne "_0277_"} {error "STA08 connectivity mismatch Y"}
set master [[ord::get_db] findMaster sky130_fd_sc_hd__nor2_4]
if {$master eq "NULL" || ![$inst swapMaster $master]} {error "STA08 target resize failed"}
puts "STA08 TARGET: _0677_ nor2_2 -> nor2_4; new-run connectivity verified"
source $::env(SCRIPTS_DIR)/openroad/common/dpl.tcl
