SHELL := /usr/bin/env bash

COMPOSE := docker compose
.DEFAULT_GOAL := help

.PHONY: help setup build up up-webui down restart reset test test-host test-core test-e2e logs ps seed clean

help:
	@echo "Comandos disponíveis:"
	@echo "  make setup       Verifica/prepara o host (SCTP, TUN e Docker)"
	@echo "  make build       Constrói as imagens Docker"
	@echo "  make up          Constrói e inicia o núcleo 5G"
	@echo "  make up-webui    Inicia o núcleo 5G com a WebUI"
	@echo "  make down        Para os containers (mantém os dados do MongoDB)"
	@echo "  make reset       Remove os containers e os dados do MongoDB, depois inicia tudo"
	@echo "  make restart     Reinicia os serviços"
	@echo "  make test        Executa toda a suíte de testes"
	@echo "  make test-host   Valida Docker, módulos e configuração do host"
	@echo "  make test-core   Valida banco, NRF, NF SBI, SCTP e UPF"
	@echo "  make test-e2e    Valida NG Setup, registro, PDU session e Internet"
	@echo "  make logs        Mostra os logs principais"
	@echo "  make ps          Lista o estado dos containers"
	@echo "  make seed        Cria/atualiza os assinantes de teste"
	@echo "  make clean       Remove containers, imagens locais e dados do laboratório"

setup:
	./scripts/host-setup.sh

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d --build

up-webui:
	$(COMPOSE) --profile webui up -d --build

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

reset:
	$(COMPOSE) down -v --remove-orphans
	$(COMPOSE) up -d --build

test:
	./scripts/test.sh

test-host:
	./scripts/test-host.sh

test-core:
	./scripts/test-core.sh

test-e2e:
	./scripts/test-e2e.sh

logs:
	$(COMPOSE) logs -f amf smf upf gnb ue

ps:
	$(COMPOSE) ps

seed:
	$(COMPOSE) up seed

clean:
	$(COMPOSE) down -v --remove-orphans
	docker image rm open5gs-core:local ueransim:local open5gs-webui:local 2>/dev/null || true
