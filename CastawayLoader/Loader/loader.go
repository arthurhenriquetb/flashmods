package main

import (
	"archive/zip"
	"bytes"
	"compress/zlib"
	"crypto/sha256"
	"encoding/binary"
	"encoding/json"
	"fmt"
	"hash/crc32"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
)

const limit = 64 << 20

var le = binary.LittleEndian

func check(e error) {
	if e != nil {
		panic(e)
	}
}
func must(ok bool, msg string) {
	if !ok {
		panic(msg)
	}
}
func read(p string) []byte { b, e := os.ReadFile(p); check(e); return b }
func hash(b []byte) string { return fmt.Sprintf("%x", sha256.Sum256(b)) }
func bounded(r io.Reader) []byte {
	b, e := io.ReadAll(io.LimitReader(r, limit+1))
	check(e)
	must(len(b) <= limit, "File too large")
	return b
}
func raw(b []byte) []byte {
	must(len(b) >= 8 && len(b) <= limit, "Invalid SWF")
	switch string(b[:3]) {
	case "CWS":
		r, e := zlib.NewReader(bytes.NewReader(b[8:]))
		check(e)
		defer r.Close()
		b = append(append([]byte("F"), b[1:8]...), bounded(r)...)
	case "FWS":
	default:
		panic("Use CWS or FWS")
	}
	must(int(le.Uint32(b[4:])) == len(b), "Truncated SWF")
	return b
}

type obj = map[string]any
type archive struct {
	data   []byte
	base   int
	root   obj
	movies map[string][]byte
}

func parse(b []byte) *archive {
	a := &archive{b, 8 + int(le.Uint32(b[4:])), nil, map[string][]byte{}}
	check(json.Unmarshal(b[16:16+le.Uint32(b[12:])], &a.root))
	for name, x := range a.root["files"].(obj)["app"].(obj)["files"].(obj) {
		switch name {
		case "castaway1.swf", "castaway1-deck.swf", "castaway2.swf", "castaway2-deck.swf", "castaway2-moddable.swf", "castaway2-moddable-deck.swf", "islandtd.swf", "islandtd-deck.swf":
			v := x.(obj)
			i, e := strconv.Atoi(v["offset"].(string))
			check(e)
			i += a.base
			a.movies[name] = b[i : i+int(v["size"].(float64))]
		}
	}
	must(len(a.movies) > 0, "Unsupported collection")
	for _, dir := range []string{"app", "lib"} {
		node, ok := a.root["files"].(obj)[dir].(obj)
		if !ok {
			continue
		}
		for _, name := range []string{"c2-quest-catalog.json", "c2-weapon-catalog.json", "castaway2-moddable.json"} {
			v, ok := node["files"].(obj)[name].(obj)
			if !ok || v["offset"] == nil {
				continue
			}
			i, e := strconv.Atoi(v["offset"].(string))
			check(e)
			i += a.base
			a.movies[dir+"-"+name] = b[i : i+int(v["size"].(float64))]
		}
	}
	return a
}
func keyFor(p string) string {
	if strings.HasSuffix(p, ".json") {
		return strings.Replace(p, "/", "-", 1)
	}
	return strings.TrimPrefix(p, "app/")
}
func norm(k string, b []byte) []byte {
	if strings.HasSuffix(k, ".json") {
		must(json.Valid(b), "Invalid JSON")
		return b
	}
	return raw(b)
}
func (a *archive) build(changes map[string][]byte) []byte {
	type entry struct {
		pos  int
		path string
		v    obj
	}
	var files []entry
	var walk func(obj, string)
	walk = func(f obj, p string) {
		for k, x := range f {
			v := x.(obj)
			if d, ok := v["files"].(obj); ok {
				walk(d, p+k+"/")
			} else if s, ok := v["offset"].(string); ok {
				i, e := strconv.Atoi(s)
				check(e)
				files = append(files, entry{i + a.base, p + k, v})
			}
		}
	}
	walk(a.root["files"].(obj), "")
	sort.Slice(files, func(i, j int) bool { return files[i].pos < files[j].pos })
	body := bytes.NewBuffer(make([]byte, 0, len(a.data)+16<<20))
	for _, f := range files {
		v := f.v
		b := a.data[f.pos : f.pos+int(v["size"].(float64))]
		if q, ok := changes[keyFor(f.path)]; ok && (strings.HasPrefix(f.path, "app/") || strings.HasPrefix(f.path, "lib/")) {
			b = q
			v["size"] = len(b)
			var blocks []string
			const chunk = 4194304
			for i := 0; i < len(b); i += chunk {
				blocks = append(blocks, hash(b[i:min(i+chunk, len(b))]))
			}
			v["integrity"] = obj{"algorithm": "SHA256", "hash": hash(b), "blockSize": chunk, "blocks": blocks}
		}
		v["offset"] = strconv.Itoa(body.Len())
		body.Write(b)
	}
	j, e := json.Marshal(a.root)
	check(e)
	h := make([]byte, 16+(len(j)+3)&^3)
	for i, n := range []int{4, len(h) - 8, len(h) - 12, len(j)} {
		le.PutUint32(h[i*4:], uint32(n))
	}
	copy(h[16:], j)
	return append(h, body.Bytes()...)
}

