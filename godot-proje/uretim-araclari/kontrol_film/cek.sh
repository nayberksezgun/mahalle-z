# cek.sh ss "t1,t2.." | film
P=/home/claude/mahalle-z/godot-proje; cd $P
cp /tmp/kn/film.gd kodlar/_film_kn.gd; cp /tmp/kn/kontrol.glb varliklar/_film_kontrol.glb; cp /tmp/hl/heli_6.glb varliklar/_film_enkaz.glb
printf '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://kodlar/_film_kn.gd" id="1"]\n[node name="F" type="CanvasLayer"]\nscript = ExtResource("1")\n' > sahneler/_film_kn.tscn
W=${W:-720};H=${H:-1280}
printf "[editor]\nmovie_writer/video_quality=0.96\nmovie_writer/mjpeg_quality=0.96\n[display]\nwindow/size/viewport_width=$W\nwindow/size/viewport_height=$H\nwindow/size/window_width_override=$W\nwindow/size/window_height_override=$H\nwindow/stretch/mode=\"disabled\"\n" > override.cfg
G=/home/claude/godotbin/Godot_v4.8-stable_linux.x86_64; export HOME=/tmp/kn/home; mkdir -p $HOME
timeout 300 $G --headless --path . --import > /tmp/kn/imp.log 2>&1
if [ "$1" = ss ]; then rm -f /tmp/kn/k_*.png; KN_T=$2 timeout 280 xvfb-run -a -s "-screen 0 1400x2000x24" $G --path . --rendering-driver opengl3 --resolution ${W}x$H res://sahneler/_film_kn.tscn > /tmp/kn/ss.log 2>&1
else timeout ${T:-5000} xvfb-run -a -s "-screen 0 1400x2000x24" $G --path . --rendering-driver opengl3 --resolution ${W}x$H --fixed-fps 30 --write-movie /tmp/kn/film.avi res://sahneler/_film_kn.tscn > /tmp/kn/film.log 2>&1; fi
grep -hE "SCRIPT|ERROR|Model yok" -A2 /tmp/kn/${1}.log | head -${L:-16}
rm -f kodlar/_film_kn.gd* varliklar/_film_* sahneler/_film_kn.tscn override.cfg; rm -rf .godot/imported/_film_*
