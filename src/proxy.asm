; tools/gen_proxy.py Ç≈ê∂ê¨
EXTERN pf_tbl:QWORD
.code
p_CloseDriver PROC
    jmp QWORD PTR [pf_tbl + 0]
p_CloseDriver ENDP
p_DefDriverProc PROC
    jmp QWORD PTR [pf_tbl + 8]
p_DefDriverProc ENDP
p_DriverCallback PROC
    jmp QWORD PTR [pf_tbl + 16]
p_DriverCallback ENDP
p_DrvGetModuleHandle PROC
    jmp QWORD PTR [pf_tbl + 24]
p_DrvGetModuleHandle ENDP
p_GetDriverModuleHandle PROC
    jmp QWORD PTR [pf_tbl + 32]
p_GetDriverModuleHandle ENDP
p_OpenDriver PROC
    jmp QWORD PTR [pf_tbl + 40]
p_OpenDriver ENDP
p_PlaySound PROC
    jmp QWORD PTR [pf_tbl + 48]
p_PlaySound ENDP
p_PlaySoundA PROC
    jmp QWORD PTR [pf_tbl + 56]
p_PlaySoundA ENDP
p_PlaySoundW PROC
    jmp QWORD PTR [pf_tbl + 64]
p_PlaySoundW ENDP
p_SendDriverMessage PROC
    jmp QWORD PTR [pf_tbl + 72]
p_SendDriverMessage ENDP
p_WOWAppExit PROC
    jmp QWORD PTR [pf_tbl + 80]
p_WOWAppExit ENDP
p_auxGetDevCapsA PROC
    jmp QWORD PTR [pf_tbl + 88]
p_auxGetDevCapsA ENDP
p_auxGetDevCapsW PROC
    jmp QWORD PTR [pf_tbl + 96]
p_auxGetDevCapsW ENDP
p_auxGetNumDevs PROC
    jmp QWORD PTR [pf_tbl + 104]
p_auxGetNumDevs ENDP
p_auxGetVolume PROC
    jmp QWORD PTR [pf_tbl + 112]
p_auxGetVolume ENDP
p_auxOutMessage PROC
    jmp QWORD PTR [pf_tbl + 120]
p_auxOutMessage ENDP
p_auxSetVolume PROC
    jmp QWORD PTR [pf_tbl + 128]
p_auxSetVolume ENDP
p_joyConfigChanged PROC
    jmp QWORD PTR [pf_tbl + 136]
p_joyConfigChanged ENDP
p_joyGetDevCapsA PROC
    jmp QWORD PTR [pf_tbl + 144]
p_joyGetDevCapsA ENDP
p_joyGetDevCapsW PROC
    jmp QWORD PTR [pf_tbl + 152]
p_joyGetDevCapsW ENDP
p_joyGetNumDevs PROC
    jmp QWORD PTR [pf_tbl + 160]
p_joyGetNumDevs ENDP
p_joyGetPos PROC
    jmp QWORD PTR [pf_tbl + 168]
p_joyGetPos ENDP
p_joyGetPosEx PROC
    jmp QWORD PTR [pf_tbl + 176]
p_joyGetPosEx ENDP
p_joyGetThreshold PROC
    jmp QWORD PTR [pf_tbl + 184]
p_joyGetThreshold ENDP
p_joyReleaseCapture PROC
    jmp QWORD PTR [pf_tbl + 192]
p_joyReleaseCapture ENDP
p_joySetCapture PROC
    jmp QWORD PTR [pf_tbl + 200]
p_joySetCapture ENDP
p_joySetThreshold PROC
    jmp QWORD PTR [pf_tbl + 208]
p_joySetThreshold ENDP
p_mciDriverNotify PROC
    jmp QWORD PTR [pf_tbl + 216]
p_mciDriverNotify ENDP
p_mciDriverYield PROC
    jmp QWORD PTR [pf_tbl + 224]
p_mciDriverYield ENDP
p_mciExecute PROC
    jmp QWORD PTR [pf_tbl + 232]
