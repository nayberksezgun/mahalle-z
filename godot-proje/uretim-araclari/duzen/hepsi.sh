cd /home/claude/mahalle-z/godot-proje; G=/home/claude/godotbin/Godot_v4.8-stable_linux.x86_64
for b in ${@:-inis sessiz_vadi kurtbeli korkuteli panematikos fabrika hapishane burgaz belediye yesilkoy kurt_deresi sisli_koru sarikaya degirmendere sarnic camlibel karanlik_koru yaban_tepe}; do
cp /tmp/render.gd kodlar/_tmp_render.gd; HOME=/tmp/thome timeout 150 xvfb-run -a -s "-screen 0 430x844x24" $G --path . --rendering-driver opengl3 -s res://kodlar/_tmp_render.gd -- $b 2>&1 | grep -E "RENDER|SCRIPT|Parse" -A2 | head -4; rm -f kodlar/_tmp_render.gd*; done; echo HEPSI
