prefix := "/usr/local"
pkgname := "immich-custom-memories"
git_version := `git describe --tags --abbrev=0`

build:
    go build -ldflags="-s -w -x 'main.version={{ git_version }}'" -o {{ pkgname }}

install: build
    install -dm755 {{ pkgname }} "{{ prefix }}/bin/{{ pkgname }}"
    install -dm644 {{ pkgname }}.1 "{{ prefix }}/man/man1/{{ pkgname }}.1"

uninstall:
    rm -f "{{ prefix }}/bin/{{ pkgname }}"
    rm -f "{{ prefix }}/man/man1/{{ pkgname }}.1"

build-all:
    GOOS=linux GOARCH=amd64 go build -ldflags="-s -w -X 'main.Version={{ git_version }}'" -o {{ pkgname }}-amd64
    GOOS=linux GOARCH=arm64 go build -ldflags="-s -w -X 'main.Version={{ git_version }}'" -o {{ pkgname }}-arm64

aur: build-all
    tar --transform 's/.*\///g' -czf "{{ pkgname }}-{{ git_version }}-amd64-linux.tar.gz" {{ pkgname }}-amd64 {{ pkgname }}.1
    tar --transform 's/.*\///g' -czf "{{ pkgname }}-{{ git_version }}-arm64-linux.tar.gz" {{ pkgname }}-arm64 {{ pkgname }}.1

clean:
    rm -f {{ pkgname }} {{ pkgname }}-amd64 {{ pkgname }}-arm64
    rm -f {{ pkgname }}*.tar.gz

release_notes := `git-cliff --latest --github-token $(cat ~/.config/github_token)`
release: aur
    gh release create "{{ git_version }}" --notes "{{ release_notes }}" "{{ pkgname }}-*.tar.gz"
    just clean
