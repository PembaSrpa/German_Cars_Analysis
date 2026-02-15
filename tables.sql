CREATE TABLE manufacturers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    country VARCHAR(50) DEFAULT 'Germany',
    luxury_tier VARCHAR(20) CHECK (luxury_tier IN ('luxury', 'premium', 'mainstream')),
    founded_year INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vehicle_models (
    id SERIAL PRIMARY KEY,
    manufacturer_id INTEGER REFERENCES manufacturers(id),
    model_name VARCHAR(100) NOT NULL,
    segment VARCHAR(50),
    body_style VARCHAR(50),
    generation VARCHAR(50),
    production_start DATE,
    production_end DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vehicles (
    id SERIAL PRIMARY KEY,
    vin VARCHAR(17) UNIQUE NOT NULL,
    model_id INTEGER REFERENCES vehicle_models(id),
    model_year INTEGER NOT NULL,
    variant VARCHAR(100),
    engine_code VARCHAR(50),
    engine_displacement DECIMAL(3,1),
    horsepower INTEGER,
    torque_nm INTEGER,
    transmission_type VARCHAR(50),
    drivetrain VARCHAR(20),
    fuel_type VARCHAR(30),
    initial_msrp DECIMAL(10,2),
    production_date DATE,
    first_registration_date DATE,
    specifications JSONB,
    features TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE market_prices (
    id SERIAL PRIMARY KEY,
    vehicle_id INTEGER REFERENCES vehicles(id),
    price_date DATE NOT NULL,
    listing_price DECIMAL(10,2),
    sale_price DECIMAL(10,2),
    mileage_km INTEGER NOT NULL,
    condition_rating VARCHAR(20) CHECK (condition_rating IN ('excellent', 'good', 'fair', 'poor')),
    geographic_market VARCHAR(100),
    listing_type VARCHAR(20) CHECK (listing_type IN ('dealer', 'private', 'auction', 'certified_pre_owned')),
    days_on_market INTEGER,
    sold BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE maintenance_records (
    id SERIAL PRIMARY KEY,
    vehicle_id INTEGER REFERENCES vehicles(id),
    service_date DATE NOT NULL,
    mileage_km INTEGER NOT NULL,
    service_type VARCHAR(50) CHECK (service_type IN ('scheduled', 'repair', 'recall', 'inspection', 'modification')),
    service_category VARCHAR(50),
    description TEXT,
    labor_hours DECIMAL(5,2),
    labor_cost DECIMAL(10,2),
    parts_cost DECIMAL(10,2),
    total_cost DECIMAL(10,2) GENERATED ALWAYS AS (labor_cost + parts_cost) STORED,
    shop_type VARCHAR(30) CHECK (shop_type IN ('dealer', 'independent', 'specialist', 'diy')),
    warranty_covered BOOLEAN DEFAULT FALSE,
    diagnostic_codes JSONB,
    parts_replaced JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vehicles_vin ON vehicles(vin);
CREATE INDEX idx_vehicles_model_year ON vehicles(model_id, model_year);
CREATE INDEX idx_market_prices_vehicle_date ON market_prices(vehicle_id, price_date DESC);
CREATE INDEX idx_maintenance_vehicle_date ON maintenance_records(vehicle_id, service_date);

CREATE TABLE staging_cars (
    mileage INTEGER,
    make VARCHAR(100),
    model VARCHAR(100),
    fuel VARCHAR(50),
    gear VARCHAR(50),
    offerType VARCHAR(50),
    price DECIMAL(10,2),
    hp INTEGER,
    year INTEGER
);
