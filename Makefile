.PHONY: all compile xref eunit ct dialyzer doc clean distclean generate

REBAR := rebar3

all: generate compile xref eunit

compile:
	@$(REBAR) compile

generate:
	@$(REBAR) get-deps
	@(cd _build/default/lib/erpcgen && $(REBAR) compile)
	(cd src && erl -noshell -pa ../_build/default/lib/erpcgen/ebin -eval 'erpcgen:file(pmap,    [xdrlib,clnt])' -s init stop)
	(cd src && erl -noshell -pa ../_build/default/lib/erpcgen/ebin -eval 'erpcgen:file(nfs_rpc, [xdrlib,clnt])' -s init stop)

xref:
	@$(REBAR) xref

eunit:
	@$(REBAR) eunit

ct:
	@$(REBAR) ct

dialyzer:
	@$(REBAR) dialyzer

doc:
	@$(REBAR) edoc

clean:
	@$(REBAR) clean

distclean:
	@rm -rf _build
	@rm -rf rebar.lock
