.PHONY = venv help wheel clean clean-egg clean-build clean-wheel clean-venv
.DEFAULT_GOAL := help

VENV_DIR     := .venv
GRACE_PERIOD := 5
_INTPTR      := ${VENV_DIR}/bin/python3

help:
	@printf "Basic commands:" 1>&2;
	@printf "\n- venv\n\tCreate a venv at '${VENV_DIR}'" 1>&2;
	@printf "\n- wheel\n\tCreate a wheel file at dist/" 1>&2;
	@printf "\n- clean:\n\tClean build artifacts and removes '${VENV_DIR}'" 1>&2;
	@printf "\n- help:\n\tGives this output\n" 1>&2;

${_INTPTR}:
	/usr/bin/env python3 -m venv "${VENV_DIR}" 1>&2;

${VENV_DIR}/state/.build_deps: ${_INTPTR}
	@mkdir -p "${VENV_DIR}/state" 1>&2;
	@"${_INTPTR}" -m pip install \
	        --upgrade           \
	    pip                     \
	    wheel                   \
	    setuptools              \
	    setuptools-scm 1>&2;
	@touch "${VENV_DIR}/state/.build_deps" 1>&2;

venv: ${VENV_DIR}/bin/python3
	@echo "Created a venv, at '${VENV_DIR}'" 1>&2;
	@echo "source '${VENV_DIR}/bin/activate'";

${VENV_DIR}/state/onnxruntime.whl: ${VENV_DIR}/state/.build_deps
	@"${_INTPTR}" -m pip wheel              \
	        --wheel-dir="${PWD}/dist"       \
	        --no-deps                       \
	    "${PWD}" 1>&2;
	@ln -s `realpath dist/onnxruntime*.whl` \
		"${VENV_DIR}/state/onnxruntime.whl" 1>&2;

wheel: ${VENV_DIR}/state/onnxruntime.whl
	@realpath dist/onnxruntime*.whl;

install: ${VENV_DIR}/state/onnxruntime.whl
	@echo "Installing at interpreter: '$$(which python3)'" 1>&2;
	@echo "ctrl+c within '${GRACE_PERIOD}' seconds to cancel..." 1>&2;
	@sleep ${GRACE_PERIOD};
	@/usr/bin/env python3 -m pip install    \
  	        --no-index                      \
	        --find-links=dist/              \
	    onnxruntime 1>&2;

clean-egg:
	@rm -rf ./*.egg-info 1>&2;

clean-build: clean-egg
	@rm -rf "./build/" 1>&2;

clean-wheel:
	@rm -rf "${VENV_DIR}/state/onnxruntime.whl"
	@rm -rf "./dist/" 1>&2;

clean-venv:
	@rm -rf "${VENV_DIR}" 1>&2;

clean: clean-wheel clean-build clean-egg clean-venv

