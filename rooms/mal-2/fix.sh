cat > /home/student/document/lure.yar <<'T'
rule Lure
{
    strings:
        $start1 = "AutoOpen" nocase
        $start2 = "Document_Open" nocase
        $start3 = "AutoClose" nocase
        $start4 = "Document_Close" nocase
        $run = "Shell" nocase
        $hide = "StrReverse" nocase
    condition:
        any of ($start*) and $run and $hide
}
T
