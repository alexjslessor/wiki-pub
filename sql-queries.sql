SELECT *
FROM pg_stats
WHERE tablename = 'daily_aqi'
AND attname = 'category';
---
