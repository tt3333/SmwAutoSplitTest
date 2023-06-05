echo f | xcopy /y "smw_J.smc" "AutoSplitTest_J.smc"
asar --symbols=wla -DVER_J AutoSplitTest.asm AutoSplitTest_J.smc

pause
