package main

import (
	"bytes"
	"fmt"
	"image"
	"image/png"
	"os"
	"path/filepath"
	"testing"
)

func TestCollection(t *testing.T) {
	x, _ := filepath.Glob("../*745).asar")
	y, _ := filepath.Glob("../*339).asar")
	if len(x) == 0 || len(y) == 0 {
		t.Skip()
	}
	a := parse(read(x[0]))
	b := parse(read(y[0]))
	d := t.TempDir()
	p := filepath.Join(d, "CW2-Resprites.cmod")
	create(a, b.movies, p)
	m := load(a, d)
	must(len(m) == 9, "variants")
	out := a.build(m)
	check(os.WriteFile("../test.asar", out, 0644))
	c := parse(out)
	for k, v := range b.movies {
		must(bytes.Equal(norm(k, v), norm(k, c.movies[k])), k)
	}
	reject(t, func() { load(b, d) })
	check(os.WriteFile("../CW2-Resprites.cmod", read(p), 0644))
	all := map[string][]byte{}
	for k, v := range c.movies {
		if filepath.Ext(k) != ".swf" {
			continue
		}
		q := bytes.Clone(raw(v))
		q[3]++
		all[k] = q
	}
	d = t.TempDir()
	create(c, all, filepath.Join(d, "all.cmod"))
	m = load(c, d)
	must(len(m) == 8, "all")
	u := parse(c.build(m))
	for k, v := range all {
		must(bytes.Equal(v, u.movies[k]), k)
	}
}
func reject(t *testing.T, f func()) {
	defer func() {
		if recover() == nil {
			t.Fatal("unexpected success")
		}
	}()
	f()
}
func TestDelta(t *testing.T) {
	s := []byte("0123456789abcdefghijklmno")
	v := []byte("abcdefghijklmno0123456789XYZ")
	p := patch(s, v)
	must(bytes.Equal(v, apply(s, p)), "roundtrip")
	p[10] ^= 2
	reject(t, func() { apply(s, p) })
}

func TestLoose(t *testing.T) {
	x, _ := filepath.Glob("../*745).asar")
	if len(x) == 0 {
		t.Skip()
	}
	a := parse(read(x[0]))
	d := t.TempDir()
	for _, game := range []string{"castaway1", "castaway2", "islandtd"} {
		done := false
		tags(raw(a.movies[game+".swf"]), func(code int, b []byte) []byte {
			if done || code != 36 || b[2] != 5 {
				return nil
			}
			w, h, _ := bitmap(code, b, false)
			im := image.NewRGBA(image.Rect(0, 0, w, h))
			im.Pix[0] = 255
			im.Pix[3] = 255
			root := filepath.Join(d, "Test", game, "images")
			check(os.MkdirAll(root, 0755))
			f, e := os.Create(filepath.Join(root, fmt.Sprint(le.Uint16(b))+".png"))
			check(e)
			check(png.Encode(f, im))
			check(f.Close())
			done = true
			return nil
		})
	}
	m := load(a, d)
	must(len(m) == 8, "missing variant")
	for k, v := range m {
		found := false
		tags(v, func(code int, b []byte) []byte {
			if code == 36 && !found && b[2] == 5 {
				_, _, im := bitmap(code, b, true)
				r, g, bl, a := im.At(0, 0).RGBA()
				must(r == 65535 && g == 0 && bl == 0 && a == 65535, k)
				found = true
			}
			return nil
		})
		must(found, k)
	}
	must(len(load(a, "Mods")) == 1, "Cellan mod")
}
