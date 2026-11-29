"""Endereço do banco vindo dos provedores de hospedagem."""
import pytest

from api.banco import normalizar_url


@pytest.mark.parametrize("entrada", [
    "postgres://u:s@host.neon.tech/db?sslmode=require",
    "postgresql://u:s@host.neon.tech/db?sslmode=require",
])
def test_url_do_provedor_ganha_o_driver_psycopg(entrada):
    assert normalizar_url(entrada) == "postgresql+psycopg://u:s@host.neon.tech/db?sslmode=require"


@pytest.mark.parametrize("entrada", [
    "postgresql+psycopg://u:s@localhost/db",
    "sqlite:///saida/historico.db",
])
def test_url_ja_completa_fica_igual(entrada):
    assert normalizar_url(entrada) == entrada
