# Chia cac tai clock thanh nhom toi da 8 chan; giam fanout cua driver goc.
set block [ord::get_db_block]
set master [[ord::get_db] findMaster sky130_fd_sc_hd__clkbuf_8]
if {$master eq "NULL"} {error "STA06: missing clock buffer"}
set changed 0
foreach net [$block getNets] {
    if {[$net getSigType] ne "CLOCK"} {continue}
    set loads {}
    set driver "NULL"
    foreach pin [$net getITerms] {
        if {[$pin getIoType] eq "INPUT"} {lappend loads $pin}
        if {[$pin getIoType] eq "OUTPUT"} {set driver $pin}
    }
    if {[llength $loads] <= 10 || $driver eq "NULL"} {continue}
    # Sap theo toa do X de cac tai gan nhau nam trong cung nhanh.
    set ordered {}
    foreach pin $loads {lappend ordered [list [lindex [[$pin getInst] getLocation] 0] $pin]}
    set ordered [lsort -integer -index 0 $ordered]
    for {set i 0} {$i < [llength $ordered]} {incr i 8} {
        set name sta06_clk_${changed}
        set inst [odb::dbInst_create $block $master $name]
        set branch [odb::dbNet_create $block ${name}_net]
        $branch setSigType CLOCK
        set x 0
        set y 0
        set n 0
        foreach item [lrange $ordered $i [expr {$i+7}]] {
            set pin [lindex $item 1]
            lassign [[$pin getInst] getLocation] px py
            incr x $px
            incr y $py
            incr n
            $pin disconnect
            $pin connect $branch
        }
        $inst setLocation [expr {$x/$n}] [expr {$y/$n}]
        $inst setPlacementStatus PLACED
        [$inst findITerm A] connect $net
        [$inst findITerm X] connect $branch
        puts "STA06 CLOCK: [$net getName] -> $name -> $n loads"
        incr changed
    }
}
puts "STA06 CLOCK: inserted $changed branch buffers"
