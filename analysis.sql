-- Which German brands hold values best?
SELECT * FROM v_best_value_retention
WHERE manufacturer IN ('BMW', 'Mercedes-Benz', 'Audi', 'Volkswagen', 'Porsche', 'Opel')
LIMIT 10;

-- Depreciation by fuel type
SELECT * FROM v_fuel_type_analysis;

-- Most expensive segments
SELECT * FROM v_price_by_segment;

-- BMW vs Mercedes vs Audi depreciation over time
SELECT 
    manufacturer,
    vehicle_age_years,
    avg_depreciation_pct,
    sample_size
FROM mv_depreciation_by_manufacturer
WHERE manufacturer IN ('BMW', 'Mercedes-Benz', 'Audi')
    AND vehicle_age_years BETWEEN 1 AND 10
ORDER BY vehicle_age_years, manufacturer;

-- Diesel Efficiency
SELECT 
    fuel_type,
    COUNT(*) as cars,
    ROUND(AVG(listing_price), 0) as avg_price,
    ROUND(AVG(mileage_km), 0) as avg_mileage,
    ROUND(AVG(mileage_km) / AVG(listing_price), 2) as km_per_euro
FROM v_current_market_value
WHERE sold = true
GROUP BY fuel_type
ORDER BY km_per_euro DESC;

-- SUV Premium Analysis
SELECT 
    manufacturer,
    segment,
    COUNT(*) as vehicle_count,
    ROUND(AVG(listing_price), 0) as avg_price
FROM v_current_market_value
WHERE segment LIKE '%suv%' 
    AND sold = true
    AND manufacturer IN ('BMW', 'Mercedes-Benz', 'Audi', 'Volkswagen')
GROUP BY manufacturer, segment
ORDER BY avg_price DESC;

-- Diesel vs Gasoline
SELECT 
    manufacturer,
    fuel_type,
    COUNT(*) as cars,
    ROUND(AVG(listing_price), 0) as avg_price,
    ROUND(AVG(mileage_km), 0) as avg_mileage,
    ROUND(AVG(depreciation_pct), 1) as avg_depreciation
FROM v_current_market_value
WHERE manufacturer IN ('BMW', 'Mercedes-Benz', 'Audi')
    AND fuel_type IN ('diesel', 'gasoline')
    AND sold = true
GROUP BY manufacturer, fuel_type
ORDER BY manufacturer, fuel_type;

-- VolksWagen's SUV Dominance
SELECT 
    manufacturer,
    COUNT(*) as total_suvs,
    ROUND(AVG(listing_price), 0) as avg_price,
    ROUND(AVG(mileage_km), 0) as avg_mileage,
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () as market_share_pct
FROM v_current_market_value
WHERE segment LIKE '%suv%'
    AND sold = true
GROUP BY manufacturer
ORDER BY total_suvs DESC
LIMIT 10;