PORT     ?= 8888
THREADS  ?= 0
PERCENT  ?= 80

.PHONY: setup start simulate stress-cpu stress-mem clean

setup:
	./setup.sh

start:
	./scripts/start.sh $(PORT)

simulate:
	./scripts/traffic-simulator.sh $(PORT)

stress-cpu:
	./scripts/stress-cpu.sh $(THREADS)

stress-mem:
	./scripts/stress-memory.sh $(PERCENT)

clean:
	./mvnw clean -q