p_mciExecute ENDP
p_mciFreeCommandResource PROC
    jmp QWORD PTR [pf_tbl + 240]
p_mciFreeCommandResource ENDP
p_mciGetCreatorTask PROC
    jmp QWORD PTR [pf_tbl + 248]
p_mciGetCreatorTask ENDP
p_mciGetDeviceIDA PROC
    jmp QWORD PTR [pf_tbl + 256]
p_mciGetDeviceIDA ENDP
p_mciGetDeviceIDFromElementIDA PROC
    jmp QWORD PTR [pf_tbl + 264]
p_mciGetDeviceIDFromElementIDA ENDP
p_mciGetDeviceIDFromElementIDW PROC
    jmp QWORD PTR [pf_tbl + 272]
p_mciGetDeviceIDFromElementIDW ENDP
p_mciGetDeviceIDW PROC
    jmp QWORD PTR [pf_tbl + 280]
p_mciGetDeviceIDW ENDP
p_mciGetDriverData PROC
    jmp QWORD PTR [pf_tbl + 288]
p_mciGetDriverData ENDP
p_mciGetErrorStringA PROC
    jmp QWORD PTR [pf_tbl + 296]
p_mciGetErrorStringA ENDP
p_mciGetErrorStringW PROC
    jmp QWORD PTR [pf_tbl + 304]
p_mciGetErrorStringW ENDP
p_mciGetYieldProc PROC
    jmp QWORD PTR [pf_tbl + 312]
p_mciGetYieldProc ENDP
p_mciLoadCommandResource PROC
    jmp QWORD PTR [pf_tbl + 320]
p_mciLoadCommandResource ENDP
p_mciSendCommandA PROC
    jmp QWORD PTR [pf_tbl + 328]
p_mciSendCommandA ENDP
p_mciSendCommandW PROC
    jmp QWORD PTR [pf_tbl + 336]
p_mciSendCommandW ENDP
p_mciSendStringA PROC
    jmp QWORD PTR [pf_tbl + 344]
p_mciSendStringA ENDP
p_mciSendStringW PROC
    jmp QWORD PTR [pf_tbl + 352]
p_mciSendStringW ENDP
p_mciSetDriverData PROC
    jmp QWORD PTR [pf_tbl + 360]
p_mciSetDriverData ENDP
p_mciSetYieldProc PROC
    jmp QWORD PTR [pf_tbl + 368]
p_mciSetYieldProc ENDP
p_midiConnect PROC
    jmp QWORD PTR [pf_tbl + 376]
p_midiConnect ENDP
p_midiDisconnect PROC
    jmp QWORD PTR [pf_tbl + 384]
p_midiDisconnect ENDP
p_midiInAddBuffer PROC
    jmp QWORD PTR [pf_tbl + 392]
p_midiInAddBuffer ENDP
p_midiInClose PROC
    jmp QWORD PTR [pf_tbl + 400]
p_midiInClose ENDP
p_midiInGetDevCapsA PROC
    jmp QWORD PTR [pf_tbl + 408]
p_midiInGetDevCapsA ENDP
p_midiInGetDevCapsW PROC
    jmp QWORD PTR [pf_tbl + 416]
p_midiInGetDevCapsW ENDP
p_midiInGetErrorTextA PROC
    jmp QWORD PTR [pf_tbl + 424]
p_midiInGetErrorTextA ENDP
p_midiInGetErrorTextW PROC
    jmp QWORD PTR [pf_tbl + 432]
p_midiInGetErrorTextW ENDP
p_midiInGetID PROC
    jmp QWORD PTR [pf_tbl + 440]
p_midiInGetID ENDP
p_midiInGetNumDevs PROC
    jmp QWORD PTR [pf_tbl + 448]
p_midiInGetNumDevs ENDP
p_midiInMessage PROC
    jmp QWORD PTR [pf_tbl + 456]
p_midiInMessage ENDP
p_midiInOpen PROC
    jmp QWORD PTR [pf_tbl + 464]
