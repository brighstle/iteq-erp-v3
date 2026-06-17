using Npgsql;
var cs = "Host=localhost;Port=5432;Username=postgres;Password=@Paulmaina1;Database=iteq_erp_v3";
await using var conn = new NpgsqlConnection(cs);
await conn.OpenAsync();
const string sql = """
SELECT r.name AS route, ls.sheet_number, ls.status,
       COUNT(DISTINCT dbi.sales_order_id) AS batch_orders,
       COUNT(DISTINCT lss.sales_order_id) AS sheet_stops,
       (SELECT COUNT(*) FROM sales_orders so
         WHERE so.route_id = db.route_id AND so.order_type='order'
           AND so.status IN ('confirmed','picked','staged')
           AND (so.delivery_date IS NULL OR so.delivery_date::date = db.delivery_date::date)) AS route_confirmed
FROM loading_sheets ls
JOIN dispatch_batches db ON db.id = ls.dispatch_batch_id
JOIN routes r ON r.id = db.route_id
LEFT JOIN dispatch_batch_items dbi ON dbi.dispatch_batch_id = db.id
LEFT JOIN loading_sheet_stops lss ON lss.loading_sheet_id = ls.id
WHERE ls.status = 'draft'
GROUP BY r.name, ls.sheet_number, ls.status, db.id, db.route_id, db.delivery_date
ORDER BY r.name;
""";
await using var cmd = new NpgsqlCommand(sql, conn);
await using var r = await cmd.ExecuteReaderAsync();
while (await r.ReadAsync())
    Console.WriteLine($"{r.GetString(0)} | {r.GetString(1)} | {r.GetString(2)} | batch={r.GetInt32(3)} stops={r.GetInt32(4)} route_orders={r.GetInt64(5)}");
