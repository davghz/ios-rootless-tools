TOOLS := $(sort $(notdir $(patsubst %/,%,$(dir $(wildcard tools/*/build.sh)))))
.PHONY: all debs list $(TOOLS)
all debs: $(TOOLS)
list:
	@printf '%s\n' $(TOOLS)
$(TOOLS):
	@if test -f tools/$@/recipe.sh; then bash scripts/build.sh tools/$@; else /bin/sh tools/$@/build.sh; fi
