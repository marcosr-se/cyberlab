cat > /home/student/samples/boat.yar <<'T'
rule PaperBoat
{
    strings:
        $name   = "PaperBoat loader"
        $folder = "/home/shared/.fonts/"
        $path   = "/orders"
    condition:
        2 of them
}
T
chown student:student /home/student/samples/boat.yar
