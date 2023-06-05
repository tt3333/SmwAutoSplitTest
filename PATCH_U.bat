echo f | xcopy /y "smw_U.smc" "AutoSplitTest_U.smc"
asar --symbols=wla -DVER_U AutoSplitTest.asm AutoSplitTest_U.smc

pause
