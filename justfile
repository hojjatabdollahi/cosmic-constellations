# The cosmic-bundle-validator release to use.
validator_version := "0.3.6-pre.1"
validator_sha256 := "b10383b32aa8067714d62f4c34ffb3b939cd0622350a86f270af7eea74a5e7b8"
validator_url := "https://github.com/hojjatabdollahi/cosmic-bundle-validator/releases/download/v" + validator_version + "/cosmic-bundle-validator-x86_64-linux"
validator := env("VALIDATOR", ".cache/cosmic-bundle-validator-" + validator_version)

build id *flags: fetch-validator
    #!/usr/bin/env bash
    set -eo pipefail
    mkdir -p "log/bundle/{{id}}"
    "{{validator}}" build "bundle/{{id}}/{{id}}.xml" --out out {{flags}} 2>&1 | tee "log/bundle/{{id}}/build.txt"

# Build every new or changed pin, then write out/catalog.xml listing those that built
repo base_url: fetch-validator
    #!/usr/bin/env bash
    set -e
    mkdir -p bundle out log
    ls -1 bundle | while read id
    do
        # A pin names a fixed commit, so its zip only changes when the pin or the validator does.
        stamp="$({ cat "bundle/${id}/${id}.xml"; echo "{{validator_version}}"; } | sha256sum | cut -d ' ' -f 1)"
        if [ -f "out/${id}.zip" ] && [ "$(cat "out/${id}.stamp" 2>/dev/null)" = "${stamp}" ]
        then
            echo "${id} unchanged, skipping"
            continue
        fi
        # A failed rebuild leaves no zip, so the catalog drops the bundle instead of listing a stale one.
        rm -f "out/${id}.zip" "out/${id}.stamp"
        if just build "${id}"
        then
            echo "${stamp}" > "out/${id}.stamp"
        else
            echo "failed to build ${id}"
        fi
    done
    # Drop zips whose pin was removed.
    for zip in out/*.zip
    do
        id="$(basename "${zip}" .zip)"
        [ ! -e "${zip}" ] || [ -f "bundle/${id}/${id}.xml" ] || rm -f "${zip}" "out/${id}.stamp"
    done
    "{{validator}}" catalog bundle out "{{base_url}}" 2>&1 | tee log/catalog.txt

# Build pins changed from origin/master, each with an out/<id>.json report for `just summary`
build-changed:
    #!/usr/bin/env bash
    set -e
    shopt -s lastpipe
    git fetch origin master
    fail=0
    git diff --name-only --no-renames origin/master...HEAD -- bundle | sort -u | while read path
    do
        id="$(echo "${path}" | cut -d / -f 2)"
        # A pin is bundle/<id>/<id>.xml and nothing else goes under bundle/.
        if [ "${path}" != "bundle/${id}/${id}.xml" ]
        then
            if [ -e "${path}" ]
            then
                echo "${path}: a pin must be at bundle/<id>/<id>.xml, and nothing else belongs under bundle/"
                fail=1
            fi
            continue
        fi
        if [ -f "${path}" ]
        then
            just build "${id}" --json-report || fail=1
        else
            echo "${id} pin removed, nothing to build"
        fi
    done
    exit "${fail}"

# Write out/summary.md, a table of the pins changed from origin/master
summary:
    python3 scripts/pr-summary.py

# Download the pinned validator release, unless $VALIDATOR points at one
[private]
fetch-validator:
    #!/usr/bin/env bash
    set -eo pipefail
    [ -z "${VALIDATOR:-}" ] || exit 0
    bin="{{validator}}"
    if [ ! -x "${bin}" ]; then
        [ -n "{{validator_sha256}}" ] || { echo "no validator release pinned yet; set VALIDATOR=/path/to/cosmic-bundle-validator" >&2; exit 1; }
        mkdir -p .cache
        curl -fsSL -o "${bin}.part" "{{validator_url}}"
        echo "{{validator_sha256}}  ${bin}.part" | sha256sum --check --quiet >&2
        chmod +x "${bin}.part"
        mv "${bin}.part" "${bin}"
    fi

# Copy out/ to the server (any rsync destination).
sync dest:
    rsync -rt --include='*.svg' --include='*.zip' --exclude='*' out/ "{{dest}}/"
    rsync -rt out/catalog.xml "{{dest}}/"
    rsync -rt --delete --include='*.svg' --include='*.zip' --include=catalog.xml --exclude='*' out/ "{{dest}}/"

clean:
    rm -rf log out

distclean: clean
    rm -rf .cache
