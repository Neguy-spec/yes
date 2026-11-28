.PHONY: help parse validate check build nightly stable verify clean ci zip fix safe-build extras

VALIDATE_BIN := /tmp/opencode/cfop-validate

help:
	@echo "cubething app build targets"
	@echo "  make parse      Parse-check every Swift source"
	@echo "  make validate   Validate all CFOP lesson algorithms"
	@echo "  make check      parse + validate"
	@echo "  make build      Build nightly + stable IPAs"
	@echo "  make nightly    Build nightly IPA only"
	@echo "  make stable     Build stable IPA only"
	@echo "  make verify     Verify existing IPAs and checksums"
	@echo "  make clean      Remove generated artifacts"
	@echo "  make ci         check + build both variants"
	@echo "  make extras     Regenerate COLL, ZBLS/ZBLL libraries and algorithm alternatives"
	@echo "  make zip        Rebuild ultimate-devspace.zip"
	@echo "  make fix        Apply repairs from the last failed build log"
	@echo "  make safe-build Build with automatic failure repair and retry"

extras:
	node Tools/generate-extras.js

parse:
	swiftc -parse FILES/*.swift

validate:
	@mkdir -p $(dir $(VALIDATE_BIN))
	swiftc FILES/cubeMoveRahh.swift FILES/cubeStateRahh.swift FILES/lessonsRahh.swift FILES/extraLessonsRahh.swift FILES/algorithmAlternativesRahh.swift FILES/zbAlgorithmsRahh.swift FILES/zblsCasesRahh.swift FILES/zbWalkthroughRahh.swift FILES/zbStepsRahh.swift FILES/chessPgnRahh.swift Tools/ValidateAlgorithms.swift -o $(VALIDATE_BIN)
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
	bash scripts/safe-build.sh --variant all --clean

zip:
	bash scripts/create-devspace-zip.sh

fix:
	@LOG=$$(ls -t .build-fix/logs/*.log 2>/dev/null | head -1); \
	if [ -z "$$LOG" ]; then echo "no build log found"; exit 1; fi; \
	python3 scripts/fix-build.py --apply --log "$$LOG" --report .build-fix/report.json

safe-build:
	bash scripts/safe-build.sh --variant all --clean
