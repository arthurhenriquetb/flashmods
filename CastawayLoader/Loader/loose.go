package main

import (
	"bytes"
	"compress/zlib"
	"encoding/json"
	"fmt"
	"image"
	_ "image/jpeg"
	"image/png"
	"io"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

func tags(b []byte, fn func(int, []byte) []byte) []byte {
	i := 8 + (5+4*int(b[8]>>3)+7)/8 + 4
	var out bytes.Buffer
	out.Write(b[:i])
	for i < len(b) {
		start := i
		code := int(le.Uint16(b[i:]))
		i += 2
		n := code & 63
		code >>= 6
		if n == 63 {
			n = int(le.Uint32(b[i:]))
			i += 4
		}
		must(i+n <= len(b), "Truncated SWF tag")
		body := b[i : i+n]
		i += n
		v := fn(code, body)
		if v == nil {
			out.Write(b[start:i])
		} else {
			if code == 20 || code == 21 || code == 35 || code == 90 {
				code = 36
			}
			var h [6]byte
			le.PutUint16(h[:], uint16(code<<6|63))
			le.PutUint32(h[2:], uint32(len(v)))
			out.Write(h[:])
			out.Write(v)
		}
		must(out.Len() <= limit, "SWF exceeds 64 MB")
		if code == 0 {
			out.Write(b[i:])
			break
		}
	}
	v := out.Bytes()
	le.PutUint32(v[4:], uint32(len(v)))
	return v
}
func inflate(b []byte, size int) []byte {
	r, e := zlib.NewReader(bytes.NewReader(b))
	check(e)
	defer r.Close()
	v, e := io.ReadAll(io.LimitReader(r, int64(size+1)))
	check(e)
	if len(v) == 0 {
		return nil
	}
	must(len(v) == size, "Unexpected bitmap size")
	return v
}
func bitmap(t int, b []byte, decode bool) (int, int, image.Image) {
	if t == 20 || t == 36 {
		w, h := int(le.Uint16(b[3:])), int(le.Uint16(b[5:]))
		if !decode || b[2] != 5 {
			return w, h, nil
		}
		must(w*h <= limit/4, "Large image")
		pixels := inflate(b[7:], 4*w*h)
		if pixels == nil {
			return 0, 0, nil
		}
		im := image.NewRGBA(image.Rect(0, 0, w, h))
		for i := 0; i < len(pixels); i += 4 {
			copy(im.Pix[i:i+3], pixels[i+1:i+4])
			im.Pix[i+3] = pixels[i]
			if t == 20 {
				im.Pix[i+3] = 255
			}
		}
		return w, h, im
	}
	data := b[2:]
	var alpha []byte
	if t == 35 || t == 90 {
		off := 6 + int(le.Uint32(b[2:]))
		data = b[6:off]
		if t == 90 {
			data = data[2:]
		}
		alpha = b[off:]
	}
	data = bytes.TrimPrefix(data, []byte{255, 217, 255, 216})
	c, _, e := image.DecodeConfig(bytes.NewReader(data))
	if e != nil {
		return 0, 0, nil
	}
	w, h := c.Width, c.Height
	if !decode {
		return w, h, nil
	}
	must(w*h <= limit/4, "Large image")
	im, _, e := image.Decode(bytes.NewReader(data))
	if e != nil {
		return 0, 0, nil
	}
	if len(alpha) == 0 {
		return w, h, im
	}
	p := inflate(alpha, w*h)
	if p == nil {
		return w, h, im
	}
	v := image.NewNRGBA(image.Rect(0, 0, w, h))
	for i, a := range p {
		v.Set(i%w, i/w, im.At(i%w, i/w))
		v.Pix[4*i+3] = a
	}
	return w, h, v
}
func picture(t int, b []byte, path string, resize bool) []byte {
	w, h, _ := bitmap(t, b, false)
	f, e := os.Open(path)
	check(e)
	defer f.Close()
	c, e := png.DecodeConfig(f)
	check(e)
	if resize {
		w, h = c.Width, c.Height
		must(w <= 4096 && h <= 4096, "Image too large")
	}
	must(w*h <= limit/4 && w == c.Width && h == c.Height, fmt.Sprintf("%s needs %dx%d pixels. Resized art requires matching shape patches.", path, w, h))
	_, e = f.Seek(0, 0)
	check(e)
	im, e := png.Decode(f)
	check(e)
	var out bytes.Buffer
	out.Write(b[:2])
	out.WriteByte(5)
	var dims [4]byte
	le.PutUint16(dims[:], uint16(w))
	le.PutUint16(dims[2:], uint16(h))
	out.Write(dims[:])
	z := zlib.NewWriter(&out)
	row := make([]byte, 4*w)
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			r, g, bl, a := im.At(x, y).RGBA()
			i := 4 * x
			row[i] = byte(a >> 8)
			row[i+1] = byte(r >> 8)
			row[i+2] = byte(g >> 8)
			row[i+3] = byte(bl >> 8)
		}
		_, e = z.Write(row)
		check(e)
	}
	check(z.Close())
	return out.Bytes()
}
func isImage(t int) bool { return t == 20 || t == 36 || t == 21 || t == 35 || t == 90 }
func exportImages(a *archive) {
	check(os.Mkdir("Exported", 0755))
	for _, k := range []string{"castaway1", "castaway2", "islandtd"} {
		s := a.movies[k+".swf"]
		if s == nil {
			continue
		}
		dir := filepath.Join("Exported", k, "images")
		check(os.MkdirAll(dir, 0755))
		count := 0
		tags(raw(s), func(t int, b []byte) []byte {
			if isImage(t) {
				_, _, im := bitmap(t, b, true)
				if im != nil {
					f, e := os.Create(filepath.Join(dir, fmt.Sprint(le.Uint16(b))+".png"))
					check(e)
					encoder := png.Encoder{CompressionLevel: png.BestSpeed}
					e = encoder.Encode(f, im)
					check(f.Close())
					check(e)
					count++
					if count%500 == 0 {
						fmt.Println(k, count, "...")
					}
				}
			}
			return nil
		})
		fmt.Println(k, count, "images exported")
	}
}

