.PHONY: help parse validate check build nightly stable verify clean ci zip fix safe-build

VALIDATE_BIN := /tmp/opencode/cfop-validate

help:
	@echo "CFOP 3D Trainer build targets"
	@echo "  make parse      Parse-check every Swift source"
	@echo "  make validate   Validate all CFOP lesson algorithms"
	@echo "  make check      parse + validate"
	@echo "  make build      Build nightly + stable IPAs"
	@echo "  make nightly    Build nightly IPA only"
	@echo "  make stable     Build stable IPA only"
	@echo "  make verify     Verify existing IPAs and checksums"
	@echo "  make clean      Remove generated artifacts"
	@echo "  make ci         check + build both variants"
	@echo "  make zip        Rebuild ultimate-devspace.zip"
	@echo "  make fix        Apply repairs from the last failed build log"
	@echo "  make safe-build Build with automatic failure repair and retry"

parse:
	swiftc -parse FILES/*.swift

validate:
	@mkdir -p $(dir $(VALIDATE_BIN))
	swiftc FILES/cubeMoveRahh.swift FILES/cubeStateRahh.swift FILES/lessonsRahh.swift Tools/ValidateAlgorithms.swift -o $(VALIDATE_BIN)
	$(VALIDATE_BIN)

check: parse validate

build:
	bash FILES/build_ipa.sh --variant all --clean

nightly:
	bash FILES/build_ipa.sh --variant nightly --clean

stable:
	bash FILES/build_ipa.sh --variant stable --clean

verify:
	bash FILES/build_ipa.sh --variant all --verify

clean:
	rm -rf nightly stable FILES/output

ci: check
	bash FILES/build_ipa.sh --variant all --clean

zip:
	bash scripts/create-devspace-zip.sh
