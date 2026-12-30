package main

import (
	"bytes"
	"context"
	_ "embed"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"
	"unicode/utf8"
)

//go:embed scripts.json
var catalog []byte

func compiler(args ...string) {
	java := "Tools/Java/bin/java.exe"
	if runtime.GOOS != "windows" {
		java = "java"
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Minute)
	defer cancel()
	cmd := exec.CommandContext(ctx, java, append([]string{"-Xmx1200m", "-Duser.language=en", "-Duser.country=US", "-Dfile.encoding=UTF-8", "-Djava.awt.headless=true", "-jar", "Tools/JPEXS/ffdec.jar", "-onerror", "abort"}, args...)...)
	log, e := cmd.CombinedOutput()
	if e != nil || bytes.Contains(log, []byte("SEVERE:")) {
		check(os.WriteFile("Compiler.log", log, 0644))
		if len(log) > 1600 {
			log = log[:1600]
		}
		fmt.Println(string(log))
		if ctx.Err() != nil {
			panic("Compiler timeout. See Compiler.log")
		}
		panic(fmt.Sprintf("Script compilation or export failed (%v). See Compiler.log.", e))
	}
}
func exportScripts(a *archive) {
	dest := "ExportedScripts"
	if _, e := os.Stat(dest); !os.IsNotExist(e) {
		panic("Move or rename ExportedScripts before exporting again.")
	}
	tmp, err := os.MkdirTemp(".", "export-")
	check(err)
	defer os.RemoveAll(tmp)
	for _, k := range names(a.movies) {
		if !strings.HasSuffix(k, ".swf") {
			continue
		}
		fmt.Println("Exporting", k, "...")
		p := filepath.Join(tmp, k)
		check(os.WriteFile(p, a.movies[k], 0644))
		out := filepath.Join(tmp, "out", strings.TrimSuffix(k, ".swf"))
		compiler("-export", "script", out, p)
		_, err = os.Stat(filepath.Join(out, "scripts"))
		check(err)
	}
	check(os.Rename(filepath.Join(tmp, "out"), dest))
	fmt.Println("Done. Copy only edited .as files into Mods/MyMod/<game>/scripts/.")
}
func scripts(a *archive, dir string, mods map[string][]byte) {
	type files = map[string][]byte
	groups := map[string]files{}
	var index map[string]map[string]string
	check(json.Unmarshal(catalog, &index))
	err := filepath.WalkDir(dir, func(p string, d os.DirEntry, e error) error {
		check(e)
		if d.IsDir() {
			if strings.HasPrefix(d.Name(), ".") && p != dir {
				return filepath.SkipDir
			}
			return nil
		}
		if !strings.EqualFold(filepath.Ext(p), ".as") {
			return nil
		}
		must(d.Type().IsRegular(), "Expected a plain file: "+p)
		rel, e := filepath.Rel(dir, p)
		check(e)
		parts := strings.Split(filepath.ToSlash(rel), "/")
		if len(parts) > 2 && parts[1] != "scripts" {
			parts = parts[1:]
		}
		must(len(parts) >= 3 && parts[1] == "scripts" && index[strings.TrimSuffix(parts[0], "-standard")] != nil, "Use Mods/MyMod/castaway2/scripts/Package/Class.as or the equivalent game folder. Found: "+p)
		game, name := parts[0], strings.Join(parts[2:], "/")
		original := strings.TrimSuffix(game, "-standard")
		must(a.movies[original+".swf"] != nil, "Missing game: "+game)
		ref, ok := index[original][name]
		must(ok, "Unknown script: "+p+" (check spelling and capitalization against ExportedScripts)")
		b := bytes.TrimPrefix(read(p), []byte{239, 187, 191})
		b = bytes.ReplaceAll(b, []byte("\r\n"), []byte("\n"))
		must(len(bytes.TrimSpace(b)) > 0 && utf8.Valid(b), "Expected nonempty UTF-8 source: "+p)
		if hash(b) == ref {
			fmt.Println("Skipping unchanged source:", p)
			return nil
		}
		if groups[game] == nil {
			groups[game] = files{}
		}
		must(groups[game][name] == nil, "Two mods replace the same script: "+name)
		groups[game][name] = b
		fmt.Println("Source:", p)
		return nil
	})
	check(err)
	for _, k := range names(a.movies) {
		if !strings.HasSuffix(k, ".swf") {
			continue
		}
		target := strings.TrimSuffix(k, ".swf")
		base := strings.Split(target, "-")[0]
		active := files{}
		for n, b := range groups[base] {
			active[n] = b
		}
		for n, b := range groups[target] {
			active[n] = b
		}
		if base == target {
			for n, b := range groups[base+"-standard"] {
				must(active[n] == nil, "Conflicting standard script: "+n)
				active[n] = b
			}
		}
		if len(active) == 0 {
			continue
		}
		for n := range active {
			must(index[target][n] != "", "Missing script in "+k+": "+n)
			if groups[target][n] == nil && index[target][n] != index[base][n] {
				fmt.Println("Warning:", n, "replaces variant-specific code in", k)
			}
		}
		b := mods[k]
		if b == nil {
			b = a.movies[k]
		}
		mods[k] = compileMovie(k, b, active)
	}
}
func compileMovie(k string, b []byte, active map[string][]byte) []byte {
	id := "0.4-ffdec26.6.0/" + hash(b)
	for _, n := range names(active) {
		id += hash([]byte(n)) + hash(active[n])
	}
	id = hash([]byte(id))
	cache := filepath.Join("ScriptCache", k)
	check(os.MkdirAll("ScriptCache", 0755))
	if stamp, e := os.ReadFile(cache + ".txt"); e == nil && strings.HasPrefix(string(stamp), id+" ") {
		if old, e := os.ReadFile(cache); e == nil && string(stamp) == id+" "+hash(old) {
			fmt.Println("Using compiled scripts:", k)
			return old
		}
	}
	tmp, e := os.MkdirTemp("ScriptCache", "build-")
	check(e)
	defer os.RemoveAll(tmp)
	src := filepath.Join(tmp, "scripts")
	hero := ""
	count := 0
	for n, v := range active {
		if n == "Hero_2.as" && strings.HasPrefix(k, "castaway2") {
			hero = filepath.Join(tmp, "Hero.as")
			check(os.WriteFile(hero, v, 0644))
			continue
		}
		count++
		p := filepath.Join(src, n)
		check(os.MkdirAll(filepath.Dir(p), 0755))
		check(os.WriteFile(p, v, 0644))
	}
	input, output := filepath.Join(tmp, "base.swf"), filepath.Join(tmp, "compiled.swf")
	check(os.WriteFile(input, b, 0644))
	fmt.Println("Compiling", k, "...")
	if count > 0 {
		compiler("-importScript", input, output, src)
		input = output
	}
	if hero != "" {
		output = filepath.Join(tmp, "with-hero.swf")
		compiler("-replace", input, output, "Hero", hero)
	}
	result := read(output)
	must(!bytes.Equal(raw(result), raw(b)), "No compiled changes in "+k+". Check your script path and edits.")
	check(os.Rename(output, cache))
	check(os.WriteFile(cache+".txt", []byte(id+" "+hash(result)), 0644))
	return result
}
