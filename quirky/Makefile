EMACS ?= emacs

test:
	$(EMACS) -Q --batch -L . -l test/cursed-gotchi-test.el -f ert-run-tests-batch-and-exit

compile:
	$(EMACS) -Q --batch -L . --eval "(setq byte-compile-error-on-warn t)" \
	  -f batch-byte-compile cursed-gotchi.el
	rm -f *.elc

.PHONY: test compile
