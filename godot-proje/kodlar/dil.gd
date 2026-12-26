extends Translation
## İngilizce: kodda ve veride Türkçe yazılmış her metni ekrana çıkarken çevirir (Label, Button… kendiliğinden sorar).
## Sözlük veri/en.gz ({türkçe: ingilizce}). Sayı ve ad eklenmiş metinler kalıptan, birleşik metinler parça parça çevrilir.
## Yeni metin eklenince: uretim-araclari/en_topla.py. Çevirisi olmayan Türkçe kalır.

var D := {}
var _kalip: Array = []      # [en uzun parça, RegEx, ingilizce parçalar]
var _son: Array = []        # " alındı" gibi sona eklenenler
var _bas: Array = []        # "Yan görev: " gibi başa gelenler
var _buyuk := {}
var _bellek := {}
var _sayi: RegEx
var _parantez: RegEx
var _sonsayi := RegEx.create_from_string("^(\\D{2,}?)([\\s:·×-]*[0-9]+(?:[/.][0-9]+)?)$")
var _etiket := RegEx.create_from_string("\\[/?[a-z]+(?:=[^\\]]*)?\\]")


func yukle() -> bool:
	var b := FileAccess.get_file_as_bytes("res://veri/en.gz")
	if b.is_empty():
		return false
	var j = JSON.parse_string(b.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP).get_string_from_utf8())
	if not j is Dictionary:
		return false
	D = j
	locale = "en"
	_sayi = RegEx.create_from_string("^([+×x✗♥]?\\s?[0-9][0-9.,/%]*\\s*)(\\D.*)$")
	_parantez = RegEx.create_from_string("^(.*?)(\\s*\\([0-9/ %]+\\))$")
	var bic := RegEx.create_from_string("%(?:%|\\.?[0-9]*[dsf])")
	for k: String in D:
		var e: String = D[k]
		if k.contains("%"):
			var ks := _parcala(bic, k)
			if not ks[1].is_empty():
				var en := ""
				var r := "^"
				for i in ks[0].size():
					if ks[0][i].length() > en.length():
						en = ks[0][i]
					r += _kac(ks[0][i])
					if i < ks[1].size():
						r += "(-?[0-9]+(?:[.,][0-9]+)?)" if not str(ks[1][i]).ends_with("s") else "([\\s\\S]*?)"
				if en.strip_edges().length() > 1:
					_kalip.append([en, RegEx.create_from_string(r + "$"), _parcala(bic, e)[0]])
				continue
		if k.begins_with(" ") and k.length() > 3:
			_son.append(k)
		if k.ends_with(" ") and k.length() > 3:
			_bas.append(k)
		if k.length() < 40:
			_buyuk[k.replace("i", "İ").replace("ı", "I").to_upper()] = e.to_upper()
	_kalip.sort_custom(func(a, b2): return a[0].length() > b2[0].length())
	return true


func _kac(s: String) -> String:
	var o := ""
	for c in s:
		o += ("\\" + c) if c in "\\^$.|?*+()[]{}" else c
	return o


## "%%" düz yüzde işaretidir
func _parcala(bic: RegEx, s: String) -> Array:
	var p: Array = [""]
	var t: Array = []
	var son := 0
	for m in bic.search_all(s):
		p[-1] += s.substr(son, m.get_start() - son)
		son = m.get_end()
		if m.get_string() == "%%":
			p[-1] += "%"
		else:
			t.append(m.get_string())
			p.append("")
	p[-1] += s.substr(son)
	return [p, t]


func _get_message(src: StringName, _baglam: StringName) -> StringName:
	return StringName(cevir(String(src)))


func cevir(s: String) -> String:
	if s.length() < 2:
		return s
	if _bellek.has(s):
		return _bellek[s]
	if _bellek.size() > 6000:
		_bellek.clear()
	var r := _bul(s, 0)
	_bellek[s] = r
	return r


func _bul(s: String, der: int) -> String:
	if D.has(s):
		return D[s]
	if der > 5 or s.length() < 2:
		return s
	if s.contains("[/"):      # renkli metin: yalnız etiketlerin arası
		var o2 := ""
		var son := 0
		for m in _etiket.search_all(s):
			o2 += _bul(s.substr(son, m.get_start() - son), der + 1) + m.get_string()
			son = m.get_end()
		return o2 + _bul(s.substr(son), der + 1)
	var k := s.strip_edges()
	if k != s and k != "":
		var i := s.find(k)
		return s.substr(0, i) + _bul(k, der + 1) + s.substr(i + k.length())
	for q in _kalip:
		if s.contains(q[0]):
			var m: RegExMatch = q[1].search(s)
			if m != null:
				var o: String = q[2][0]
				for i in range(1, q[2].size()):
					o += _bul(m.get_string(i), der + 1) + q[2][i]
				return o
	if _buyuk.has(s):
		return _buyuk[s]
	for a in ["\n", "  ·  ", " · ", " | "]:
		if s.contains(a):
			return a.join(Array(s.split(a)).map(func(x): return _bul(x, der + 1)))
	for q in _son:
		if s.ends_with(q):
			return _bul(s.left(-q.length()), der + 1) + D[q]
	for q in _bas:
		if s.begins_with(q):
			return D[q] + _bul(s.substr(q.length()), der + 1)
	var pr := _parantez.search(s)
	if pr != null:
		return _bul(pr.get_string(1), der + 1) + pr.get_string(2)
	var bh := s.left(1).to_upper() + s.substr(1)
	if bh != s and D.has(bh):
		var e: String = D[bh]
		return e.left(1).to_lower() + e.substr(1)
	var ss := _sonsayi.search(s)
	if ss != null:
		return _bul(ss.get_string(1), der + 1) + ss.get_string(2)
	var sm := _sayi.search(s)
	if sm != null:
		return sm.get_string(1) + _bul(sm.get_string(2), der + 1)
	for a in [": ", " × ", " ×", " ➜ ", ", ", ". ", "! ", "? ", "… "]:
		var i := s.find(a)
		while i > 0:
			var u: String = s.left(i + (1 if a[0] in ".!?…" else 0))
			var w := _bul(u, der + 6)
			var sg: String = s.substr(i + a.length())
			if w != u or (der < 4 and _bul(sg, der + 1) != sg):
				return w + s.substr(u.length(), a.length() - (1 if a[0] in ".!?…" else 0)) + _bul(s.substr(i + a.length()), der + 1)
			i = s.find(a, i + 1)
	if s.begins_with("“") and s.ends_with("”"):
		return "“" + _bul(s.substr(1, s.length() - 2), der + 1) + "”"
	return s
