CREATE VIEW v_vehicle_summary AS
SELECT 
    v.id as vehicle_id,
    v.vin,
    m.name as manufacturer,
    vm.model_name,
    v.model_year,
    v.initial_msrp,
    v.horsepower,
    v.transmission_type,
    v.fuel_type,
    vm.segment,
    vm.body_style
FROM vehicles v
JOIN vehicle_models vm ON v.model_id = vm.id
JOIN manufacturers m ON vm.manufacturer_id = m.id;

CREATE VIEW v_current_market_value AS
SELECT 
    mp.vehicle_id,
    vs.vin,
    vs.manufacturer,
    vs.model_name,
    vs.model_year,
    vs.segment,
    vs.fuel_type,
    vs.initial_msrp,
    mp.price_date,
    mp.mileage_km,
    mp.listing_price,
    mp.sale_price,
    mp.sold,
    mp.condition_rating,
    COALESCE(mp.sale_price, mp.listing_price) as current_value,
    vs.initial_msrp - COALESCE(mp.sale_price, mp.listing_price) as depreciation_amount,
    ROUND(((vs.initial_msrp - COALESCE(mp.sale_price, mp.listing_price)) / NULLIF(vs.initial_msrp, 0) * 100), 2) as depreciation_pct,
    EXTRACT(YEAR FROM AGE(mp.price_date, v.first_registration_date)) as vehicle_age_years
FROM market_prices mp
JOIN v_vehicle_summary vs ON mp.vehicle_id = vs.vehicle_id
JOIN vehicles v ON mp.vehicle_id = v.id
WHERE vs.initial_msrp IS NOT NULL AND vs.initial_msrp > 0;

CREATE MATERIALIZED VIEW mv_depreciation_by_manufacturer AS
SELECT 
    manufacturer,
    vehicle_age_years,
    COUNT(*) as sample_size,
    ROUND(AVG(depreciation_pct), 2) as avg_depreciation_pct,
    ROUND(STDDEV(depreciation_pct), 2) as stddev_depreciation_pct,
    ROUND(MIN(depreciation_pct), 2) as min_depreciation_pct,
    ROUND(MAX(depreciation_pct), 2) as max_depreciation_pct
FROM v_current_market_value
WHERE vehicle_age_years BETWEEN 1 AND 15
GROUP BY manufacturer, vehicle_age_years
ORDER BY manufacturer, vehicle_age_years;

CREATE INDEX idx_mv_depreciation_mfr ON mv_depreciation_by_manufacturer(manufacturer, vehicle_age_years);

CREATE VIEW v_best_value_retention AS
SELECT 
    manufacturer,
    ROUND(AVG(avg_depreciation_pct), 2) as avg_depreciation_5to10yr,
    ROUND(AVG(sample_size), 0) as avg_sample_size,
    RANK() OVER (ORDER BY AVG(avg_depreciation_pct) ASC) as retention_rank
FROM mv_depreciation_by_manufacturer
WHERE vehicle_age_years BETWEEN 5 AND 10
GROUP BY manufacturer
ORDER BY avg_depreciation_5to10yr ASC;

CREATE VIEW v_price_by_segment AS
SELECT 
    segment,
    COUNT(*) as vehicle_count,
    ROUND(AVG(listing_price), 2) as avg_listing_price,
    ROUND(AVG(mileage_km), 0) as avg_mileage,
    ROUND(AVG(depreciation_pct), 2) as avg_depreciation_pct
FROM v_current_market_value
WHERE sold = true
GROUP BY segment
ORDER BY avg_listing_price DESC;

CREATE VIEW v_fuel_type_analysis AS
SELECT 
    fuel_type,
    COUNT(*) as vehicle_count,
    ROUND(AVG(listing_price), 2) as avg_price,
    ROUND(AVG(mileage_km), 0) as avg_mileage,
    ROUND(AVG(depreciation_pct), 2) as avg_depreciation_pct
FROM v_current_market_value
WHERE sold = true
GROUP BY fuel_type
ORDER BY vehicle_count DESC;