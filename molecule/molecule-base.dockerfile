# https://quay.io/repository/podman/stable?tab=tags
ARG BASE_IMAGE=quay.io/podman/stable:v6.2.1

FROM ${BASE_IMAGE} AS base

# https://github.com/astral-sh/uv/pkgs/container/uv
ARG UV_VERSION=0.14
ARG UV_PYTHON_VERSION=3.15

COPY --from=ghcr.io/astral-sh/uv:${UV_VERSION} /uv /usr/local/bin/uv

RUN dnf -y install make python3 && dnf clean all

COPY molecule/requirements-dev.txt /tmp/requirements-dev.txt
ENV UV_PYTHON_INSTALL_DIR=/opt/uv-python
RUN uv python install ${UV_PYTHON_VERSION} && \
	uv venv --python ${UV_PYTHON_VERSION} --python-preference only-managed /opt/venv && \
	uv pip install --python /opt/venv/bin/python -r /tmp/requirements-dev.txt

ENV PATH="/opt/venv/bin:${PATH}" \
	ANSIBLE_HOME=/work/.ansible \
	XDG_CACHE_HOME=/work/.cache

USER podman
WORKDIR /work
