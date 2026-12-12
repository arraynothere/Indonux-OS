.PHONY: help lint test assets iso iso-pentest run clean

PROFILES ?= desktop dev vm
OUT      ?= out
WORK     ?= work

help:
	@echo "Targets:"
	@echo "  make lint                   shell/python syntax checks (+ shellcheck if installed)"
	@echo "  make test                   lint + repository structure checks"
	@echo "  make assets                 regenerate banner, wallpapers, icons from branding/icon.png"
	@echo "  make iso                    build the standard ISO (needs Arch Linux and root)"
	@echo "  make iso-pentest            build the pentest edition"
	@echo "  make run                    boot the newest ISO in QEMU (UEFI)"
	@echo "  make clean                  remove work/ and out/"

lint:
	./scripts/lint.sh

test: lint
	./tests/test_structure.sh

assets:
	python3 -I scripts/gen-banner.py --icon branding/icon.png --out branding/ascii --cols 30
	python3 -I scripts/gen-assets.py --root .

iso:
	sudo ./build.sh --profiles "$(PROFILES)" --out "$(OUT)" --work "$(WORK)"

iso-pentest:
	sudo ./build.sh --profiles "$(PROFILES) pentest" --out "$(OUT)" --work "$(WORK)"

run:
	./scripts/run-qemu.sh "$(OUT)"

clean:
	sudo rm -rf "$(WORK)" "$(OUT)"
