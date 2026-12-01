SHELL := bash
.SHELLFLAGS := -o pipefail -c

SRC := rdf/bibo.ttl rdf/bibo/degrees.ttl rdf/bibo/status.ttl

TURTLE := $(SRC:rdf/%.ttl=docs/%.ttl)
JSONLD := $(SRC:rdf/%.ttl=docs/%.jsonld)
NTRIPLES := $(SRC:rdf/%.ttl=docs/%.nt)
RDFXML := $(SRC:rdf/%.ttl=docs/%.rdf)

JSON := $(JSONLD:docs/%.jsonld=docs/%.json)

.DELETE_ON_ERROR:
.PHONY: all turtle jsonld ntriples rdfxml html

all: turtle jsonld ntriples rdfxml html

turtle: $(TURTLE)
jsonld: $(JSONLD)
ntriples: $(NTRIPLES)
rdfxml: $(RDFXML)
html: docs/index.html docs/bibo/degrees.html docs/bibo/status.html

$(TURTLE): docs/%.ttl: rdf/%.ttl
	gnarly --c14n $< -o ttl > $@

$(JSONLD): docs/%.jsonld: rdf/%.ttl
	gnarly --c14n $< -o jsonld > $@

$(NTRIPLES): docs/%.nt: rdf/%.ttl
	gnarly --c14n $< -o nq | sort > $@

$(RDFXML): docs/%.rdf: rdf/%.ttl
	gnarly --c14n $< -o rdf > $@

$(JSON): docs/%.json: docs/%.ttl docs/context.jsonld
	trld $< -e -f -c docs/context.jsonld -o jsonld > $@

docs/index.html: docs/bibo.json docs/context.jsonld scripts/makedoc.py scripts/templates/*.html
	python scripts/makedoc.py $< "http://purl.org/ontology/bibo/" docs/context.jsonld > $@

docs/bibo/degrees.html: docs/bibo/degrees.json docs/context.jsonld scripts/makedoc.py scripts/templates/*.html
	python scripts/makedoc.py $< "http://purl.org/ontology/bibo/degrees/" docs/context.jsonld > $@

docs/bibo/status.html: docs/bibo/status.json docs/context.jsonld scripts/makedoc.py scripts/templates/*.html
	python scripts/makedoc.py $< "http://purl.org/ontology/bibo/status/" docs/context.jsonld > $@
