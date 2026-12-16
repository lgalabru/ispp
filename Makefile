.PHONY: docker-build build build-local index site

docker-build:
	docker build -t ispp-spec-tools .

build:
	# Run as the host user so artifacts/ stays writable by the copy below on Linux.
	docker run --rm --user "$$(id -u):$$(id -g)" -e HOME=/tmp -v "$$(pwd)":/data ispp-spec-tools /data/scripts/gen.sh
	docker run --rm --user "$$(id -u):$$(id -g)" -e HOME=/tmp -v "$$(pwd)":/data ispp-spec-tools python3 /data/scripts/gen_index.py
	cp pages/index.html artifacts/index.html

build-local:
	./scripts/gen.sh
	$(MAKE) index

index:
	python3 scripts/gen_index.py
	cp pages/index.html artifacts/index.html

site:
	python3 -m http.server 8000 --bind 127.0.0.1 --directory artifacts
