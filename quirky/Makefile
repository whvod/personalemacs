EMACS ?= emacs

test: test-el test-py

test-el:
	$(EMACS) -Q --batch -L . -l test/cursed-gotchi-test.el -l test/gojo-splash-test.el -f ert-run-tests-batch-and-exit

test-py:
	python3 -m unittest discover -s test -p 'test_*.py'

compile:
	$(EMACS) -Q --batch -L . --eval "(setq byte-compile-error-on-warn t)" \
	  -f batch-byte-compile cursed-gotchi.el gojo-splash.el
	rm -f *.elc

.PHONY: test test-el test-py compile
