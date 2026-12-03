from pathlib import Path
import librelane
scripts=Path(librelane.__file__).parent/'scripts/openroad'
for filename,marker,hook in [('rsz_timing_postgrt.tcl','# (Re-)GRT and Estimate Parasitics','target.tcl'),('cts.tcl','set_propagated_clock [all_clocks]','clock.tcl'),('repair_design_postgrt.tcl','# Re-DPL and GRT','slew.tcl')]:
 p=scripts/filename;s=p.read_text();assert s.count(marker)==1;p.chmod(0o644);p.write_text(s.replace(marker,'source /opt/sta08/'+hook+'\n'+marker))

p=scripts/"rsz_timing_postgrt.tcl"
s=p.read_text();assert s.count("# Resize")==1
p.write_text(s.replace("# Resize", "source /opt/sta08/power.tcl\n# Resize"))
