IMG ?= capshop/api:1.0

scan:
	./scripts/trivy.sh $(IMG) --severity HIGH,CRITICAL --ignorefile .trivyignore

gate:
	./scripts/scan_gate.sh $(IMG)

sbom:
	./scripts/trivy.sh $(IMG) --format spdx-json --output /dev/stdout > sbom-api.spdx.json
