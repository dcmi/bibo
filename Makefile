SRC := $(wildcard rdf/*.ttl) $(wildcard rdf/bibo/*.ttl)
TURTLE := $(SRC:rdf/%.ttl=docs/%.ttl)
JSONLD := $(SRC:rdf/%.ttl=docs/%.jsonld)
NTRIPLES := $(SRC:rdf/%.ttl=docs/%.nt)
RDFXML := $(SRC:rdf/%.ttl=docs/%.rdf)

.DELETE_ON_ERROR:
.PHONY: all turtle jsonld ntriples rdfxml

all: turtle jsonld ntriples rdfxml

turtle: $(TURTLE)
jsonld: $(JSONLD)
ntriples: $(NTRIPLES)
rdfxml: $(RDFXML)

$(TURTLE): docs/%.ttl: rdf/%.ttl
	gnarly --c14n $< -o ttl > $@

$(JSONLD): docs/%.jsonld: rdf/%.ttl
	gnarly --c14n $< -o jsonld > $@

$(NTRIPLES): docs/%.nt: rdf/%.ttl
	gnarly --c14n $< -o nq | sort > $@

$(RDFXML): docs/%.rdf: rdf/%.ttl
	gnarly --c14n $< -o rdf > $@