p_midiInOpen ENDP
p_midiInPrepareHeader PROC
    jmp QWORD PTR [pf_tbl + 472]
p_midiInPrepareHeader ENDP
p_midiInReset PROC
    jmp QWORD PTR [pf_tbl + 480]
p_midiInReset ENDP
p_midiInStart PROC
    jmp QWORD PTR [pf_tbl + 488]
p_midiInStart ENDP
p_midiInStop PROC
    jmp QWORD PTR [pf_tbl + 496]
p_midiInStop ENDP
p_midiInUnprepareHeader PROC
    jmp QWORD PTR [pf_tbl + 504]
p_midiInUnprepareHeader ENDP
p_midiOutCacheDrumPatches PROC
    jmp QWORD PTR [pf_tbl + 512]
p_midiOutCacheDrumPatches ENDP
p_midiOutCachePatches PROC
    jmp QWORD PTR [pf_tbl + 520]
p_midiOutCachePatches ENDP
p_midiOutClose PROC
    jmp QWORD PTR [pf_tbl + 528]
p_midiOutClose ENDP
p_midiOutGetDevCapsA PROC
    jmp QWORD PTR [pf_tbl + 536]
p_midiOutGetDevCapsA ENDP
p_midiOutGetDevCapsW PROC
    jmp QWORD PTR [pf_tbl + 544]
p_midiOutGetDevCapsW ENDP
p_midiOutGetErrorTextA PROC
    jmp QWORD PTR [pf_tbl + 552]
p_midiOutGetErrorTextA ENDP
p_midiOutGetErrorTextW PROC
    jmp QWORD PTR [pf_tbl + 560]
p_midiOutGetErrorTextW ENDP
p_midiOutGetID PROC
    jmp QWORD PTR [pf_tbl + 568]
p_midiOutGetID ENDP
p_midiOutGetNumDevs PROC
    jmp QWORD PTR [pf_tbl + 576]
p_midiOutGetNumDevs ENDP
p_midiOutGetVolume PROC
    jmp QWORD PTR [pf_tbl + 584]
p_midiOutGetVolume ENDP
p_midiOutLongMsg PROC
    jmp QWORD PTR [pf_tbl + 592]
p_midiOutLongMsg ENDP
p_midiOutMessage PROC
    jmp QWORD PTR [pf_tbl + 600]
p_midiOutMessage ENDP
p_midiOutOpen PROC
    jmp QWORD PTR [pf_tbl + 608]
p_midiOutOpen ENDP
p_midiOutPrepareHeader PROC
    jmp QWORD PTR [pf_tbl + 616]
p_midiOutPrepareHeader ENDP
p_midiOutReset PROC
    jmp QWORD PTR [pf_tbl + 624]
p_midiOutReset ENDP
p_midiOutSetVolume PROC
    jmp QWORD PTR [pf_tbl + 632]
p_midiOutSetVolume ENDP
p_midiOutShortMsg PROC
    jmp QWORD PTR [pf_tbl + 640]
p_midiOutShortMsg ENDP
p_midiOutUnprepareHeader PROC
    jmp QWORD PTR [pf_tbl + 648]
p_midiOutUnprepareHeader ENDP
p_midiStreamClose PROC
    jmp QWORD PTR [pf_tbl + 656]
p_midiStreamClose ENDP
p_midiStreamOpen PROC
    jmp QWORD PTR [pf_tbl + 664]
p_midiStreamOpen ENDP
p_midiStreamOut PROC
    jmp QWORD PTR [pf_tbl + 672]
p_midiStreamOut ENDP
p_midiStreamPause PROC
    jmp QWORD PTR [pf_tbl + 680]
p_midiStreamPause ENDP
p_midiStreamPosition PROC
    jmp QWORD PTR [pf_tbl + 688]
p_midiStreamPosition ENDP
p_midiStreamProperty PROC
    jmp QWORD PTR [pf_tbl + 696]
p_midiStreamProperty ENDP
p_midiStreamRestart PROC
    jmp QWORD PTR [pf_tbl + 704]
