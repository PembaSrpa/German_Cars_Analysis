UPDATE vehicles v
SET initial_msrp = (
    SELECT mp.listing_price * 2.0
    FROM market_prices mp
    WHERE mp.vehicle_id = v.id
    LIMIT 1
);

UPDATE market_prices
SET sale_price = listing_price * (0.85 + random() * 0.15)
WHERE sold = true;

SELECT 
    'Manufacturers' as table_name, 
    COUNT(*) as row_count 
FROM manufacturers
UNION ALL
SELECT 'Vehicle Models', COUNT(*) FROM vehicle_models
UNION ALL
SELECT 'Vehicles', COUNT(*) FROM vehicles
UNION ALL
SELECT 'Market Prices', COUNT(*) FROM market_prices;