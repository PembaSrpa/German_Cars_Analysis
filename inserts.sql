INSERT INTO manufacturers (name, country, luxury_tier, founded_year)
SELECT DISTINCT 
    make,
    CASE 
        WHEN make IN ('BMW', 'Mercedes-Benz', 'Audi', 'Volkswagen', 'Porsche', 'Opel') THEN 'Germany'
        WHEN make IN ('Renault', 'Peugeot', 'Citroën') THEN 'France'
        WHEN make IN ('SEAT') THEN 'Spain'
        WHEN make IN ('Toyota', 'Mazda', 'Honda', 'Nissan') THEN 'Japan'
        WHEN make IN ('Ford', 'Chevrolet', 'Dodge', 'RAM') THEN 'USA'
        WHEN make IN ('Skoda', 'Dacia') THEN 'Czech Republic'
        ELSE 'Other'
    END as country,
    CASE 
        WHEN make IN ('BMW', 'Mercedes-Benz', 'Porsche', 'Bentley', 'Maserati', 'McLaren', 'Alpina') THEN 'luxury'
        WHEN make IN ('Audi', 'Volkswagen', 'Volvo', 'Infiniti', 'MINI') THEN 'premium'
        ELSE 'mainstream'
    END as luxury_tier,
    CASE 
        WHEN make = 'BMW' THEN 1916
        WHEN make = 'Mercedes-Benz' THEN 1926
        WHEN make = 'Audi' THEN 1909
        WHEN make = 'Volkswagen' THEN 1937
        WHEN make = 'Porsche' THEN 1931
        WHEN make = 'Opel' THEN 1862
        WHEN make = 'Ford' THEN 1903
        WHEN make = 'Toyota' THEN 1937
        WHEN make = 'Peugeot' THEN 1810
        ELSE NULL
    END as founded_year
FROM staging_cars
WHERE make IS NOT NULL;

SELECT COUNT(*) FROM manufacturers;

INSERT INTO vehicle_models (manufacturer_id, model_name, segment, body_style)
SELECT DISTINCT 
    m.id,
    sc.model,
    CASE 
        WHEN sc.model IN ('3 Series', '316', '318', '320', 'C-Class', 'A4') THEN 'compact_luxury_sedan'
        WHEN sc.model IN ('5 Series', 'E-Class', 'A6') THEN 'midsize_luxury_sedan'
        WHEN sc.model IN ('X3', 'X5', 'GLC', 'Q5', 'Cayenne') THEN 'luxury_suv'
        WHEN sc.model IN ('Golf', 'Polo', 'Corsa', 'Megane', '308') THEN 'compact'
        WHEN sc.model IN ('Passat', 'Mondeo', 'Insignia') THEN 'midsize'
        WHEN sc.model IN ('Tiguan', 'Qashqai', 'Scenic', 'Zafira') THEN 'compact_suv'
        ELSE 'other'
    END as segment,
    CASE 
        WHEN sc.model IN ('Golf', 'Polo', 'Corsa', 'Megane', '308', 'Auris') THEN 'hatchback'
        WHEN sc.model IN ('3 Series', '316', '318', '320', 'C-Class', 'A4', 'Passat') THEN 'sedan'
        WHEN sc.model IN ('X3', 'X5', 'GLC', 'Q5', 'Tiguan', 'Qashqai', 'Scenic', 'Zafira') THEN 'suv'
        ELSE 'other'
    END as body_style
FROM staging_cars sc
JOIN manufacturers m ON sc.make = m.name
WHERE sc.model IS NOT NULL;

SELECT COUNT(*) FROM vehicle_models;

INSERT INTO vehicles (
    vin, 
    model_id, 
    model_year, 
    horsepower, 
    transmission_type, 
    fuel_type, 
    first_registration_date
)
SELECT 
    'VIN' || LPAD(ROW_NUMBER() OVER (ORDER BY sc.make, sc.model, sc.year, sc.price)::TEXT, 14, '0') as vin,
    vm.id as model_id,
    sc.year as model_year,
    sc.hp as horsepower,
    CASE 
        WHEN sc.gear = 'Manual' THEN 'manual'
        WHEN sc.gear = 'Automatic' THEN 'automatic'
        ELSE 'other'
    END as transmission_type,
    CASE 
        WHEN sc.fuel = 'Gasoline' THEN 'gasoline'
        WHEN sc.fuel = 'Diesel' THEN 'diesel'
        WHEN sc.fuel = 'Electric' THEN 'electric'
        WHEN sc.fuel = 'Electric/Gasoline' THEN 'hybrid'
        ELSE 'other'
    END as fuel_type,
    MAKE_DATE(sc.year, 1, 1) + (random() * 365)::INTEGER * INTERVAL '1 day' as first_registration_date
FROM staging_cars sc
JOIN manufacturers m ON sc.make = m.name
JOIN vehicle_models vm ON vm.manufacturer_id = m.id AND vm.model_name = sc.model
WHERE sc.model IS NOT NULL;

SELECT COUNT(*) FROM vehicles;

INSERT INTO market_prices (
    vehicle_id,
    price_date,
    listing_price,
    mileage_km,
    condition_rating,
    listing_type,
    sold
)
SELECT 
    v.id as vehicle_id,
    CURRENT_DATE - (random() * 365)::INTEGER * INTERVAL '1 day' as price_date,
    sc.price as listing_price,
    sc.mileage as mileage_km,
    CASE 
        WHEN sc.mileage < 50000 THEN 'excellent'
        WHEN sc.mileage < 100000 THEN 'good'
        WHEN sc.mileage < 150000 THEN 'fair'
        ELSE 'poor'
    END as condition_rating,
    'private' as listing_type,
    random() > 0.3 as sold
FROM staging_cars sc
JOIN manufacturers m ON sc.make = m.name
JOIN vehicle_models vm ON vm.manufacturer_id = m.id AND vm.model_name = sc.model
JOIN vehicles v ON v.model_id = vm.id 
    AND v.model_year = sc.year 
    AND v.horsepower = sc.hp
WHERE sc.model IS NOT NULL;

SELECT COUNT(*) FROM market_prices;