import json
from pathlib import Path
from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter


BASE_DIR = Path(__file__).resolve().parent
DATA_PATH = BASE_DIR / "data_mentah.json"
EXCEL_PATH = BASE_DIR / "Perhitungan_SAW_Transportasi.xlsx"


def hitung_saw(alternatives, criteria):
    """Hitung normalisasi R, terbobot W*R, nilai preferensi V, dan peringkat SAW."""
    if not alternatives or not criteria:
        return []

    maxima = {
        c["key"]: max(float(item["values"][c["key"]]) for item in alternatives)
        for c in criteria
    }
    minima = {
        c["key"]: min(float(item["values"][c["key"]]) for item in alternatives)
        for c in criteria
    }

    results = []
    for item in alternatives:
        norm = {}
        weighted = {}
        score = 0.0
        for c in criteria:
            k = c["key"]
            val = float(item["values"][k])
            if c["type"] == "cost":
                r = (1.0 if minima[k] == 0 else 0.0) if val == 0 else (minima[k] / val)
            else:
                r = 1.0 if maxima[k] == 0 else (val / maxima[k])
            w = r * float(c["weight"])
            norm[k] = round(r, 4)
            weighted[k] = round(w, 4)
            score += w

        results.append(
            {
                "name": item["name"],
                "values": item["values"],
                "normalized": norm,
                "weighted": weighted,
                "score": round(score, 6),
            }
        )

    results.sort(key=lambda x: (-x["score"], x["name"]))
    for idx, row in enumerate(results, start=1):
        row["rank"] = idx
        row["label"] = f"Peringkat {idx}" if idx <= 3 else "-"
    return results


def style_header(cell, fill_hex="1E3A5F"):
    cell.font = Font(bold=True, color="FFFFFF", size=10)
    cell.fill = PatternFill("solid", fgColor=fill_hex)
    cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)


def apply_border(ws, min_row, max_row, min_col, max_col):
    thin = Side(style="thin", color="CBD5E1")
    border = Border(left=thin, right=thin, top=thin, bottom=thin)
    for row in ws.iter_rows(min_row=min_row, max_row=max_row, min_col=min_col, max_col=max_col):
        for cell in row:
            cell.border = border


