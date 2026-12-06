CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE IF NOT EXISTS users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name TEXT NOT NULL, email TEXT UNIQUE NOT NULL,
 password_hash TEXT NOT NULL, role TEXT NOT NULL CHECK(role IN ('admin','dispatcher','driver','warehouse','customer')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS drivers (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id UUID REFERENCES users(id) ON DELETE SET NULL,
 name TEXT NOT NULL, phone TEXT, license_number TEXT UNIQUE, status TEXT NOT NULL DEFAULT 'available'
 CHECK(status IN ('available','on_trip','off_duty'))
);
CREATE TABLE IF NOT EXISTS vehicles (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), registration TEXT UNIQUE NOT NULL, model TEXT NOT NULL,
 capacity_kg NUMERIC(10,2) NOT NULL CHECK(capacity_kg > 0), status TEXT NOT NULL DEFAULT 'available'
 CHECK(status IN ('available','on_trip','maintenance')), odometer_km NUMERIC(12,2) DEFAULT 0
);
CREATE TABLE IF NOT EXISTS shipments (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), tracking_number TEXT UNIQUE NOT NULL,
 customer_name TEXT NOT NULL, customer_email TEXT, origin TEXT NOT NULL, destination TEXT NOT NULL,
 weight_kg NUMERIC(10,2) NOT NULL CHECK(weight_kg > 0), status TEXT NOT NULL DEFAULT 'created'
 CHECK(status IN ('created','allocated','picked_up','in_transit','out_for_delivery','delivered','delayed','cancelled')),
 expected_delivery TIMESTAMPTZ, driver_id UUID REFERENCES drivers(id), vehicle_id UUID REFERENCES vehicles(id),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS route_stops (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), shipment_id UUID REFERENCES shipments(id) ON DELETE CASCADE,
 sequence_no INT NOT NULL, address TEXT NOT NULL, latitude DOUBLE PRECISION, longitude DOUBLE PRECISION,
 window_start TIMESTAMPTZ, window_end TIMESTAMPTZ, UNIQUE(shipment_id, sequence_no)
);
CREATE TABLE IF NOT EXISTS tracking_events (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), event_key TEXT UNIQUE NOT NULL, shipment_id UUID NOT NULL REFERENCES shipments(id),
 driver_id UUID REFERENCES drivers(id), latitude DOUBLE PRECISION NOT NULL CHECK(latitude BETWEEN -90 AND 90),
 longitude DOUBLE PRECISION NOT NULL CHECK(longitude BETWEEN -180 AND 180), speed_kph NUMERIC(6,2),
 recorded_at TIMESTAMPTZ NOT NULL, received_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS tracking_shipment_time_idx ON tracking_events(shipment_id, recorded_at DESC);
CREATE TABLE IF NOT EXISTS assignments (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), shipment_id UUID UNIQUE NOT NULL REFERENCES shipments(id),
 driver_id UUID NOT NULL REFERENCES drivers(id), vehicle_id UUID NOT NULL REFERENCES vehicles(id),
 assigned_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS proof_of_delivery (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), shipment_id UUID UNIQUE NOT NULL REFERENCES shipments(id),
 receiver_name TEXT NOT NULL, note TEXT, proof_url TEXT, delivered_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS maintenance (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), vehicle_id UUID NOT NULL REFERENCES vehicles(id),
 description TEXT NOT NULL, due_date DATE, status TEXT NOT NULL DEFAULT 'scheduled'
 CHECK(status IN ('scheduled','in_progress','completed'))
);
CREATE TABLE IF NOT EXISTS notifications (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(), shipment_id UUID REFERENCES shipments(id),
 channel TEXT NOT NULL DEFAULT 'in_app', recipient TEXT NOT NULL, message TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'queued', created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
