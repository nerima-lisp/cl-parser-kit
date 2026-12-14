(in-package :cl-parser-kit/test)

(defparameter *dsl-sample-source*
  "if $value /* note */ \"ok\" ; trailing comment
if?")

(defparameter *diagnostic-sample-source* "foo + bar")

(defparameter *document-required-snippets*
  '(("README.org"
     "run-tests.lisp"
     "nix flake check"
     "nix develop"
     "docs/src/"
     "nerima-lisp.github.io/cl-parser-kit")
    ("docs/src/project/development.org"
     "run-tests.lisp"
     "scripts/run-compile-check.lisp"
     "scripts/run-coverage.lisp"
     "scripts/run-examples.lisp"
     "scripts/run-implementation-smoke.sh"
     "nix flake check"
     "nix run .#test"
     "nix fmt"
     "CL_PARSER_KIT_CL_WEAVE_ROOT"
     "it-property")
    ("docs/src/reference/compatibility.org"
     "290 symbols"
     "t/api-surface-test.lisp"
     "leading =%="
     "resource-limit defaults"
     "style-warning")
    ("docs/src/project/roadmap.org"
     "nix flake check"
     "coverage")
    ("docs/src/reference/api.org/recommended-entry-points"
     "* Recommended Entry Points"
     "* Quick Start Surface"
     "parsing-patterns.org"
     "tokenize source with =make-tokenizer= and =tokenize-string="
     "For comma-separated or bracketed forms, start with =sep-by=, =sep-by1="
     "start with =chainl1= or =chainr1=; pair them with =operator-parser="
     "use =make-ast-node= or =make-cst-node= to shape downstream data"
     "use =ast-node->sexp= or =cst-node->sexp=")
    ("docs/src/guide/parsing-patterns.org"
     "* Start With The Smallest Stable Layer"
     "Prefer Sequence Helpers Over Manual Delimiter Loops"
     "Use =delimited-sep-by= or =delimited-sep-by1="
     "=sep-end-by= / =sep-end-by1= keep that same committed-item rule"
     "Use =type-token-text= or =type-token-value="
     "=alt= returns the farthest branch failure"
     "Move to Pratt parsing when you need:"
     "Replace hand-written delimiter plumbing with =preceded-by=")
    ("docs/src/reference/api.org/canonical-entry-points"
     "* Parser Entry Points"
     "=parse-tokens="
     "=parse-all="
     "=parse-source="
     "=parse-pratt="
     "=parse-pratt-source="
     "End-to-end entry points intentionally stay small"))
  "Per-document required-snippet fixture table for DOCUMENT-REQUIRED-SNIPPETS.")

(defun document-required-snippets (document)
  (or (cdr (assoc document *document-required-snippets* :test #'string=))
      (error "Unknown document snippet contract: ~S" document)))

(defparameter *published-documents*
  '("README.org"
    "docs/src/index.org"
    "docs/src/getting-started.org"
    "docs/src/guide/core-concepts.org"
    "docs/src/guide/recipes.org"
    "docs/src/guide/parsing-patterns.org"
    "docs/src/guide/diagnostics.org"
    "docs/src/guide/examples.org"
    "docs/src/reference/api.org"
    "docs/src/reference/compatibility.org"
    "docs/src/reference/architecture.org"
    "docs/src/project/development.org"
    "docs/src/project/roadmap.org")
  "Every Org document this repository publishes, in nav order.")