p_midiStreamRestart ENDP
p_midiStreamStop PROC
    jmp QWORD PTR [pf_tbl + 712]
p_midiStreamStop ENDP
p_mixerClose PROC
    jmp QWORD PTR [pf_tbl + 720]
p_mixerClose ENDP
p_mixerGetControlDetailsA PROC
    jmp QWORD PTR [pf_tbl + 728]
p_mixerGetControlDetailsA ENDP
p_mixerGetControlDetailsW PROC
    jmp QWORD PTR [pf_tbl + 736]
p_mixerGetControlDetailsW ENDP
p_mixerGetDevCapsA PROC
    jmp QWORD PTR [pf_tbl + 744]
p_mixerGetDevCapsA ENDP
p_mixerGetDevCapsW PROC
    jmp QWORD PTR [pf_tbl + 752]
p_mixerGetDevCapsW ENDP
p_mixerGetID PROC
    jmp QWORD PTR [pf_tbl + 760]
p_mixerGetID ENDP
p_mixerGetLineControlsA PROC
    jmp QWORD PTR [pf_tbl + 768]
p_mixerGetLineControlsA ENDP
p_mixerGetLineControlsW PROC
    jmp QWORD PTR [pf_tbl + 776]
p_mixerGetLineControlsW ENDP
p_mixerGetLineInfoA PROC
    jmp QWORD PTR [pf_tbl + 784]
p_mixerGetLineInfoA ENDP
p_mixerGetLineInfoW PROC
    jmp QWORD PTR [pf_tbl + 792]
p_mixerGetLineInfoW ENDP
p_mixerGetNumDevs PROC
    jmp QWORD PTR [pf_tbl + 800]
p_mixerGetNumDevs ENDP
p_mixerMessage PROC
    jmp QWORD PTR [pf_tbl + 808]
p_mixerMessage ENDP
p_mixerOpen PROC
    jmp QWORD PTR [pf_tbl + 816]
p_mixerOpen ENDP
p_mixerSetControlDetails PROC
    jmp QWORD PTR [pf_tbl + 824]
p_mixerSetControlDetails ENDP
p_mmDrvInstall PROC
    jmp QWORD PTR [pf_tbl + 832]
p_mmDrvInstall ENDP
p_mmGetCurrentTask PROC
    jmp QWORD PTR [pf_tbl + 840]
p_mmGetCurrentTask ENDP
p_mmTaskBlock PROC
    jmp QWORD PTR [pf_tbl + 848]
p_mmTaskBlock ENDP
p_mmTaskCreate PROC
    jmp QWORD PTR [pf_tbl + 856]
p_mmTaskCreate ENDP
p_mmTaskSignal PROC
    jmp QWORD PTR [pf_tbl + 864]
p_mmTaskSignal ENDP
p_mmTaskYield PROC
    jmp QWORD PTR [pf_tbl + 872]
p_mmTaskYield ENDP
p_mmioAdvance PROC
    jmp QWORD PTR [pf_tbl + 880]
p_mmioAdvance ENDP
p_mmioAscend PROC
    jmp QWORD PTR [pf_tbl + 888]
p_mmioAscend ENDP
p_mmioClose PROC
    jmp QWORD PTR [pf_tbl + 896]
p_mmioClose ENDP
p_mmioCreateChunk PROC
    jmp QWORD PTR [pf_tbl + 904]
p_mmioCreateChunk ENDP
p_mmioDescend PROC
    jmp QWORD PTR [pf_tbl + 912]
p_mmioDescend ENDP
p_mmioFlush PROC
    jmp QWORD PTR [pf_tbl + 920]
p_mmioFlush ENDP
p_mmioGetInfo PROC
    jmp QWORD PTR [pf_tbl + 928]
p_mmioGetInfo ENDP
p_mmioInstallIOProcA PROC
    jmp QWORD PTR [pf_tbl + 936]
p_mmioInstallIOProcA ENDP
p_mmioInstallIOProcW PROC
    jmp QWORD PTR [pf_tbl + 944]
