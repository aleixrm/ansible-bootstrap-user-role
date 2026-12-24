DEV_IMAGE ?= ansible-bootstrap-user-molecule:local
DEV_STORAGE ?= ansible-bootstrap-user-molecule-storage
DEV_RUN = podman run --rm $(DEV_RUN_FLAGS) \
	--userns=keep-id:uid=1000,gid=1000 \
	--user podman \
	--security-opt label=disable \
	--device /dev/fuse \
	-v "$(CURDIR)":/work \
	-v $(DEV_STORAGE):/home/podman/.local/share/containers \
	$(DEV_IMAGE)

.PHONY: deps lint test build shell clean _deps _lint _test

# Host entry points: tools and dependencies run inside the development container.
deps: build
	$(DEV_RUN) make _deps

lint: build
	$(DEV_RUN) make _lint

test: build
	$(DEV_RUN) make _test

build:
	podman build -t $(DEV_IMAGE) -f molecule/molecule-base.dockerfile .

shell: DEV_RUN_FLAGS = -it
shell: build
	$(DEV_RUN) bash

# Explicitly removes the nested Podman storage and development image.
clean:
	-podman volume rm $(DEV_STORAGE)
	-podman rmi $(DEV_IMAGE)

# Internal targets, called only inside the development container.
_deps:
	ansible-galaxy collection install -r requirements.yaml -p /work/.ansible/collections
	ansible-galaxy collection install -r molecule/requirements.yaml -p /work/.ansible/collections

_lint: _deps
	ansible-lint

_test: _deps
	molecule test
