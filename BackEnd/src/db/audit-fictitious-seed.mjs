import 'dotenv/config';
import pg from 'pg';

const pool = new pg.Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: { rejectUnauthorized: false },
});

try {
  const { rows: tables } = await pool.query(
    `SELECT table_name FROM information_schema.tables
      WHERE table_schema = current_schema() AND table_type = 'BASE TABLE'
      ORDER BY table_name`
  );
  const { rows: foreignKeys } = await pool.query(
    `SELECT tc.table_name, kcu.column_name, ccu.table_name AS referenced_table,
            ccu.column_name AS referenced_column
       FROM information_schema.table_constraints tc
       JOIN information_schema.key_column_usage kcu
         ON tc.constraint_name = kcu.constraint_name AND tc.table_schema = kcu.table_schema
       JOIN information_schema.constraint_column_usage ccu
         ON ccu.constraint_name = tc.constraint_name AND ccu.table_schema = tc.table_schema
      WHERE tc.constraint_type = 'FOREIGN KEY' AND tc.table_schema = current_schema()
      ORDER BY tc.table_name, kcu.column_name`
  );
  const counts = {};
  for (const { table_name: tableName } of tables) {
    const { rows } = await pool.query(`SELECT COUNT(*)::int AS count FROM public."${tableName}"`);
    counts[tableName] = rows[0].count;
  }
  console.log(JSON.stringify({ tables: tables.map(({ table_name }) => table_name), foreignKeys, counts }, null, 2));
} finally {
  await pool.end();
}
