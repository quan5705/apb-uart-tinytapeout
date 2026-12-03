# Kiem tra ket noi truoc khi sua driver; dung neu netlist da doi.
set block [ord::get_db_block]
set checkinst [$block findInst _0713_]
if {$checkinst eq "NULL" || [[$checkinst getMaster] getName] ne "sky130_fd_sc_hd__nor4b_4"} {error "STA12 driver mismatch"}
foreach {name port net} {_0810_ Y _0359_ _0706_ Y _0278_ _0877_ Y _0397_ fanout61 X net61 _0713_ Y _0285_} {
 set inst [$block findInst $name]
 if {$inst eq "NULL"} {error "STA12 missing instance $name"}
 if {[[[$inst findITerm $port] getNet] getName] ne $net} {error "STA12 connectivity mismatch $name"}
}
# Tang drive NOR, giu nguyen ham logic va cac ket noi.
foreach name {_0810_ _0706_} {
 set inst [$block findInst $name]
 set old [[$inst getMaster] getName]
 if {$old ni {sky130_fd_sc_hd__nor2_1 sky130_fd_sc_hd__nor2_2}} {error "STA12 unexpected cell $name $old"}
 set master [[ord::get_db] findMaster sky130_fd_sc_hd__nor2_4]
 if {![$inst swapMaster $master]} {error "STA12 resize failed"}
 puts "STA12 REPAIR: $name $old -> nor2_4"
}
# Them buffer sau driver de giam tai; giu nguyen delay cell fanout61.
foreach {name port} {_0877_ Y fanout61 X _0713_ Y} {
 set inst [$block findInst $name]
 set term [$inst findITerm $port]
 set net [$term getNet]
 set bufname sta11_buf${name}
 set buf [odb::dbInst_create $block [[ord::get_db] findMaster sky130_fd_sc_hd__buf_4] $bufname]
 set local [odb::dbNet_create $block ${bufname}_input]
 $term disconnect
 $term connect $local
 [$buf findITerm A] connect $local
 [$buf findITerm X] connect $net
 lassign [$inst getLocation] x y
 $buf setLocation $x $y
 $buf setPlacementStatus PLACED
 puts "STA12 REPAIR: insert $bufname after $name on [$net getName]"
}
source $::env(SCRIPTS_DIR)/openroad/common/dpl.tcl