p_mmioInstallIOProcW ENDP
p_mmioOpenA PROC
    jmp QWORD PTR [pf_tbl + 952]
p_mmioOpenA ENDP
p_mmioOpenW PROC
    jmp QWORD PTR [pf_tbl + 960]
p_mmioOpenW ENDP
p_mmioRead PROC
    jmp QWORD PTR [pf_tbl + 968]
p_mmioRead ENDP
p_mmioRenameA PROC
    jmp QWORD PTR [pf_tbl + 976]
p_mmioRenameA ENDP
p_mmioRenameW PROC
    jmp QWORD PTR [pf_tbl + 984]
p_mmioRenameW ENDP
p_mmioSeek PROC
    jmp QWORD PTR [pf_tbl + 992]
p_mmioSeek ENDP
p_mmioSendMessage PROC
    jmp QWORD PTR [pf_tbl + 1000]
p_mmioSendMessage ENDP
p_mmioSetBuffer PROC
    jmp QWORD PTR [pf_tbl + 1008]
p_mmioSetBuffer ENDP
p_mmioSetInfo PROC
    jmp QWORD PTR [pf_tbl + 1016]
p_mmioSetInfo ENDP
p_mmioStringToFOURCCA PROC
    jmp QWORD PTR [pf_tbl + 1024]
p_mmioStringToFOURCCA ENDP
p_mmioStringToFOURCCW PROC
    jmp QWORD PTR [pf_tbl + 1032]
p_mmioStringToFOURCCW ENDP
p_mmioWrite PROC
    jmp QWORD PTR [pf_tbl + 1040]
p_mmioWrite ENDP
p_mmsystemGetVersion PROC
    jmp QWORD PTR [pf_tbl + 1048]
p_mmsystemGetVersion ENDP
p_sndPlaySoundA PROC
    jmp QWORD PTR [pf_tbl + 1056]
p_sndPlaySoundA ENDP
p_sndPlaySoundW PROC
    jmp QWORD PTR [pf_tbl + 1064]
p_sndPlaySoundW ENDP
p_timeGetDevCaps PROC
    jmp QWORD PTR [pf_tbl + 1088]
p_timeGetDevCaps ENDP
p_timeGetSystemTime PROC
    jmp QWORD PTR [pf_tbl + 1096]
p_timeGetSystemTime ENDP
p_timeKillEvent PROC
    jmp QWORD PTR [pf_tbl + 1112]
p_timeKillEvent ENDP
p_timeSetEvent PROC
    jmp QWORD PTR [pf_tbl + 1120]
p_timeSetEvent ENDP
p_waveInAddBuffer PROC
    jmp QWORD PTR [pf_tbl + 1128]
p_waveInAddBuffer ENDP
p_waveInClose PROC
    jmp QWORD PTR [pf_tbl + 1136]
p_waveInClose ENDP
p_waveInGetDevCapsA PROC
    jmp QWORD PTR [pf_tbl + 1144]
p_waveInGetDevCapsA ENDP
p_waveInGetDevCapsW PROC
    jmp QWORD PTR [pf_tbl + 1152]
p_waveInGetDevCapsW ENDP
p_waveInGetErrorTextA PROC
    jmp QWORD PTR [pf_tbl + 1160]
p_waveInGetErrorTextA ENDP
p_waveInGetErrorTextW PROC
    jmp QWORD PTR [pf_tbl + 1168]
p_waveInGetErrorTextW ENDP
p_waveInGetID PROC
    jmp QWORD PTR [pf_tbl + 1176]
p_waveInGetID ENDP
p_waveInGetNumDevs PROC
    jmp QWORD PTR [pf_tbl + 1184]
p_waveInGetNumDevs ENDP
p_waveInGetPosition PROC
    jmp QWORD PTR [pf_tbl + 1192]
p_waveInGetPosition ENDP
p_waveInMessage PROC
    jmp QWORD PTR [pf_tbl + 1200]
p_waveInMessage ENDP
p_waveInOpen PROC
    jmp QWORD PTR [pf_tbl + 1208]
