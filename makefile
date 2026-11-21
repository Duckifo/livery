deps/mini.test:
	mkdir -p deps
	git clone --filter=blob:none https://github.com/nvim-mini/mini.test $@

test: deps/mini.test
	nvim --headless --noplugin -u tests/minimal_init.lua -c "lua MiniTest.run()"
