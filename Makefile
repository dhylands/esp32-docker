# Makefile for docker image

DOCKER_IMAGE = dhylands/esp32
DOCKER_TAG = v6.1.1

build:
	docker build -t $(DOCKER_IMAGE):$(DOCKER_TAG) --progress=plain .

pull:
	docker pull $(DOCKER_IMAGE):$(DOCKER_TAG)

push:
	docker push $(DOCKER_IMAGE):$(DOCKER_TAG)

install:
	mkdir -p ~/bin
	ln -s $(realpath ./esp32) ~/bin/duino

run:
	./esp32