p_waveInOpen ENDP
p_waveInPrepareHeader PROC
    jmp QWORD PTR [pf_tbl + 1216]
p_waveInPrepareHeader ENDP
p_waveInReset PROC
    jmp QWORD PTR [pf_tbl + 1224]
p_waveInReset ENDP
p_waveInStart PROC
    jmp QWORD PTR [pf_tbl + 1232]
p_waveInStart ENDP
p_waveInStop PROC
    jmp QWORD PTR [pf_tbl + 1240]
p_waveInStop ENDP
p_waveInUnprepareHeader PROC
    jmp QWORD PTR [pf_tbl + 1248]
p_waveInUnprepareHeader ENDP
p_waveOutBreakLoop PROC
    jmp QWORD PTR [pf_tbl + 1256]
p_waveOutBreakLoop ENDP
p_waveOutClose PROC
    jmp QWORD PTR [pf_tbl + 1264]
p_waveOutClose ENDP
p_waveOutGetDevCapsA PROC
    jmp QWORD PTR [pf_tbl + 1272]
p_waveOutGetDevCapsA ENDP
p_waveOutGetDevCapsW PROC
    jmp QWORD PTR [pf_tbl + 1280]
p_waveOutGetDevCapsW ENDP
p_waveOutGetErrorTextA PROC
    jmp QWORD PTR [pf_tbl + 1288]
p_waveOutGetErrorTextA ENDP
p_waveOutGetErrorTextW PROC
    jmp QWORD PTR [pf_tbl + 1296]
p_waveOutGetErrorTextW ENDP
p_waveOutGetID PROC
    jmp QWORD PTR [pf_tbl + 1304]
p_waveOutGetID ENDP
p_waveOutGetNumDevs PROC
    jmp QWORD PTR [pf_tbl + 1312]
p_waveOutGetNumDevs ENDP
p_waveOutGetPitch PROC
    jmp QWORD PTR [pf_tbl + 1320]
p_waveOutGetPitch ENDP
p_waveOutGetPlaybackRate PROC
    jmp QWORD PTR [pf_tbl + 1328]
p_waveOutGetPlaybackRate ENDP
p_waveOutGetPosition PROC
    jmp QWORD PTR [pf_tbl + 1336]
p_waveOutGetPosition ENDP
p_waveOutGetVolume PROC
    jmp QWORD PTR [pf_tbl + 1344]
p_waveOutGetVolume ENDP
p_waveOutMessage PROC
    jmp QWORD PTR [pf_tbl + 1352]
p_waveOutMessage ENDP
p_waveOutOpen PROC
    jmp QWORD PTR [pf_tbl + 1360]
p_waveOutOpen ENDP
p_waveOutPause PROC
    jmp QWORD PTR [pf_tbl + 1368]
p_waveOutPause ENDP
p_waveOutPrepareHeader PROC
    jmp QWORD PTR [pf_tbl + 1376]
p_waveOutPrepareHeader ENDP
p_waveOutReset PROC
    jmp QWORD PTR [pf_tbl + 1384]
p_waveOutReset ENDP
p_waveOutRestart PROC
    jmp QWORD PTR [pf_tbl + 1392]
p_waveOutRestart ENDP
p_waveOutSetPitch PROC
    jmp QWORD PTR [pf_tbl + 1400]
p_waveOutSetPitch ENDP
p_waveOutSetPlaybackRate PROC
    jmp QWORD PTR [pf_tbl + 1408]
p_waveOutSetPlaybackRate ENDP
p_waveOutSetVolume PROC
    jmp QWORD PTR [pf_tbl + 1416]
p_waveOutSetVolume ENDP
p_waveOutUnprepareHeader PROC
    jmp QWORD PTR [pf_tbl + 1424]
p_waveOutUnprepareHeader ENDP
p_waveOutWrite PROC
    jmp QWORD PTR [pf_tbl + 1432]
p_waveOutWrite ENDP
p_ord2 PROC
    jmp QWORD PTR [pf_tbl + 1440]
p_ord2 ENDP
END
