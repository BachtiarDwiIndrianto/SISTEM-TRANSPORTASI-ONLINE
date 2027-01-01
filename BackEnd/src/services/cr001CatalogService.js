export async function listFoodMerchants({ db, req }) {
  const { page = 1, limit = 20 } = req.validated?.query ?? {};
  const offset = (page - 1) * limit;
  const [rows] = await db.query(
    `SELECT m.id, m.name,
            COUNT(mi.id) FILTER (WHERE mi.is_available = TRUE AND mi.price > 0 AND mi.price = TRUNC(mi.price)) AS available_menu_count,
            MIN(mi.price) FILTER (WHERE mi.is_available = TRUE AND mi.price > 0 AND mi.price = TRUNC(mi.price)) AS lowest_price
       FROM merchants m
       JOIN menu_items mi ON mi.merchant_id = m.id
      WHERE m.is_active_for_new_orders = TRUE
      GROUP BY m.id
      HAVING COUNT(mi.id) FILTER (WHERE mi.is_available = TRUE AND mi.price > 0 AND mi.price = TRUNC(mi.price)) > 0
      ORDER BY m.name, m.id
      LIMIT $1 OFFSET $2`,
    [limit, offset]
  );
  const [[countRows]] = await db.query(
    `SELECT COUNT(*) AS total FROM (
       SELECT m.id FROM merchants m JOIN menu_items mi ON mi.merchant_id = m.id
        WHERE m.is_active_for_new_orders = TRUE AND mi.is_available = TRUE AND mi.price > 0 AND mi.price = TRUNC(mi.price)
        GROUP BY m.id
     ) active_merchants`
  );
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      name: row.name,
      category: 'Restoran',
      description: 'Merchant aktif. Informasi kategori belum dikelola di portal Admin.',
      lowestMenuPrice: row.lowest_price == null ? null : Math.round(Number(row.lowest_price)),
      availableMenuCount: Number(row.available_menu_count),
    })),
    meta: { page, limit, total: Number(countRows?.total ?? 0) },
  };
}

export async function listFoodMerchantMenu({ db, req }) {
  const merchantId = req.params.merchantId;
  const { page = 1, limit = 100 } = req.validated?.query ?? {};
  const [merchantRows] = await db.query(
    `SELECT id, name FROM merchants WHERE id = $1 AND is_active_for_new_orders = TRUE LIMIT 1`,
    [merchantId]
  );
  if (!merchantRows[0]) return { data: [], meta: { page, limit, total: 0 } };
  const [rows] = await db.query(
    `SELECT id, name, price FROM menu_items
      WHERE merchant_id = $1 AND is_available = TRUE AND price > 0 AND price = TRUNC(price)
      ORDER BY name, id LIMIT $2 OFFSET $3`,
    [merchantId, limit, (page - 1) * limit]
  );
  const [[countRows]] = await db.query(
    `SELECT COUNT(*) AS total FROM menu_items
      WHERE merchant_id = $1 AND is_available = TRUE AND price > 0 AND price = TRUNC(price)`,
    [merchantId]
  );
  return {
    data: rows.map((row) => ({
      id: String(row.id),
      merchantId: String(merchantId),
      name: row.name,
      description: '',
      price: Math.round(Number(row.price)),
      currency: 'IDR',
    })),
    meta: { page, limit, total: Number(countRows?.total ?? 0), merchantName: merchantRows[0].name },
  };
}