def build_saw_sheet(wb, sheet_name, title, criteria, alternatives):
    ws = wb.create_sheet(title=sheet_name)
    num_c = len(criteria)
    num_a = len(alternatives)

    # Judul Sheet
    ws["A1"] = title
    ws["A1"].font = Font(bold=True, size=13, color="0F172A")

    # 1. Tabel Kriteria & Bobot (mulai baris 3)
    crit_header_row = 3
    ws.cell(row=crit_header_row, column=1, value="Kriteria")
    ws.cell(row=crit_header_row, column=2, value="Jenis")
    ws.cell(row=crit_header_row, column=3, value="Bobot")
    ws.cell(row=crit_header_row, column=4, value="Nilai Max")
    ws.cell(row=crit_header_row, column=5, value="Nilai Min")
    for col in range(1, 6):
        style_header(ws.cell(row=crit_header_row, column=col))

    # Tentukan posisi tabel Data Mentah agar rumus MAX/MIN bisa mereferensikannya
    raw_title_row = crit_header_row + num_c + 2
    raw_header_row = raw_title_row + 1
    raw_start_row = raw_header_row + 1
    raw_end_row = raw_start_row + num_a - 1

    for idx, c in enumerate(criteria):
        r = crit_header_row + 1 + idx
        col_letter = get_column_letter(2 + idx)
        ws.cell(row=r, column=1, value=c["label"])
        ws.cell(row=r, column=2, value="Cost" if c["type"] == "cost" else "Benefit")
        w_cell = ws.cell(row=r, column=3, value=float(c["weight"]))
        w_cell.number_format = "0.00"
        max_cell = ws.cell(row=r, column=4, value=f"=MAX({col_letter}{raw_start_row}:{col_letter}{raw_end_row})")
        max_cell.number_format = "0.00"
        min_cell = ws.cell(row=r, column=5, value=f"=MIN({col_letter}{raw_start_row}:{col_letter}{raw_end_row})")
        min_cell.number_format = "0.00"

    apply_border(ws, crit_header_row, crit_header_row + num_c, 1, 5)

    # 2. Tabel Data Mentah
    ws.cell(row=raw_title_row, column=1, value="1. Data Mentah (Pra-SAW)").font = Font(bold=True, size=11)
    ws.cell(row=raw_header_row, column=1, value="Alternatif")
    style_header(ws.cell(row=raw_header_row, column=1))
    for idx, c in enumerate(criteria):
        cell = ws.cell(row=raw_header_row, column=2 + idx, value=c["label"])
        style_header(cell)

    for a_idx, item in enumerate(alternatives):
        r = raw_start_row + a_idx
        ws.cell(row=r, column=1, value=item["name"])
        for c_idx, c in enumerate(criteria):
            val = item["values"].get(c["key"])
            cell = ws.cell(row=r, column=2 + c_idx, value=0 if val is None else float(val))
            cell.number_format = "#,##0.00"

    apply_border(ws, raw_header_row, raw_end_row, 1, 1 + num_c)

    # 3. Tabel Matriks Normalisasi (R)
    norm_title_row = raw_end_row + 2
    norm_header_row = norm_title_row + 1
    norm_start_row = norm_header_row + 1
    norm_end_row = norm_start_row + num_a - 1

    ws.cell(row=norm_title_row, column=1, value="2. Matriks Normalisasi (R)").font = Font(bold=True, size=11)
    ws.cell(row=norm_header_row, column=1, value="Alternatif")
    style_header(ws.cell(row=norm_header_row, column=1), "0F766E")
    for idx, c in enumerate(criteria):
        style_header(ws.cell(row=norm_header_row, column=2 + idx, value=c["label"]), "0F766E")

    for a_idx, item in enumerate(alternatives):
        r_raw = raw_start_row + a_idx
        r_norm = norm_start_row + a_idx
        ws.cell(row=r_norm, column=1, value=item["name"])
        for c_idx, c in enumerate(criteria):
            col_letter = get_column_letter(2 + c_idx)
            crit_row = crit_header_row + 1 + c_idx
            if c["type"] == "cost":
                formula = f"=IF({col_letter}{r_raw}=0,IF($E${crit_row}=0,1,0),$E${crit_row}/{col_letter}{r_raw})"
            else:
                formula = f"=IF($D${crit_row}=0,1,{col_letter}{r_raw}/$D${crit_row})"
            cell = ws.cell(row=r_norm, column=2 + c_idx, value=formula)
            cell.number_format = "0.0000"

    apply_border(ws, norm_header_row, norm_end_row, 1, 1 + num_c)

    # 4. Tabel Nilai Preferensi (V) & Peringkat
    pref_title_row = norm_end_row + 2
    pref_header_row = pref_title_row + 1
    pref_start_row = pref_header_row + 1
    pref_end_row = pref_start_row + num_a - 1

    ws.cell(row=pref_title_row, column=1, value="3. Nilai Preferensi (V) & Peringkat SAW").font = Font(bold=True, size=11)
    ws.cell(row=pref_header_row, column=1, value="Alternatif")
    style_header(ws.cell(row=pref_header_row, column=1), "334155")
    for idx, c in enumerate(criteria):
        style_header(ws.cell(row=pref_header_row, column=2 + idx, value=f"W×R {c['label']}"), "334155")

    pref_col = 2 + num_c
    rank_col = pref_col + 1
    label_col = rank_col + 1
    style_header(ws.cell(row=pref_header_row, column=pref_col, value="Nilai Preferensi (V)"), "1D4ED8")
    style_header(ws.cell(row=pref_header_row, column=rank_col, value="Peringkat"), "1D4ED8")
    style_header(ws.cell(row=pref_header_row, column=label_col, value="Label Top 3"), "1D4ED8")

    last_w_col_letter = get_column_letter(1 + num_c)
    pref_col_letter = get_column_letter(pref_col)
    rank_col_letter = get_column_letter(rank_col)

    for a_idx, item in enumerate(alternatives):
        r_norm = norm_start_row + a_idx
        r_pref = pref_start_row + a_idx
        ws.cell(row=r_pref, column=1, value=item["name"])
        for c_idx in range(num_c):
            col_letter = get_column_letter(2 + c_idx)
            crit_row = crit_header_row + 1 + c_idx
            cell = ws.cell(row=r_pref, column=2 + c_idx, value=f"={col_letter}{r_norm}*$C${crit_row}")
            cell.number_format = "0.0000"

        v_cell = ws.cell(row=r_pref, column=pref_col, value=f"=SUM(B{r_pref}:{last_w_col_letter}{r_pref})")
        v_cell.number_format = "0.0000"
        v_cell.font = Font(bold=True)

        rk_cell = ws.cell(
            row=r_pref,
            column=rank_col,
            value=f"=RANK({pref_col_letter}{r_pref},${pref_col_letter}${pref_start_row}:${pref_col_letter}${pref_end_row},0)",
        )
        rk_cell.alignment = Alignment(horizontal="center")

        lbl_cell = ws.cell(
            row=r_pref,
            column=label_col,
            value=f'=IF({rank_col_letter}{r_pref}=1,"Peringkat 1",IF({rank_col_letter}{r_pref}=2,"Peringkat 2",IF({rank_col_letter}{r_pref}=3,"Peringkat 3","-")))',
        )
        lbl_cell.alignment = Alignment(horizontal="center")

    apply_border(ws, pref_header_row, pref_end_row, 1, label_col)

    # Auto-fit lebar kolom
    for col in ws.columns:
        max_len = 0
        col_letter = get_column_letter(col[0].column)
        for cell in col:
            val_str = str(cell.value or "")
            if val_str.startswith("="):
                val_str = "0000000000"
            max_len = max(max_len, len(val_str))
        ws.column_dimensions[col_letter].width = min(max(max_len + 4, 14), 34)


def main():
    payload = json.loads(DATA_PATH.read_text(encoding="utf-8"))
    wb = Workbook()
    wb.remove(wb.active)

    sections = [
        ("SAW_Driver", "Perhitungan SAW — Driver Terbaik", payload["driver"]),
        ("SAW_Pelanggan", "Perhitungan SAW — Pelanggan Terbaik", payload["customer"]),
        ("SAW_Zona_Kebumen", "Perhitungan SAW — Prioritas Zona (Kab. Kebumen)", payload["zona"]),
    ]

    for sheet_name, title, section in sections:
        ranked = hitung_saw(section["alternatives"], section["criteria"])
        print(f"\n=== {title} ===")
        for row in ranked[:5]:
            print(f"  #{row['rank']} {row['name']:<26} V={row['score']:.4f}  [{row['label']}]")
        build_saw_sheet(wb, sheet_name, title, section["criteria"], section["alternatives"])

    wb.save(EXCEL_PATH)
    print(f"\nFile Excel berhasil dibuat: {EXCEL_PATH}")


if __name__ == "__main__":
    main()
