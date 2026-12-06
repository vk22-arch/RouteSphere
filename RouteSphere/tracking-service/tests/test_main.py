from fastapi.testclient import TestClient
from app.main import app
client=TestClient(app)
def test_health(): assert client.get('/health').json()['status']=='ok'
def test_ingest_deduplicates():
    body={"event_key":"event-000001","shipment_id":"test-ship","latitude":9.9,"longitude":78.1,"recorded_at":"2026-01-01T10:00:00Z"}
    assert client.post('/events',json=body).json()['accepted'] is True
    assert client.post('/events',json=body).json()['duplicate'] is True
def test_invalid_coordinates():
    body={"event_key":"event-000002","shipment_id":"bad","latitude":200,"longitude":0,"recorded_at":"2026-01-01T10:00:00Z"}
    assert client.post('/events',json=body).status_code==422
def test_capacity_guard():
    body={"start_latitude":0,"start_longitude":0,"capacity_kg":10,"stops":[{"id":"A","latitude":1,"longitude":1,"demand_kg":11}]}
    assert client.post('/routes/optimize',json=body).status_code==422
