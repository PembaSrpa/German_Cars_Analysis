SELECT COUNT(*) FROM staging_cars;

SELECT * FROM staging_cars LIMIT 10;

SELECT COUNT(*) FROM staging_cars WHERE model IS NOT NULL;

SELECT COUNT(*) FROM manufacturers;

SELECT DISTINCT make FROM staging_cars LIMIT 20;