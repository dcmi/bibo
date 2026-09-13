SRC := $(wildcard rdf/*.ttl) $(wildcard rdf/bibo/*.ttl)
JSONLD := $(SRC:rdf/%.ttl=rdf/%.jsonld)
NTRIPLES := $(SRC:rdf/%.ttl=rdf/%.nt)
RDFXML := $(SRC:rdf/%.ttl=rdf/%.rdf)

.DELETE_ON_ERROR:
.PHONY: all jsonld ntriples rdfxml

all: jsonld ntriples rdfxml

jsonld: $(JSONLD)
ntriples: $(NTRIPLES)
rdfxml: $(RDFXML)

$(JSONLD): rdf/%.jsonld: rdf/%.ttl
	gnarly --c14n $< -o jsonld > $@

$(NTRIPLES): rdf/%.nt: rdf/%.ttl
	gnarly --c14n $< -o nq | sort > $@

$(RDFXML): rdf/%.rdf: rdf/%.ttl
	gnarly --c14n $< -o rdf > $@
