from __future__ import annotations

from typing import TYPE_CHECKING

from setuptools import setup
from setuptools_scm.version import get_local_dirty_tag

if TYPE_CHECKING:
    from typing import Any
    from setuptools_scm import ScmVersion

def _clean_scheme(version: ScmVersion) -> str:
    if version.dirty:
        return get_local_dirty_tag(version)
    return '+dud'

def _clean_version(*args: Any, **kwargs: Any,):
    _ = args, kwargs,
    return {'local_scheme':   _clean_scheme,}

if __name__ == "__main__":
    setup(use_scm_version=_clean_version,)