// BPS1 with SourceCopy for moved SWF tags.
func patch(src, dst []byte) []byte {
	var w bytes.Buffer
	w.WriteString("BPS1")
	num := func(n int) {
		for n >= 128 {
			w.WriteByte(byte(n & 127))
			n = (n >> 7) - 1
		}
		w.WriteByte(byte(n | 128))
	}
	num(len(src))
	num(len(dst))
	meta := hash(src) + hash(dst)
	num(len(meta))
	w.WriteString(meta)
	idx := make([]int32, 1<<22)
	key := func(b []byte) uint64 { return (le.Uint64(b) * 11400714819323198485) >> 42 }
	for i := 0; i+8 <= len(src); i += 4 {
		idx[key(src[i:])] = int32(i + 1)
	}
	literal, rel := 0, 0
	flush := func(i int) {
		if i > literal {
			num((i-literal-1)*4 + 1)
			w.Write(dst[literal:i])
		}
	}
	for i := 0; i+8 <= len(dst); {
		p := int(idx[key(dst[i:])]) - 1
		if i+8 <= len(src) && le.Uint64(src[i:]) == le.Uint64(dst[i:]) {
			p = i
		}
		if p < 0 || le.Uint64(src[p:]) != le.Uint64(dst[i:]) {
			i++
			continue
		}
		flush(i)
		n := 8
		for i+n < len(dst) && p+n < len(src) && src[p+n] == dst[i+n] {
			n++
		}
		if i == p {
			num((n - 1) * 4)
		} else {
			num((n-1)*4 + 2)
			d := p - rel
			if d < 0 {
				num(-2*d + 1)
			} else {
				num(2 * d)
			}
			rel = p + n
		}
		i += n
		literal = i
	}
	flush(len(dst))
	for _, b := range [][]byte{src, dst} {
		check(binary.Write(&w, le, crc32.ChecksumIEEE(b)))
	}
	check(binary.Write(&w, le, crc32.ChecksumIEEE(w.Bytes())))
	return w.Bytes()
}
func apply(src, b []byte) []byte {
	end := len(b) - 12
	must(end > 6 && string(b[:4]) == "BPS1" && crc32.ChecksumIEEE(b[:end+8]) == le.Uint32(b[end+8:]), "Corrupt BPS")
	i := 4
	num := func() int {
		n := 0
		for s := 1; s <= 1<<35; s *= 128 {
			must(i < end, "Incomplete BPS")
			x := b[i]
			i++
			n += int(x&127) * s
			if x >= 128 {
				return n
			}
			n += s * 128
		}
		panic("Invalid BPS")
	}
	must(num() == len(src) && crc32.ChecksumIEEE(src) == le.Uint32(b[end:]), "Version mismatch or conflicting mods")
	size, m := num(), num()
	must(size <= limit && i+m <= end, "Invalid BPS size")
	meta := string(b[i : i+m])
	i += m
	dst := make([]byte, 0, size)
	var pos [2]int
	for i < end {
		v := num()
		n := 1 + v/4
		must(len(dst)+n <= size, "Invalid BPS")
		switch v % 4 {
		case 0:
			dst = append(dst, src[len(dst):len(dst)+n]...)
		case 1:
			must(i+n <= end, "Truncated BPS")
			dst = append(dst, b[i:i+n]...)
			i += n
		default:
			k := v%4 - 2
			d := num()
			pos[k] += (d >> 1) * (1 - 2*(d&1))
			p := pos[k]
			pos[k] += n
			if k == 0 {
				dst = append(dst, src[p:p+n]...)
			} else {
				must(p >= 0 && p < len(dst), "Invalid copy")
				for j := 0; j < n; j++ {
					dst = append(dst, dst[p+j])
				}
			}
		}
	}
	must(len(dst) == size && crc32.ChecksumIEEE(dst) == le.Uint32(b[end+4:]), "Invalid BPS result")
	if m == 128 {
		must(meta == hash(src)+hash(dst), "SHA-256 mismatch")
	}
	return dst
}
func names(m map[string][]byte) []string {
	var keys []string
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	return keys
}
func create(a *archive, targets map[string][]byte, out string) {
	var b bytes.Buffer
	z := zip.NewWriter(&b)
	count := 0
	for _, k := range names(targets) {
		must(a.movies[k] != nil, "Unknown filename: "+k)
		s, t := norm(k, a.movies[k]), norm(k, targets[k])
		if bytes.Equal(s, t) {
			continue
		}
		fmt.Println("Creating", k)
		p := patch(s, t)
		must(bytes.Equal(apply(s, p), t), "Verification failed")
		w, e := z.Create(k + ".bps")
		check(e)
		_, e = w.Write(p)
		check(e)
		count++
	}
	check(z.Close())
	must(count > 0, "No differences found")
	f, e := os.OpenFile(out, os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0644)
	check(e)
	_, e = f.Write(b.Bytes())
	check(e)
	check(f.Close())
	fmt.Println("Created:", out)
}
func load(a *archive, dir string) map[string][]byte {
	mods := map[string][]byte{}
	items, e := os.ReadDir(dir)
	check(e)
	for _, item := range items {
		if item.IsDir() {
			continue
		}
		p := item.Name()
		ext := strings.ToLower(filepath.Ext(p))
		if ext != ".cmod" && ext != ".bps" {
			continue
		}
		fmt.Println("Mod:", p)
		path := filepath.Join(dir, p)
		add := func(name string, b []byte) {
			k := strings.TrimSuffix(name, ".bps")
			must(a.movies[k] != nil && k != name, "Use the exact filename, e.g. castaway2.swf.bps")
			fmt.Println("  ", k)
			s := a.movies[k]
			if v, ok := mods[k]; ok {
				s = v
			}
			if len(b) >= 12 && le.Uint32(b[len(b)-12:]) != crc32.ChecksumIEEE(s) {
				s = norm(k, s)
			}
			v := apply(s, b)
			norm(k, v)
			mods[k] = v
		}
		if ext == ".bps" {
			add(p, read(path))
			continue
		}
		z, e := zip.OpenReader(path)
		check(e)
		must(len(z.File) > 0 && len(z.File) <= 14, "Invalid package")
		for _, f := range z.File {
			r, e := f.Open()
			check(e)
			data := bounded(r)
			check(r.Close())
			add(f.Name, data)
		}
		check(z.Close())
	}
	loose(a, dir, mods)
	scripts(a, dir, mods)
	return mods
}
func syncFile(src, dst string) {
	s, e := os.Lstat(src)
	check(e)
	must(s.Mode().IsRegular(), "Unexpected file: "+src)
	if t, e := os.Lstat(dst); e == nil {
		must(t.Mode().IsRegular(), "Invalid destination")
		if s.Size() == t.Size() && s.ModTime().Equal(t.ModTime()) {
			return
		}
	}
	check(os.MkdirAll(filepath.Dir(dst), 0755))
	in, e := os.Open(src)
	check(e)
	defer in.Close()
	out, e := os.CreateTemp(filepath.Dir(dst), "sync")
	check(e)
	defer os.Remove(out.Name())
	_, e = io.Copy(out, in)
	check(out.Close())
	check(e)
	check(os.Chtimes(out.Name(), s.ModTime(), s.ModTime()))
	check(os.Rename(out.Name(), dst))
}
func run() {
	exe, e := os.Executable()
	check(e)
	home := filepath.Dir(exe)
	check(os.Chdir(home))
	root := ".."
	as := filepath.Join("resources", "app.asar")
	if _, e := os.Stat(as); e == nil {
		root = "."
	}
	src := filepath.Join(root, as)
	if _, e := os.Stat(src); e != nil {
		panic("Place CastawayLoader next to the game executable. Missing resources/app.asar.")
	}
	a := parse(read(src))
	check(os.MkdirAll("Mods", 0755))
	if len(os.Args) > 1 {
		switch os.Args[1] {
		case "scripts":
			exportScripts(a)
			return
		case "images":
			exportImages(a)
			return
		case "create":
			t := map[string][]byte{}
			items, e := os.ReadDir("Create")
			check(e)
			for _, f := range items {
				if strings.HasSuffix(f.Name(), ".swf") || strings.HasSuffix(f.Name(), ".json") {
					t[f.Name()] = read(filepath.Join("Create", f.Name()))
				}
			}
			create(a, t, "MyMod.cmod")
			return
		case "extract":
			check(os.MkdirAll("Originals", 0755))
			for _, k := range names(a.movies) {
				f, e := os.OpenFile(filepath.Join("Originals", k), os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0644)
				check(e)
				_, e = f.Write(a.movies[k])
				check(e)
				check(f.Close())
				fmt.Println(k)
			}
			return
		case "compare":
			must(len(os.Args) == 3, "Drop a modified ASAR onto Compare.cmd")
			create(a, parse(read(os.Args[2])).movies, "MyMod.cmod")
			return
		}
	}
	mods := load(a, "Mods")
	must(len(mods) > 0, "No mods found. Add a loose mod folder, SWF, BPS or CMOD to Mods.")
	items, e := os.ReadDir(root)
	check(e)
	game := ""
	for _, f := range items {
		n := strings.ToLower(f.Name())
		if strings.HasSuffix(n, ".exe") && strings.Contains(n, "castaway") && !strings.Contains(n, "loader") && !strings.Contains(n, "unins") {
			must(game == "", "Multiple Castaway executables found")
			game = f.Name()
		}
	}
	must(game != "", "Castaway executable not found")
	cache := "Cache"
	check(os.MkdirAll(cache, 0755))
	for _, f := range items {
		n := f.Name()
		low := strings.ToLower(n)
		if f.IsDir() {
			if low != "resources" && low != "locales" && low != "swiftshader" {
				continue
			}
		} else if n != game && !strings.Contains(" .dll .bin .dat .pak .json .txt ", " "+filepath.Ext(low)+" ") {
			continue
		}
		check(filepath.Walk(filepath.Join(root, n), func(p string, info os.FileInfo, err error) error {
			check(err)
			if info.IsDir() {
				return nil
			}
			r, e := filepath.Rel(root, p)
			check(e)
			if !strings.EqualFold(r, as) {
				syncFile(p, filepath.Join(cache, r))
			}
			return nil
		}))
	}
	dest := filepath.Join(cache, as)
	check(os.MkdirAll(filepath.Dir(dest), 0755))
	id := hash(a.data)
	for _, k := range names(mods) {
		id += k + hash(mods[k])
	}
	stamp := filepath.Join(cache, "build.txt")
	prev, _ := os.ReadFile(stamp)
	valid := false
	if strings.HasPrefix(string(prev), id+" ") {
		if old, e := os.ReadFile(dest); e == nil {
			valid = string(prev) == id+" "+hash(old)
		}
	}
	if !valid {
		fmt.Println("Preparing local copy...")
		b := a.build(mods)
		f, e := os.CreateTemp(filepath.Dir(dest), "app-")
		check(e)
		defer os.Remove(f.Name())
		_, e = f.Write(b)
		check(e)
		check(f.Close())
		check(os.Rename(f.Name(), dest))
		check(os.WriteFile(stamp, []byte(id+" "+hash(b)), 0644))
	}
	cmd := exec.Command(filepath.Join(home, cache, game))
	cmd.Dir = filepath.Join(home, cache)
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	fmt.Println("Launching", game)
	check(cmd.Run())
}
func main() {
	defer func() {
		if r := recover(); r != nil {
			fmt.Println("\nError:", r, "\nPress Enter to exit.")
			fmt.Scanln()
			os.Exit(1)
		}
	}()
	fmt.Println("Castaway Mod Loader  0.4")
	run()
}
