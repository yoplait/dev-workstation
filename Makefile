.PHONY: check changelog release

check:
	bash -n install.sh
	zsh -n dotfiles/zshrc
	zsh -n dotfiles/p10k.zsh

changelog:
	python3 scripts/generate_changelog.py

release: check
	@test "$$(git branch --show-current)" = main
	@test -z "$$(git status --porcelain)"
	@grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$$' VERSION
	git tag -a "v$$(cat VERSION)" -m "dev-workstation v$$(cat VERSION)"
