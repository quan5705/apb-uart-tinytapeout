from pathlib import Path
import librelane

# Chen script sua clock sau CTS, sua slew sau repair GRT, truoc route cuoi.
scripts = Path(librelane.__file__).parent / 'scripts/openroad'
for filename, marker, hook in [
    ('rsz_timing_postgrt.tcl', '# (Re-)GRT and Estimate Parasitics', 'target.tcl'),
    ('cts.tcl', 'set_propagated_clock [all_clocks]', 'clock.tcl'),
    ('repair_design_postgrt.tcl', '# Re-DPL and GRT', 'slew.tcl'),
]:
    p = scripts / filename
    s = p.read_text()
    assert s.count(marker) == 1, (p, marker)
    p.chmod(0o644)
    p.write_text(s.replace(marker, 'source /opt/sta06/' + hook + '\n' + marker))
    print('STA06 patched', p)
