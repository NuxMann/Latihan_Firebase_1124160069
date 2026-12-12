from flask import Blueprint

from prodi import PRODI_LIST
from responses import ok

bp = Blueprint("prodi", __name__)


@bp.get("/api/prodi-list")
def get_prodi_list():
    return ok(
        PRODI_LIST,
        "Daftar program studi berhasil diambil"
    )