type edits struct{ pics, sprites, shapes map[int]string }

func (e edits) set(m map[int]string, id int, p string) {
	if old := m[id]; old != "" && old != p {
		fmt.Println("Override:", old, "->", p)
	}
	m[id] = p
}
func (e edits) apply(b []byte, k string) []byte {
	seen := 0
	movie := raw(b)
	if len(e.shapes) > 0 {
		var extra bytes.Buffer
		used := map[int]bool{}
		tags(movie, func(t int, v []byte) []byte {
			if isImage(t) {
				used[int(le.Uint16(v))] = true
			}
			return nil
		})
		for id := 60000; id <= 60006; id++ {
			if p := e.pics[id]; p != "" && !used[id] {
				stub := []byte{byte(id), byte(id >> 8), 5, 1, 0, 1, 0}
				x := picture(36, stub, p, true)
				var head [6]byte
				le.PutUint16(head[:], 36*64+63)
				le.PutUint32(head[2:], uint32(len(x)))
				extra.Write(head[:])
				extra.Write(x)
			}
		}
		if extra.Len() > 0 {
			i := 8 + (5+4*int(movie[8]>>3)+7)/8 + 4
			if le.Uint16(movie[i:])>>6 == 69 {
				i += 6
			}
			movie = append(movie[:i:i], append(extra.Bytes(), movie[i:]...)...)
			le.PutUint32(movie[4:], uint32(len(movie)))
		}
	}
	out := tags(movie, func(t int, v []byte) []byte {
		if isImage(t) {
			if p := e.pics[int(le.Uint16(v))]; p != "" {
				seen++
				return picture(t, v, p, e.shapes[int(le.Uint16(v))+1] != "")
			}
		}
		if t == 2 {
			if p := e.shapes[int(le.Uint16(v))]; p != "" {
				x := read(p)
				must(len(x) > 4 && le.Uint16(x) == le.Uint16(v), "Invalid shape: "+p)
				seen++
				return x
			}
		}
		if t == 39 {
			if p := e.sprites[int(le.Uint16(v))]; p != "" {
				seen++
				x := read(p)
				must(len(x) >= 6 && le.Uint16(x) == le.Uint16(v) && le.Uint16(x[len(x)-2:]) == 0, "Invalid sprite: "+p)
				return x
			}
		}
		return nil
	})
	must(seen == len(e.pics)+len(e.sprites)+len(e.shapes), "Missing or duplicate asset IDs in "+k)
	fmt.Println(k, seen, "assets replaced")
	return out
}
func loose(a *archive, dir string, mods map[string][]byte) {
	entries, e := os.ReadDir(dir)
	check(e)
	groups := map[string]edits{}
	for _, k := range []string{"castaway1", "castaway2", "islandtd", "castaway2-standard"} {
		groups[k] = edits{map[int]string{}, map[int]string{}, map[int]string{}}
	}
	for _, f := range entries {
		p := filepath.Join(dir, f.Name())
		if strings.HasPrefix(f.Name(), ".") {
			continue
		}
		if !f.IsDir() {
			if a.movies[f.Name()] != nil {
				must(mods[f.Name()] == nil, "Conflicting whole file: "+p)
				b := read(p)
				norm(f.Name(), b)
				mods[f.Name()] = b
				fmt.Println("Loaded", p)
			}
			continue
		}
		patches := filepath.Join(p, "patches")
		if pp, err := os.ReadDir(patches); err == nil {
			for _, file := range pp {
				n := file.Name()
				if !strings.HasSuffix(n, ".bps") {
					continue
				}
				k := strings.TrimSuffix(n, ".bps")
				must(a.movies[k] != nil, "Unknown patch: "+n)
				b := mods[k]
				if b == nil {
					b = a.movies[k]
				}
				mods[k] = apply(norm(k, b), read(filepath.Join(patches, n)))
				norm(k, mods[k])
				fmt.Println("Applied", n)
			}
		} else if !os.IsNotExist(err) {
			check(err)
		}
		manifest := filepath.Join(p, "metadata", "equipment-manifest.json")
		if _, err := os.Stat(manifest); err == nil {
			equipment(groups["castaway2"], p, manifest)
			continue
		}
		for game, g := range groups {
			root := filepath.Join(p, game)
			if f.Name() == game {
				root = p
			}
			for _, folder := range []string{"images", "sprites", "shapes"} {
				d := filepath.Join(root, folder)
				files, err := os.ReadDir(d)
				if os.IsNotExist(err) {
					continue
				}
				check(err)
				for _, file := range files {
					if file.IsDir() || strings.HasPrefix(file.Name(), ".") {
						continue
					}
					n := file.Name()
					ext := strings.ToLower(filepath.Ext(n))
					if ext == ".db" {
						continue
					}
					id, err := strconv.Atoi(strings.Split(strings.TrimSuffix(n, filepath.Ext(n)), "_")[0])
					must(err == nil && id > 0 && id <= 65535, "Expected numeric asset ID: "+n)
					path := filepath.Join(d, n)
					if folder == "images" && ext == ".png" {
						g.set(g.pics, id, path)
					} else if folder == "sprites" && ext == ".bin" {
						g.set(g.sprites, id, path)
					} else if folder == "shapes" && ext == ".bin" {
						g.set(g.shapes, id, path)
					} else {
						panic("Unsupported file: " + path)
					}
				}
			}
		}
	}
	for _, game := range []string{"castaway1", "castaway2", "islandtd", "castaway2-standard"} {
		g := groups[game]
		if len(g.pics)+len(g.sprites)+len(g.shapes) == 0 {
			continue
		}
		must(a.movies[strings.TrimSuffix(game, "-standard")+".swf"] != nil, "Game not found: "+game)
		for _, k := range names(a.movies) {
			if k == game+".swf" || k == strings.TrimSuffix(game, "-standard")+".swf" || strings.HasPrefix(k, game+"-") && strings.HasSuffix(k, ".swf") {
				b := mods[k]
				if b == nil {
					b = a.movies[k]
				}
				mods[k] = g.apply(b, k)
			}
		}
	}
}
func equipment(g edits, p, manifest string) {
	var data struct {
		Equipment []struct {
			Symbols []struct {
				IDs   []int `json:"bitmap_ids"`
				Files []string
			}
		}
	}
	check(json.Unmarshal(read(manifest), &data))
	for _, icons := range []bool{true, false} {
		for _, eq := range data.Equipment {
			for _, s := range eq.Symbols {
				must(len(s.IDs) == len(s.Files), "Invalid equipment manifest")
				for i, n := range s.Files {
					if strings.HasPrefix(n, "inventory-icons/") != icons {
						continue
					}
					must(filepath.IsLocal(n) && strings.HasSuffix(n, ".png"), "Invalid PNG path")
					path := filepath.Join(p, n)
					if _, err := os.Stat(path); err == nil {
						g.set(g.pics, s.IDs[i], path)
					}
				}
			}
		}
	}
	files, err := os.ReadDir(filepath.Join(p, "placement-data"))
	if os.IsNotExist(err) {
		return
	}
	check(err)
	for _, f := range files {
		if strings.HasSuffix(f.Name(), "__DefineSprite-body.bin") {
			path := filepath.Join(p, "placement-data", f.Name())
			g.set(g.sprites, int(le.Uint16(read(path))), path)
		}
	}
}
