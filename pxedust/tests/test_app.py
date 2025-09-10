import pytest
import sys, pathlib

# Ensure the pxedust module directory (parent of tests) is on sys.path for direct import of app.py
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from app import app as flask_app


@pytest.fixture
def client():
    flask_app.config.update(TESTING=True)
    return flask_app.test_client()


def test_missing_name(client):
    r = client.get('/')
    assert r.status_code == 400


def test_parse_key_value_colon(monkeypatch, client):
    class FakeRdata:
        def __init__(self, s):
            self.strings = [s.encode()]

    def fake_resolve(name, rtype):  # noqa: ARG001
        return [FakeRdata('foo:bar')]

    import dns.resolver  # type: ignore
    monkeypatch.setattr(dns.resolver, 'resolve', fake_resolve)
    r = client.get('/?name=example.com')
    assert r.status_code == 200
    assert 'Key: foo, Value: bar' in r.text


def test_parse_key_value_equal(monkeypatch, client):
    class FakeRdata:
        def __init__(self, s):
            self.strings = [s.encode()]

    def fake_resolve(name, rtype):  # noqa: ARG001
        return [FakeRdata('alpha=beta')]

    import dns.resolver  # type: ignore
    monkeypatch.setattr(dns.resolver, 'resolve', fake_resolve)
    r = client.get('/?name=example.com')
    assert r.status_code == 200
    assert 'Key: alpha, Value: beta' in r.text


def test_error_path(monkeypatch, client):
    def fake_resolve(name, rtype):  # noqa: ARG001
        raise Exception('boom')

    import dns.resolver  # type: ignore
    monkeypatch.setattr(dns.resolver, 'resolve', fake_resolve)
    r = client.get('/?name=example.com')
    assert r.status_code == 502
    assert 'Error:' in r.text