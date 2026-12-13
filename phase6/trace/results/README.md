# Captured Oracle Trace and TKPROF outputs

The `.trc` files are raw server trace from the named Phase VI SQL*Plus sessions. TKPROF formatted each file with `sys=no sort=exeela,fchela`; one embedded NUL byte was removed from the cutting-workflow text output so it remains readable as plain text. The report sums statement-level Parse, Execute, and Fetch calls and resource values across each transaction. Small fixture data and hundredth-second rounding limit performance conclusions.
